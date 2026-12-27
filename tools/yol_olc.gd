extends SceneTree
## Bosslar arası yolu bilen bir oyuncu gibi baştan sona oynar ve süreyi ölçer (OT-139). Hesap yapmaz: tuşlara basar,
## yürür, zıplar, fark eden düşmanla dövüşür, ruhunu çıkarıp düğüm çözer, kol çeker. İsteğe bağlı yerlere uğramaz.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tools/yol_olc.gd -- <yol> [tohum] [kos]
## Zorluk `ZORLUK` ortam değişkeniyle verilir (0 kolay, 1 orta, 2 zor).
## <yol>: `tools/yollar.json` içindeki ad. `kos`: dövüşmez, koşup geçer (alt sınır). Durak türleri:
##   [x, y]  karo · "Ad"  düğümün üstü · {"dugum": ad, "ara": [[x, y]...]}  ruhla çöz · {"kol": ad} · {"al": ad}
##   {"in": yön, "sira": y}  basamaklı kuyudan in · {"kir": ad}  duvarı ağır vuruşla yık · {"arena": ad}  savaş başlayana dek
##   {"tasi": [can, kandil]}  canı ruhla kandile taşır · {"besik": ad}  sallanan beşiğe atlar · {"yuksel": [dip, durak]}  yükselen ışığa biner
##   {"dus": [x, y]}  basamaktan x sütununa bırakır, y sırasına düşer
##   {"sal": ad}  yaklaşan sala atlar · {"saldan": [x, y]}  su onu kaldırınca iner · {"suru": ad}  sürünün içinde sayılır · {"sepet": ad}  biner, çıkar
##   {"kil": ad, "cik": [[x, y]...]}  kıl köprüyü koşmadan geçer, düşerse `cik` ile çıkıp yeniden dener
##   {"kefe": ad, "cik": [x, y]}  terazinin kefesine çıkar, ruhu bırakıp yükselir ("mandal" varsa o arada çözer) · {"adak": ad} · {"taslar": ad}
##   {"abra": ad, "tahta": [[x, y]...], "cik": [x, y]}  Abra'nın sırtında geçer, dalınca tahtalara atlar
##   {"at": ad, "x": sütun}  ata biner, sürer, iner · {"davul": ad}  kökleri kam davuluyla çözer
##   {"cark": ad, "cik": [x, y]}  dönen yıldızla karşıya · {"bilge": ad}  Yayuçı'nın sorularını okuyup cevaplar
##   {"dinlen": ad}  ağaçta dinlenir: can ve kımız dolar
##   {"bekle": sn} · {"yer": ad}  bundan sonraki süre bu yere yazılır

const RUN := [&"move_left", &"move_right", &"move_up", &"move_down", &"jump", &"roll", &"heavy_attack"]
const FIGHT_LIMIT := 45.0 ## Bir düşmanla en çok bu kadar uğraşılır, sn
const HOP_LIMIT := 1500 ## kare

var game: Node
var save: Node
var level: Node2D
var player: Node2D
var is_runner := false
var frames := 0
var fight_frames := 0
var puzzle_frames := 0
var falls := 0 ## Can bitti: ölüm sayılır, olduğu yerden sürer
var tries := 0 ## Tutmayan zıplayışlar
var slips := 0 ## Düşüp önceki basamaktan sürülen (`yerinde`)
var kills := 0
var foe_hits := 0 ## Düşmandan yenen vuruş ve götürdüğü can; tuzaklarınki (`trap_`) sayılmaz
var foe_loss := 0.0
var ignored := [] ## Yenilemeyip geçilenler
var places := [] ## [ad, başladığı kare]
var stuck := ""

var _left := {} # Artık uğraşılmayan düşmanlar
var _busy := false
var _ground := Vector2.ZERO ## Son bastığı sağlam yer
var _side := 1.0
var _shunned := [] ## Kılıcın işlemediği, dövüşülmeyip geçilen türler (`kacin`)
var _chasm := 26.0 ## Bundan derine düşen dipsiz yarığa düşmüştür, karo
var _on_plank := false ## Çürük tahtadayken durup dövüşülmez


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var road: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/yollar.json"))[args[0]]
	seed(int(args[1]) if args.size() > 1 else 7)
	is_runner = args.size() > 2 and args[2] == "kos"
	game = root.get_node("GameManager")
	save = root.get_node("SaveManager")
	save.save_path = "user://yol_olc.json"
	save.delete_save()
	save.load_game()
	if OS.has_environment("ZORLUK"): # 0 kolay, 1 orta, 2 zor; verilmezse zor
		game.set_difficulty(int(OS.get_environment("ZORLUK")))
	game.skip_boss_intros = true
	for key: String in road.gelisim:
		game.levels[StringName(key)] = int(road.gelisim[key])
	for flag: String in road.get("bayrak", []):
		game.set_flag(flag)
	for part: Dictionary in road.bolumler:
		await _play(part)
		if stuck != "":
			break
	_report(args[0])
	save.delete_save()
	quit(int(stuck != ""))


func _play(part: Dictionary) -> void:
	if level != null:
		level.queue_free()
		await process_frame
	level = load(part.sahne).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(5, false)
	player = level.player
	player.respawn(_at(part.basla))
	_count_hits(player.hurtbox)
	_ground = _at(part.basla)
	_on_plank = false
	_shunned = part.get("kacin", [])
	_chasm = float(part.get("yarik", 26.0))
	player.flask.refill()
	await _wait(10, false)
	var stops: Array = part.duraklar
	var i := 0
	var backs := 0
	while i < stops.size():
		if stops[i] is Dictionary:
			await _do(stops[i])
		elif not await _reach(stops[i], 3, backs):
			for step: Array in part.get("cikis", []): # Çukurun basamağı
				if _at(step).distance_to(player.global_position) < 90.0 and _at(step).y < player.global_position.y - 8.0:
					await _hop(step, false)
			if part.get("yerinde", false) and i > 0: # Uzun tırmanış: önceki basamaktan sürer, düşüş ayrıca sayılır
				backs += 1
				slips += 1
				if backs > 40:
					stuck = "durağa varılamadı: %s, alp %s" % [stops[i], _cell()]
					return
				var k := i - 1
				while k > 0 and (stops[k] is Dictionary or stops[k] is String):
					k -= 1
				player.respawn(_at(stops[k]) + Vector2(0, -2))
				_ground = _at(stops[k])
				_on_plank = false
				await _wait(20)
				i = k + 1
				continue
			var from := _behind(stops, i) # Düştü: en yakın önceki duraktan yeniden tırmanır
			backs += 1
			if backs > int(part.get("geri", 10)):
				stuck = "durağa varılamadı: %s, alp %s" % [stops[i], _cell()]
			i = from - 1
		if stuck != "":
			return
		i += 1


func _count_hits(hurtbox: Hurtbox) -> void:
	var receive := hurtbox.handler
	hurtbox.handler = func(hit: HitInfo) -> Hurtbox.Result:
		var before: float = player.health.current
		var result: Hurtbox.Result = receive.call(hit)
		if not hit.attack.resource_path.get_file().begins_with("trap_") and player.health.current < before:
			foe_hits += 1
			foe_loss += before - player.health.current
		return result


## Alp'in bulunduğu zemine en yakın önceki durak.
func _behind(stops: Array, i: int) -> int:
	var best := i
	var nearest := INF
	for k in range(i, maxi(i - 14, -1), -1):
		if stops[k] is Dictionary:
			if not stops[k].has("yer"):
				break
			continue
		var away: Vector2 = _at(stops[k]) - player.global_position
		var cost := absf(away.x) + absf(away.y) * 4.0
		if cost < nearest:
			nearest = cost
			best = k
	return best


func _do(stop: Variant) -> void:
	if stop is Dictionary:
		if stop.has("yer"):
			places.append([stop.yer, frames, fight_frames, kills])
		elif stop.has("bekle"):
			await _wait(int(stop.bekle * 60.0))
		elif stop.has("dugum"):
			await _untie(level.get_node(stop.dugum), stop.get("ara", []))
		elif stop.has("dus"):
			var goal := _at(stop.dus)
			for i in 240:
				_hold(&"move_right", goal.x - player.global_position.x > 3.0)
				_hold(&"move_left", goal.x - player.global_position.x < -3.0)
				await _step()
				if player.is_on_floor() and absf(player.global_position.y - goal.y) < 9.0:
					break
			_release()
		elif stop.has("dinlen"):
			await _reach(level.get_node(stop.dinlen))
			await _wait(240) # Oturur, menüye bakar, kalkar
			player.health.reset()
			player.flask.refill()
			player.tin.reset()
		elif stop.has("tasi"):
			await _carry(level.get_node(stop.tasi[0]), level.get_node(stop.tasi[1]), stop.get("ara", []))
		elif stop.has("besik"):
			await _board(level.get_node(stop.besik))
		elif stop.has("kil"):
			await _tread(level.get_node(stop.kil), stop.cik)
		elif stop.has("kefe"):
			await _weigh(level.get_node(stop.kefe), stop)
		elif stop.has("taslar"):
			await _load_stones(level.get_node(stop.taslar))
		elif stop.has("at"):
			await _gallop(level.get_node(stop.at), float(stop.x) * 16.0)
		elif stop.has("davul"):
			await _drum(level.get_node(stop.davul))
		elif stop.has("cark"):
			await _wheel(level.get_node(stop.cark), stop.cik)
		elif stop.has("bilge"):
			await _answer(level.get_node(stop.bilge))
		elif stop.has("adak"):
			await _reach(level.get_node(stop.adak))
			for i in 6:
				if not level.get_node(stop.adak).is_done:
					await _press_interact()
					await _wait(10)
			await _wait(90)
		elif stop.has("abra"):
			await _swim(level.get_node(stop.abra), stop)
		elif stop.has("sal"):
			await _float_on(level.get_node(stop.sal))
		elif stop.has("saldan"):
			await _float_off(stop.saldan)
		elif stop.has("suru"):
			await _join(level.get_node(stop.suru))
		elif stop.has("sepet"):
			await _hoist(level.get_node(stop.sepet))
		elif stop.has("yuksel"):
			await _ride_up(stop.yuksel)
		elif stop.has("kol"):
			var lever: Node2D = level.get_node(stop.kol)
			await _reach(lever)
			for i in 20:
				if lever.is_pulled:
					break
				await _press_interact()
				await _wait(10)
			if not lever.is_pulled:
				stuck = "kol çekilmedi: %s" % stop.kol
			await _wait(60)
		elif stop.has("al"):
			await _reach(level.get_node(stop.al))
			for i in 4:
				await _press_interact()
				await _wait(12)
		elif stop.has("in"):
			await _down(int(stop["in"]), float(stop.sira))
		elif stop.has("kir"):
			await _break(level.get_node(stop.kir))
		elif stop.has("arena"):
			var arena: Node2D = level.get_node(stop.arena)
			for i in 1200:
				_hold(&"move_right", true)
				if arena.is_fighting:
					break
				await _step()
			_release()
			if not arena.is_fighting:
				stuck = "arena başlamadı: %s alp %s" % [stop.arena, _cell()]
	else:
		await _reach(stop)


func _reach(stop: Variant, most := 8, turn := 0) -> bool:
	var row: float = player.global_position.y
	for attempt in most:
		if await _hop(stop, randf() < 0.5 if attempt + turn > 0 else false):
			return true
		tries += 1
		_release()
		while player.stamina.current < player.stamina.max_stamina * 0.7 and not player.is_dead(): # Soluklanır
			await _defend()
			await _step()
		if player.is_dead():
			await _revive()
		if player.global_position.y > row + 30.0:
			break
	return false


## Durağa yürür, gerekince zıplar. Yolda fark eden düşmanla dövüşür.
func _hop(stop: Variant, sprint: bool) -> bool:
	var held := 0
	var last_x := 0.0
	var still := 0
	var leaps := 0 ## Alttaki durağa zıplayınca duvara çarpıyorsa ikincisinde yürüyüp iner
	_on_plank = _on_plank or stop is String
	for i in HOP_LIMIT:
		if not stop is String and not _on_plank:
			await _defend()
		if player.is_dead():
			return false
		if _must_hush():
			_release()
			held = 0
			await _step()
			continue
		if _must_shelter() or _must_wait_moon() or _is_unlit(stop):
			_release()
			await _step()
			continue
		var target := _at(stop)
		var away: Vector2 = target - player.global_position
		var side := signi(int(away.x))
		var grounded: bool = player.is_on_floor()
		_side = signf(away.x)
		if grounded and absf(away.y) < 9.0 and absf(away.x) < (22.0 if stop is String or stop is Node2D else 12.0):
			_on_plank = stop is String
			if not _on_plank:
				_release()
			return true
		if grounded and away.y < -62.0:
			_release()
			return false # Düştü
		if grounded and away.y < -20.0 and player.stamina.current < 24.0 and not _on_plank: # Tırmanırken soluklanır
			_release()
			await _step()
			continue
		var edge := grounded and not _floor_ahead(side)
		_hold(&"move_left", side < 0 and absf(away.x) > 4.0)
		_hold(&"move_right", side > 0 and absf(away.x) > 4.0)
		var dash: bool = not (stop is String and &"is_lit" in level.get_node(stop)) and sprint and absf(away.x) > 70.0 or absf(away.x) > 90.0 and absf(away.y) < 20.0 and player.stamina.current > 30.0 and not (stop is String and &"is_lit" in level.get_node(stop))
		_hold(&"roll", dash and i > 0 and not _in_storm()) # Kısa basış takladır: ateşin dibinden kaymasın
		held -= 1
		if grounded and held < -3 and (edge and absf(away.x) > 20.0 and away.y < 52.0 and (away.y < 20.0 or leaps < 2) or away.y < -8.0 and absf(away.x) < 24.0 or player.is_on_wall()):
			held = 18
			leaps += 1
		if grounded and held < -3 and _shot_near():
			held = 18
		_hold(&"jump", held > 0)
		still = still + 1 if absf(player.global_position.x - last_x) < 0.2 else 0
		last_x = player.global_position.x
		if still > 240:
			_release()
			return false
		if grounded and away.y > 24.0 and absf(away.x) < 40.0: # Durağın üstündeki basamağa çıkmış
			return true
		await _step()
	_release()
	return false


## Sönük ay basamağının başında, kenarda bekler.
func _is_unlit(stop: Variant) -> bool:
	if not stop is String or not player.is_on_floor():
		return false
	var node: Node2D = level.get_node(stop)
	return &"is_lit" in node and not node.is_lit and absf(node.global_position.x - player.global_position.x) > 24.0 and not _floor_ahead(signi(int(node.global_position.x - player.global_position.x)))


## Ay ısırıkken yansı yoktur: gölün başında ya da dalda durup bekler.
func _must_wait_moon() -> bool:
	if not player.is_on_floor():
		return false
	for lake in get_nodes_in_group(&"ay_golu"):
		if lake._is_inside and lake.light < 0.5:
			return true
	return false


## Ninni kesilmek üzereyken ya da kesikken durur.
func _must_hush() -> bool:
	for hall in get_nodes_in_group(&"ninni"):
		if hall._is_inside and (hall.phase == 2 or hall.phase == 1 and hall._left < 0.45):
			return player.is_on_floor()
	return false


func _in_storm() -> bool:
	return (get_nodes_in_group(&"sac_sagnagi") + get_nodes_in_group(&"ay_golu")).any(func(storm: Node) -> bool: return storm._is_inside)


## Saç sağnağı: ateşin dibindeyken, bir sonraki ateşe yetişemeyecekse bekler.
func _must_shelter() -> bool:
	for storm in get_nodes_in_group(&"sac_sagnagi"):
		if storm._is_inside and storm.is_sheltered(player.global_position) and (storm._age > 0.6):
			return player.is_on_floor()
	return false


## Ninni sürüyor mu, daha en az `left` saniye sürecek mi.
func _sings(left: float) -> bool:
	for hall in get_nodes_in_group(&"ninni"):
		if hall._is_inside and not (hall.phase == 0 and hall._left > left):
			return false
	return true


## Beşik yaklaşınca üstüne atlar; düşerse sayılır, yol önceki duraktan sürer.
func _board(cradle: Node2D) -> void:
	for i in 1500:
		var away: Vector2 = cradle.global_position - player.global_position
		if player.is_on_floor() and _sings(0.6) and absf(away.x) < 74.0 and absf(away.y) < 40.0:
			break
		if player.global_position.y > cradle.global_position.y + 40.0 and player.is_on_floor():
			return # Çukurda
		await _step()
	for i in 90:
		var away: Vector2 = cradle.global_position - player.global_position
		_hold(&"move_right", away.x > 5.0)
		_hold(&"move_left", away.x < -5.0)
		_hold(&"jump", i < 16)
		await _step()
		if i > 10 and player.is_on_floor():
			break
	_release()
	await _wait(6)


## Kıl köprü: yürür, durmaz, dövüşmez.
func _tread(bridge: Node2D, way: Array) -> void:
	var half: float = bridge.length * 0.5
	for attempt in 5:
		if player.global_position.x > bridge.global_position.x + half and player.global_position.y < bridge.global_position.y + 20.0:
			return # Alttan dolaşıp öbür yakaya çıktı
		await _reach([(bridge.global_position.x - half - 28.0) / 16.0, bridge.global_position.y / 16.0])
		await _wait(30)
		for i in 400:
			_hold(&"move_right", true)
			await _step()
			if player.global_position.x > bridge.global_position.x + half + 10.0 or player.global_position.y > bridge.global_position.y + 60.0:
				break
		_release()
		await _wait(20)
		if player.global_position.y < bridge.global_position.y + 20.0:
			return
		tries += 1
		for spot: Array in way:
			await _reach(spot)
	stuck = "kıl köprü geçilmedi: %s" % bridge.name


## Sal erişilecek yükseklikte ve yakındayken üstüne atlar.
func _float_on(raft: Node2D) -> void:
	for attempt in 6:
		for i in 1800:
			var away: Vector2 = raft.global_position - player.global_position
			if player.is_on_floor() and absf(away.x) < 100.0 and away.y > -40.0 and away.y < 124.0 and not (raft.water.is_low and raft.drift != 0.0):
				break
			await _step()
		for i in 100:
			var away: Vector2 = raft.global_position - player.global_position
			_hold(&"move_right", away.x > 5.0)
			_hold(&"move_left", away.x < -5.0)
			_hold(&"jump", i < 16)
			await _step()
			if i > 10 and player.is_on_floor():
				break
		_release()
		await _wait(6)
		if raft.is_ridden():
			for i in 30: # Salın ortasına yürür
				var aside: float = raft.global_position.x - player.global_position.x
				_hold(&"move_right", aside > 5.0)
				_hold(&"move_left", aside < -5.0)
				await _step()
			_release()
			return
		tries += 1
	stuck = "sala binilmedi: %s, alp %s" % [raft.name, _cell()]


## Kefeye biner, ruhu bırakır; asılı taş varsa koparır, düğüm varsa yükselince çözer; dönüp kenara geçer.
func _weigh(scale: Node2D, stop: Dictionary) -> void:
	var begin := frames
	var held := 0
	for attempt in 6:
		for i in 400: # Kefeye çıkar
			var away: float = scale.pan.global_position.x - player.global_position.x
			if player.is_on_floor() and absf(away) < 8.0 and scale.rider() != null:
				break
			_hold(&"move_right", away > 5.0)
			_hold(&"move_left", away < -5.0)
			if player.is_on_floor() and player.global_position.y > scale.pan.global_position.y + 8.0 and absf(away) < 40.0 and held < -10:
				held = 24
			held -= 1
			_hold(&"jump", held > 0)
			await _step()
		_release()
		await _calm()
		for i in 1200: # Tin dolmadan ruhu bırakmaz
			if player.tin.current > player.tin.max_tin * 0.9:
				break
			await _step()
		if not await _leave_body():
			continue
		for i in 12:
			var stone: Node2D = null
			for node in scale.pan.get_children():
				if node.is_in_group(&"cuttable") and not node.is_cut:
					stone = node
			if stone == null:
				break
			await _fly(stone.global_position, null)
			await _tap(&"light_attack")
			await _wait(24, true)
		for i in 900:
			if scale.at > 0.97 or not player.is_spirit_out():
				break
			if stop.has("mandal"): # Yükselirken düğümün yanına süzülür
				_steer(level.get_node(stop.mandal).global_position - player.spirit.global_position)
			await _step()
		if stop.has("mandal"):
			var seal: Node2D = level.get_node(stop.mandal)
			for i in 200:
				if seal.is_untied or not player.is_spirit_out():
					break
				_steer(seal.global_position - player.spirit.global_position)
				if player.spirit.target == seal:
					await _tap(&"light_attack")
				await _step()
			_release()
		if player.is_spirit_out():
			await _tap(&"spirit")
		for i in 120:
			if not player.is_spirit_out():
				break
			await _step()
		await _hop(stop.cik, false)
		if player.global_position.distance_to(_at(stop.cik)) < 15.0:
			puzzle_frames += frames - begin
			return
		tries += 1
	stuck = "kefeden geçilmedi: %s, alp %s" % [scale.name, _cell()]


## Tavandaki taşları ruhla kefeye düşürür, kapının kalkmasını bekler.
## Ata biner, hendeği ve basamağı zıplayarak `x` sütununa sürer, iner.
func _gallop(horse: Node2D, x: float) -> void:
	if not horse.visible or absf(horse.global_position.x - player.global_position.x) > 400.0: # Başka bozkırda ıslıkla gelir
		await _tap(&"call_horse")
		for i in 600:
			await _step()
			if horse.visible and absf(horse.global_position.x - player.global_position.x) < 40.0:
				break
		await _wait(30)
	await _reach(horse)
	for i in 20:
		if player.horse != null:
			break
		await _press_interact()
		await _wait(12)
	if player.horse == null:
		stuck = "ata binilemedi, alp %s" % _cell()
		return
	var side := signi(int(x - player.global_position.x))
	var held := 0
	for i in 60 * 60:
		if (x - player.global_position.x) * side < 0.0 or player.horse == null:
			break
		_hold(&"move_right", side > 0)
		_hold(&"move_left", side < 0)
		held -= 1
		if player.is_on_floor() and held < -3 and (player.is_on_wall() or not _floor_ahead(side)):
			held = 20
		_hold(&"jump", held > 0)
		await _step()
	_release()
	await _wait(30)
	for i in 10:
		if player.horse == null:
			break
		await _press_interact()
		await _wait(20)
	_ground = player.global_position


func _drum(plug: Node2D) -> void:
	if not game.spell_slots.has("davul"): # Heybe'nin Kam sekmesinden yuvaya koymanın süresi
		await _wait(480)
		game.spell_slots[0] = "davul"
		game.active_spell = 0
	for i in 12:
		if plug.is_open:
			break
		_hold(&"spell", true)
		await _wait(150)
		_hold(&"spell", false)
		await _wait(60)
	if not plug.is_open:
		stuck = "kökler açılmadı, alp %s, Tin %.0f" % [_cell(), player.tin.current]
	await _wait(60)


## Demir Kazık'ın çevresinde dönen yıldız yaklaşınca atlar, karşıda iner; düşerse çarkın başına tırmanır.
func _wheel(wheel: Node2D, out: Array) -> void:
	var start := Vector2(player.global_position)
	for attempt in 8:
		var on: Node2D = null
		for i in 1200:
			await _step()
			for step: Node2D in wheel.steps:
				var away: Vector2 = step.global_position - player.global_position
				if away.x < -50.0 and away.x > -100.0 and absf(away.y) < 34.0:
					on = step
			if on != null:
				break
		_on_plank = true
		if on != null and await _hop(on, false):
			for i in 1200:
				await _step()
				if not player.is_on_floor() or player.global_position.x < 56.8 * 16 and absf(player.global_position.y - 79 * 16) < 40.0:
					break
			if player.is_on_floor() and await _hop(out, true):
				_on_plank = false
				return
		tries += 1
		_on_plank = false
		_release()
		print("  çarktan düştü: %s, %.0f sn" % [_cell(), frames / 60.0])
		player.respawn(start)
		await _wait(300) # Yeniden tırmanışın payı
	stuck = "çark geçilemedi, alp %s" % _cell()


## Soruları okur (soru başına altı saniye), doğru cevabı seçer.
func _answer(sage: Node2D) -> void:
	await _reach(sage)
	for i in 30:
		if sage.menu.visible:
			break
		await _press_interact()
		await _wait(20)
	for answer: int in [1, 0, 2]:
		await _wait(360)
		if sage.menu.buttons().size() > answer:
			sage.menu.choose(answer)
	await _wait(120)
	if not sage.is_passed():
		stuck = "Yayuçı'nın kapısı açılmadı"


func _load_stones(scale: Node2D) -> void:
	var begin := frames
	for attempt in 5:
		await _calm()
		for i in 1200:
			if player.tin.current > player.tin.max_tin * 0.9:
				break
			await _step()
		if await _leave_body():
			for stone in scale.get_children():
				if stone.is_in_group(&"cuttable") and not stone.is_cut and player.is_spirit_out():
					await _fly(stone.global_position, null)
					await _tap(&"light_attack")
					await _wait(16, true)
			if player.is_spirit_out():
				await _tap(&"spirit")
		await _wait(90)
		if scale.landed == scale.stones:
			puzzle_frames += frames - begin
			return
		tries += 1
	stuck = "taşlar kefeye düşmedi: %d" % scale.landed


## Abra yanaşınca sırtına biner; soluyup yavaşlayınca tahtalara geçer, ötede yeniden biner. Eller çıkınca öbür yarıya koşar.
func _swim(beast: Node2D, stop: Dictionary) -> void:
	var begin := frames
	var goal := _at(stop.cik)
	var plank := 0
	var held := 0
	var to := player.global_position.x
	for i in 60 * 75:
		if player.is_dead():
			await _revive()
			plank = 0
		var on_beast: bool = beast.is_ridden()
		if on_beast and beast._gaze_left > 0.0 and beast._is_owed() and player.is_on_floor() and player.tin.current > player.tin.max_tin * 0.9:
			_release()
			await _calm()
			if await _leave_body():
				for hung: Node2D in get_nodes_in_group(&"abra_payi"):
					if player.is_spirit_out() and not hung.is_cut:
						await _fly(hung.global_position, null)
						await _tap(&"light_attack")
						await _wait(20, true)
				if player.is_spirit_out():
					await _tap(&"spirit")
				await _wait(40, true)
			continue
		if player.is_on_floor() and player.global_position.x > goal.x - 12.0:
			_release()
			puzzle_frames += frames - begin
			return
		var leap := false
		var here := player.global_position
		var planks: Array = stop.tahta
		var ahead := planks.filter(func(at: Array) -> bool: return _at(at).x > here.x + 12.0)
		if on_beast:
			to = beast.global_position.x
			if beast._hand_age >= 0.0: # Öbür yarıya
				to -= beast._hand_side * 34.0
			elif beast.at > beast.travel - 2.0:
				to = goal.x
				leap = here.x > beast.global_position.x + 50.0
			elif not ahead.is_empty() and _at(ahead[0]).x - here.x < 125.0:
				to = _at(ahead[0]).x
				leap = beast.global_position.x + 52.0 < here.x or _at(ahead[0]).x - here.x < 58.0
			else:
				to += 12.0
		elif not player.is_on_floor():
			pass # Havada: atladığı yere
		elif here.y < _at(planks[0]).y + 8.0 and here.x > _at(planks[0]).x - 30.0 and not ahead.is_empty():
			to = _at(ahead[0]).x
			leap = not _floor_ahead(1)
		else: # Kıyıda ya da son tahtada: yanaşmasını bekler
			var near: bool = beast._sink < 6.0 and absf(beast.global_position.x - here.x) < 140.0
			var on_plank: bool = here.y < goal.y - 20.0
			to = beast.global_position.x if near else here.x if on_plank else _at([8.6, 0]).x
			leap = near
			if on_plank and near: # Tahtanın altına yanaştı: kenardan yürüyüp sırtına iner
				to = here.x + 40.0
				leap = false
		_hold(&"move_right", to - player.global_position.x > 5.0)
		_hold(&"move_left", to - player.global_position.x < -5.0)
		held -= 1
		if leap and player.is_on_floor() and held < -4:
			held = 18
		_hold(&"jump", held > 0)
		await _step()
	_release()
	stuck = "Abra'yla geçilmedi: yol %.0f, alp %s" % [beast.at, _cell()]


## Su salı durağın hizasına getirince iner; su çekiliyorsa kabarmasını bekler.
func _float_off(goal: Array) -> void:
	var water: Node2D = get_first_node_in_group(&"pinar")
	for attempt in 5:
		for i in 1500:
			var away: Vector2 = _at(goal) - player.global_position
			if away.y > -40.0 and absf(away.x) < 112.0 and player.is_on_floor() and (water._stage == 3 or water._stage == 0 and water._clock < 1.4 or water.is_free):
				break
			await _step()
		if await _hop(goal, false):
			return
		tries += 1
	stuck = "saldan inilmedi: %s, alp %s" % [goal, _cell()]


## Sürünün ortasındaki koyuna uyar: sürü yürürse yürür, el inince yanında durur.
func _join(fold: Node2D) -> void:
	var begin := frames
	while fold.phase != 7 and frames - begin < 7200:
		if player.is_dead():
			await _revive()
		var away: float = fold.sheep[2].global_position.x - player.global_position.x
		_hold(&"move_right", away > 9.0)
		_hold(&"move_left", away < -9.0)
		await _step()
	_release()
	puzzle_frames += frames - begin
	if fold.phase != 7:
		stuck = "sayım bitmedi: bölme %d, alp %s" % [fold.pen, _cell()]


func _hoist(basket: Node2D) -> void:
	var top: float = basket._home.y + basket.travel.y
	await _reach([(basket.global_position.x - 8.0) / 16.0, basket.global_position.y / 16.0])
	for i in 900:
		if player.global_position.y < top + 3.0:
			await _wait(10)
			return
		await _step()
	stuck = "sepet çıkmadı, alp %s" % _cell()


## Ruh canı alır, kandile koyar, döner.
func _carry(can: Node2D, lamp: Node2D, via: Array) -> void:
	var begin := frames
	for attempt in 8:
		await _calm()
		while player.tin.current < player.tin.max_tin * 0.85:
			await _step()
		if not await _leave_body():
			continue
		for point: Array in via:
			await _fly(_at(point), null)
		for i in 260: # Canı ya da içinde yandığı kandili tutar
			if can.is_carried or not player.is_spirit_out():
				break
			_steer((can.global_position if can.lamp == null else can.lamp.global_position + Vector2(0, -20)) - player.spirit.global_position)
			if player.spirit.target == (can if can.lamp == null else can.lamp):
				await _tap(&"light_attack")
			await _step()
		via.reverse()
		for point: Array in via:
			await _fly(_at(point), null)
		via.reverse()
		for i in 260:
			if can.lamp == lamp or not player.is_spirit_out():
				break
			_steer(lamp.global_position + Vector2(0, -20) - player.spirit.global_position)
			if player.spirit.target == lamp:
				await _tap(&"light_attack")
			await _step()
		_release()
		if player.is_spirit_out():
			await _tap(&"spirit")
			await _wait(60)
		if can.lamp == lamp:
			break
	if can.lamp != lamp:
		stuck = "can taşınmadı: %s → %s, alp %s" % [can.name, lamp.name, _cell()]
	puzzle_frames += frames - begin


## Işığın dibinde bekler, biner, durağın hizasına gelince atlar.
func _ride_up(stop: Array) -> void:
	var goal := _at(stop[1])
	for attempt in 12:
		if absf(player.global_position.y - goal.y) < 9.0 and player.is_on_floor():
			return
		var best: Node2D = null
		for i in 900: # Basılabilir ışık
			best = null
			for light in get_nodes_in_group(&"yukselen"):
				var away: Vector2 = light.global_position - player.global_position
				if absf(away.x) < 80.0 and away.y < 12.0 and away.y > -46.0 and light._time < light.rise / light.speed * 0.6:
					best = light
			if best != null:
				break
			await _step()
		if best == null:
			break
		for i in 80:
			var away: float = best.global_position.x - player.global_position.x
			_hold(&"move_right", away > 6.0)
			_hold(&"move_left", away < -6.0)
			_hold(&"jump", i < 18 and best.global_position.y < player.global_position.y - 4.0)
			await _step()
			if i > 12 and player.is_on_floor() and absf(away) < 14.0:
				break
		_release()
		var top: float = player.global_position.y
		for i in 400: # Yükselir
			if player.global_position.y < goal.y + 34.0 and absf(goal.x - player.global_position.x) < 80.0 or player.global_position.y > top + 20.0:
				break
			if best._time > best.rise / best.speed + best.rest_time:
				break
			await _step()
		await _hop(stop[1], false)
	stuck = "ışıkla çıkılamadı: %s, alp %s" % [stop[1], _cell()]


## Üstüne gelen ok ya da taş: üstünden zıplanır.
func _shot_near() -> bool:
	for shot in get_nodes_in_group(&"projectiles"):
		if shot is Node2D and "_velocity" in shot:
			var away: Vector2 = shot.global_position - player.global_position
			if absf(away.y + 16.0) < 30.0 and absf(away.x) < 64.0 and signf(shot._velocity.x) == -signf(away.x):
				return true
	return false


func _down(first: int, row: float) -> void:
	var top: float = player.global_position.y
	for i in 1500: # Önce kuyunun ağzına yürür
		await _defend()
		if player.global_position.y > top + 40.0:
			break
		_hold(&"move_right", first > 0)
		_hold(&"move_left", first < 0)
		_hold(&"jump", player.is_on_wall() and i % 30 < 18)
		await _step()
	_release()
	for i in 40:
		var is_last := player.global_position.y + 56.0 > row * 16.0 # Son basamaktan yolun sürdüğü yana
		var side := _open_side(first, 64 if is_last else 6)
		_hold(&"move_right", side > 0)
		_hold(&"move_left", side < 0)
		var from_y: float = player.global_position.y
		for k in 130: # Duvara ya da boşluğa kadar
			_hold(&"jump", player.is_on_wall() and k % 30 < 18 and i > 5)
			await _step()
			if player.is_on_floor() and player.global_position.y > row * 16 - 8:
				break
			if player.is_on_floor() and (player.global_position.y > from_y + 20.0 or player.is_on_wall() and k > 10 and i <= 5):
				break
		_release()
		if player.global_position.y > row * 16 - 8 and player.is_on_floor():
			return
		await _defend()
	stuck = "kuyudan inilemedi: sıra %s, alp %s" % [row, _cell()]


## Basamaktan hangi yana inilir: boşluğu yakın olan yan (duvarın ardı sayılmaz).
func _open_side(fallback: int, step: int) -> int:
	var space := player.get_world_2d().direct_space_state
	var from: Vector2 = player.global_position
	for i in 20:
			var side: int = fallback if (i % 2 == 0) == (step == 6) or step == 64 and i < 10 else -fallback
			var reach := 10 + (i % 10 if step == 64 else i / 2) * 6
			var wall := PhysicsRayQueryParameters2D.create(from + Vector2(0, -20), from + Vector2(side * (reach + 8), -20), player.collision_mask, [player.get_rid()])
			var floor_under := PhysicsRayQueryParameters2D.create(from + Vector2(side * reach, -6), from + Vector2(side * reach, 14), player.collision_mask, [player.get_rid()])
			if space.intersect_ray(wall).is_empty() and space.intersect_ray(floor_under).is_empty():
				return side
	return fallback


## Ruh çıkar, ara noktalardan uçar, düğümü çözer, döner.
func _untie(seal: Node2D, via: Array) -> void:
	var begin := frames
	for attempt in 8:
		await _calm()
		while player.tin.current < minf(60.0, player.tin.max_tin * 0.8):
			await _step()
			await _defend()
		if not await _leave_body():
			continue
		for point: Array in via:
			await _fly(_at(point), null)
		await _fly(seal.global_position, seal)
		if seal.is_untied:
			break
	if player.is_spirit_out():
		await _tap(&"spirit")
		for i in 120:
			if not player.is_spirit_out():
				break
			await _step()
	if not seal.is_untied:
		stuck = "düğüm çözülmedi: %s" % seal.name
	if seal.hold_time <= 0.0: # Süreli düğümde beklemez, koşar
		await _wait(70)
	puzzle_frames += frames - begin


func _leave_body() -> bool:
	for i in 40:
		if player.is_on_floor() and player.state_machine.current.name in [&"Idle", &"Run"]:
			break
		await _step()
	await _tap(&"spirit")
	await _wait(6, true)
	return player.is_spirit_out()


func _fly(to: Vector2, seal: Node2D) -> void:
	for i in 260:
		if not player.is_spirit_out():
			break
		var away: Vector2 = to - player.spirit.global_position
		if seal != null and player.spirit.target == seal:
			await _tap(&"light_attack")
			await _wait(8, true)
			if seal.is_untied:
				break
		if seal == null and away.length() < 14.0:
			break
		_steer(away)
		await _step()
	_release()


func _steer(away: Vector2) -> void:
	_hold(&"move_right", away.x > 6.0)
	_hold(&"move_left", away.x < -6.0)
	_hold(&"move_down", away.y > 6.0)
	_hold(&"move_up", away.y < -6.0)


func _break(wall: Node2D) -> void:
	for i in 30:
		if wall.is_broken:
			break
		var side := signf(wall.global_position.x - player.global_position.x)
		_hold(&"move_right", side > 0.0)
		_hold(&"move_left", side < 0.0)
		await _wait(12, true)
		_release()
		_hold(&"heavy_attack", true)
		await _wait(40, true)
		_hold(&"heavy_attack", false)
		await _wait(50, true)
	if not wall.is_broken:
		stuck = "duvar yıkılmadı: %s" % wall.name


## Yakında uyanık düşman varsa yenilene ya da uzaklaşana dek dövüşür.
func _defend() -> void:
	if _busy:
		return
	if player.is_dead():
		await _revive()
		return
	if is_runner:
		return
	var foe := _foe()
	if foe == null or not player.is_on_floor() or player.is_spirit_out():
		return
	_busy = true
	_release()
	var begin := frames
	var id := foe.get_instance_id()
	var foe_name := foe.name
	var far := 0 # Erişilemeyen (yüksekte duran, kaçan) düşman kovalanmaz
	while is_instance_valid(foe) and not foe.is_dead() and frames - begin < FIGHT_LIMIT * 60.0:
		if player.is_dead():
			await _revive()
			break
		var gap: Vector2 = foe.global_position - player.global_position
		if gap.length() > 260.0 or absf(gap.y) > 70.0 and foe.blocks_body():
			break
		far = far + 1 if gap.length() > 60.0 and not foe.has_method(&"is_solid") else 0
		if far > 300:
			_left[id] = frames + 360
			if not ignored.has(str(foe_name)):
				ignored.append(str(foe_name))
			break
		await _strike(foe, gap)
	_release()
	fight_frames += frames - begin
	if not is_instance_valid(foe) or foe.is_dead():
		kills += 1
		ignored.erase(str(foe_name))
	elif frames - begin >= FIGHT_LIMIT * 60.0 - 1.0:
		_left[id] = frames + 600
		if not ignored.has(str(foe_name)):
			ignored.append(str(foe_name))
	_busy = false


func _foe() -> Node2D:
	var best: Node2D = null
	var nearest := 170.0
	for foe: Node2D in get_nodes_in_group(&"enemies"):
		if foe.is_dead() or "arena" in foe or _shunned.any(func(kind: String) -> bool: return foe.scene_file_path.contains(kind)) or _left.get(foe.get_instance_id(), 0) > frames:
			continue
		if not foe.state_machine.current.name in [&"Idle", &"Rise"] and foe.global_position.distance_to(player.global_position) < nearest \
				and absf(foe.global_position.y - player.global_position.y) < (110.0 if foe.has_method(&"is_solid") else 40.0):
			nearest = foe.global_position.distance_to(player.global_position)
			best = foe
	return best


func _strike(foe: Node2D, gap: Vector2) -> void:
	var side := 1 if gap.x > 0.0 else -1
	var state: StringName = player.state_machine.current.name
	var hitbox: Node = foe.hitbox
	if hitbox.phase == 1 and hitbox.attack != null and state in [&"Idle", &"Run", &"Sprint", &"Block"] and hitbox.windup_left() < 0.2 \
			and absf(gap.x) < hitbox.attack.offset.x + hitbox.attack.size.x * 0.5 + 40.0 and player.stamina.current > 20.0:
		_hold(&"move_right", side > 0)
		_hold(&"move_left", side < 0)
		await _step()
		_hold(&"move_right", false)
		_hold(&"move_left", false)
		await _tap(&"roll")
		await _wait(14, true)
		return
	if player.health.current < player.health.max_health * 0.4 and player.flask.charges > 0 and state in [&"Idle", &"Run"] and hitbox.phase != 1:
		_release()
		await _tap(&"heal")
		await _wait(30, true)
		return
	var needs_soul: bool = not foe.is_solid() if foe.has_method(&"is_solid") else foe.scene_file_path.contains("kalkanli") and not foe.is_ripped
	if needs_soul and foe.can_be_ripped() and player.tin.current > 45.0 and gap.length() < 180.0 and state in [&"Idle", &"Run"] and hitbox.phase != 1:
		_release()
		if await _leave_body():
			for i in 100:
				if not is_instance_valid(foe) or not player.is_spirit_out() or not foe.can_be_ripped():
					break
				_steer(foe.hurtbox.global_position - player.spirit.global_position)
				if player.spirit.target == foe:
					await _tap(&"light_attack")
					await _wait(8, true)
				await _step()
			_release()
			if player.is_spirit_out():
				await _tap(&"spirit")
				for i in 60:
					if not player.is_spirit_out():
						break
					await _step()
		return
	if absf(gap.x) > 38.0:
		var safe := _floor_ahead(side) or gap.y > 14.0 or gap.y < -14.0
		_hold(&"move_right", side > 0 and safe)
		_hold(&"move_left", side < 0 and safe)
		_hold(&"jump", player.is_on_wall() or gap.y < -14.0 and absf(gap.x) < 80.0)
	else:
		_release()
		if player.facing != side:
			_hold(&"move_right", side > 0)
			_hold(&"move_left", side < 0)
		elif player.stamina.current > 25.0 and (hitbox.phase != 1 or hitbox.windup_left() > 0.45):
			await _tap(&"light_attack")
			await _wait(4, true)
	await _step()


## Yakındaki dövüş bitsin, durum dinsin.
func _calm() -> void:
	for i in 60:
		await _defend()
		await _step()


var _revived := -1000 ## Son yerinde dirilişin karesi
var _spot := Vector2.INF ## Dirilişten sonraki son yer


func _revive() -> void:
	falls += 1
	_revived = frames
	_spot = player.global_position
	var at: Vector2 = player.global_position
	print("  can bitti: %s, %.0f sn" % [_cell(), frames / 60.0])
	player.respawn(at)
	player.flask.refill()
	_left.clear()
	await _wait(10, true)


func _step() -> void:
	frames += 1
	if frames - _revived < 400 and player != null and is_instance_valid(player): # Oyunun kendi dirilişi de gelirse yerine döner
		if player.global_position.distance_to(_spot) > 500.0:
			player.respawn(_spot)
		_spot = player.global_position
	if not is_instance_valid(player): # Bölüm değişiyor
		await physics_frame
		return
	if player.health.current < 28.0 and not player.is_dead() and player.is_on_floor(): # Gerçek oyuncu burada ölürdü: sayılır, yol sürer
		falls += 1
		print("  can bitti: %s, %.0f sn" % [_cell(), frames / 60.0])
		player.health.reset()
		player.flask.refill()
	if player.is_on_floor() and not _on_plank:
		_ground = player.global_position
	elif player.global_position.y > _ground.y + (13.0 if _on_plank else _chasm) * 16.0: # Dipsiz yarık
		falls += 1
		print("  yarığa düştü: %s, %.0f sn" % [_cell(), frames / 60.0])
		player.respawn(_ground + Vector2(-_side * 24.0, -2))
	if frames > 45000: # Takılan koşu sonsuza dek sürmesin
		stuck = "süre doldu, alp %s" % _cell()
		_report("?")
		quit(1)
	await physics_frame


func _wait(count: int, counts := true) -> void:
	for i in count:
		if counts:
			await _step()
		else:
			await physics_frame


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _wait(3, true)
	Input.action_release(action)
	await _step()


## Etkileşim nesneleri tuş olayını dinler.
func _press_interact() -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = &"interact"
		event.pressed = pressed
		Input.parse_input_event(event)
		await _step()


func _hold(action: StringName, down: bool) -> void:
	if down and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not down and Input.is_action_pressed(action):
		Input.action_release(action)


func _release() -> void:
	for action: StringName in RUN:
		_hold(action, false)


func _at(stop: Variant) -> Vector2:
	if stop is Array:
		return Vector2(stop[0] * 16 + 8, stop[1] * 16)
	return (stop if stop is Node2D else level.get_node(stop as String)).global_position


func _cell() -> Vector2:
	return (player.global_position / 16.0).round()


func _floor_ahead(side: int) -> bool:
	var from: Vector2 = player.global_position + Vector2(side * 10, -6)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 20), player.collision_mask)
	query.exclude = [player.get_rid()]
	return not player.get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _report(road: String) -> void:
	places.append(["", frames, fight_frames, kills])
	for i in places.size() - 1:
		print("  %-34s %5.0f sn  (dövüş %3.0f, düşman %d)" % [places[i][0], (places[i + 1][1] - places[i][1]) / 60.0,
				(places[i + 1][2] - places[i][2]) / 60.0, places[i + 1][3] - places[i][3]])
	print("  düşmandan: %d vuruş, %.0f can" % [foe_hits, foe_loss])
	if slips > 0:
		print("  düşüp önceki basamaktan sürdü: %d" % slips)
	print("YOL %s%s: %.0f sn = %.1f dk | dövüş %.0f sn, bulmaca %.0f sn, düşman %d, can bitti %d, tutmayan %d%s%s" % [road, " (koşan)" if is_runner else "",
			frames / 60.0, frames / 3600.0, fight_frames / 60.0, puzzle_frames / 60.0, kills, falls, tries,
			", geçilen %s" % [ignored] if not ignored.is_empty() else "", " | TAKILDI: " + stuck if stuck != "" else ""])
