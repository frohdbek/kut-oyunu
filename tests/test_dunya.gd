extends SceneTree
## Yaşayan dünya testi: rüzgâr, otu eğenler, uçuşanların haritası, su ve ateşin gölgesi.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_dunya.gd

const Tiles := preload("res://tools/environment/ground_tiles.gd")
const LEVELS: Dictionary[String, String] = {
	"Oba": "res://scenes/levels/oba/yagmalanmis_oba.tscn",
	"Kara Orman": "res://scenes/levels/orman/kara_orman.tscn",
}
const ALL_LEVELS := [
	"res://scenes/levels/oba/yagmalanmis_oba.tscn",
	"res://scenes/levels/oba/mezar_yolu.tscn",
	"res://scenes/levels/yazi/kurgan_yazisi.tscn",
	"res://scenes/levels/orman/kara_orman.tscn",
	"res://scenes/levels/magara/tepegoz_magarasi.tscn",
	"res://scenes/levels/yazi/ak_yazi.tscn",
	"res://scenes/levels/bayterek/bayterek_dallari.tscn",
	"res://scenes/levels/yer_ucu/yer_ucu.tscn",
	"res://scenes/levels/tamu/tamu.tscn",
	"res://scenes/levels/kok/kokun_dibi.tscn",
]
const SOLID: Array[StringName] = [&"earth", &"stone"]

var _failures := 0
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	var save := root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	_test_rows()
	for place in LEVELS:
		_level = load(LEVELS[place]).instantiate()
		root.add_child(_level)
		await _frames(10)
		_player = _level.player
		call_group(&"enemies", &"set_physics_process", false)
		_test_wind(place)
		_test_air(place)
		_test_water_places(place)
		if place == "Oba":
			await _test_walkers()
			await _test_puddle()
			await _test_fire()
		_level.queue_free()
		await _frames(3)
	await _test_passages()
	_test_rest_places()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Gölgelendirici karo türünü satırından tanır; karo düzeni değişirse burada yakalanır.
func _test_rows() -> void:
	var rows := [&"grass", &"weeds", &"hanging", &"lip", &"bank"].map(func(strip: StringName) -> int: return Tiles.STRIPS[strip].x)
	_check("rüzgârın bildiği karo satırları değişmemiş %s" % [rows], rows == [10, 11, 13, 15, 19])


func _test_wind(place: String) -> void:
	var material: ShaderMaterial = _level.get_node("Grass").material
	_check("%s: ot, püskül ve sırt aynı rüzgârda" % place, material != null and ["Weeds", "Lips", "Bank"].all(
			func(layer: String) -> bool: return _level.get_node(layer).material == material))
	_check("%s: çarpışan zemin kıpırdamaz" % place, _level.tiles.material == null or _level.tiles.material.shader != material.shader)


func _test_air(place: String) -> void:
	var air: Node2D = _level.get_node("Air")
	var map: Image = air._open_map(_level.tiles.get_used_rect())
	var inside: Vector2i = {"Oba": Vector2i(75, 33), "Kara Orman": Vector2i(120, 41)}[place]
	var outside: Vector2i = {"Oba": Vector2i(75, 15), "Kara Orman": Vector2i(35, 18)}[place]
	var buried: Vector2i = {"Oba": Vector2i(75, 22), "Kara Orman": Vector2i(35, 30)}[place]
	_check("%s: açık hava, yeraltı ve toprak ayrılıyor" % place, map.get_pixelv(outside).r > 0.9 and map.get_pixelv(outside).g < 0.1
			and map.get_pixelv(inside).g > 0.9 and map.get_pixelv(buried).a < 0.1)
	_check("%s: hava kameranın çevresinde" % place, air.global_position.distance_to(_player.camera.get_screen_center_position()) < 4.0)


## Birikinti dolu zeminin üstünde, gölet dolu toprağın önünde durmalı.
func _test_water_places(place: String) -> void:
	var waters := get_nodes_in_group(&"waters")
	var wrong: Array[String] = []
	for water: Node2D in waters:
		var half: float = water.size.x * 0.5
		for x in range(int(water.position.x - half), int(water.position.x + half), 8):
			var floor_cell: Vector2i = _level.tiles.local_to_map(Vector2(x, water.position.y + 1.0))
			var bottom: int = 0 if water.is_puddle else int(water.size.y + 10.0) / 16
			if _is_solid(floor_cell + Vector2i.UP) or not range(bottom + 1).all(func(y: int) -> bool: return _is_solid(floor_cell + Vector2i(0, y))):
				wrong.append(water.name)
				break
	_check("%s: %d su da yerinde %s" % [place, waters.size(), wrong], waters.size() >= 4 and wrong.is_empty())


func _test_walkers() -> void:
	set_group(&"enemies", &"process_mode", Node.PROCESS_MODE_DISABLED) # Kurt yolu kesmesin
	_player.respawn(Vector2(2180, 320))
	await _frames(20)
	var air: Node2D = _level.get_node("Air")
	var found := Array(air.walkers()).filter(func(walker: Vector4) -> bool: return Vector2(walker.x, walker.y).distance_to(_player.global_position) < 1.0)
	_check("oyuncu otu eğiyor", found.size() == 1 and found[0].z > 8.0 and is_zero_approx(found[0].w))
	Input.action_press(&"move_right")
	await _frames(20)
	_check("yürürken ot gittiği yöne yatıyor", Array(air.walkers()).any(func(walker: Vector4) -> bool: return walker.w > 0.3))
	Input.action_release(&"move_right")
	Input.action_press(&"jump")
	await _frames(14)
	Input.action_release(&"jump")
	_check("havadayken otu eğmiyor", not Array(air.walkers()).any(
			func(walker: Vector4) -> bool: return absf(walker.x - _player.global_position.x) < 1.0))
	await _frames(60)


func _test_puddle() -> void:
	var puddle: Node2D = _level.get_node("Puddle2")
	puddle._set_active(true)
	_player.respawn(puddle.global_position)
	await _frames(80)
	_check("durunca su duruluyor", puddle.ring_count() == 0)
	Input.action_press(&"move_right")
	await _frames(12)
	_check("yürüyünce halka çıkıyor", puddle.ring_count() > 0)
	Input.action_release(&"move_right")
	await _frames(90)
	_check("halkalar sönüyor", puddle.ring_count() == 0)
	puddle._drops.emitting = false
	_player.respawn(puddle.global_position - Vector2(0, 60))
	await _frames(40)
	_check("üstüne düşünce sıçrıyor", puddle.ring_count() > 0)
	puddle._set_active(false)
	_check("ekran dışında ekranı kopyalamıyor", not puddle._copy.visible and not puddle.is_physics_processing())


func _test_fire() -> void:
	var fire: Vector2 = _level.get_node("Campfire2").global_position
	var shadow: Node2D = _player.get_node("Shadow")
	_player.respawn(fire + Vector2(40, 0))
	await _frames(60)
	_check("gölge ateşten öteye uzuyor (sağda)", shadow._lean > 0.2 and shadow._occluder.visible)
	_player.respawn(fire - Vector2(40, 0))
	await _frames(60)
	_check("gölge ateşten öteye uzuyor (solda)", shadow._lean < -0.2)
	_player.respawn(Vector2(1990, 288))
	await _frames(90)
	var far := get_nodes_in_group(&"shadow_fires").all(func(light: Node2D) -> bool:
		return light.global_position.distance_to(shadow.global_position) > shadow.fire_reach)
	_check("ateş yokken uzamıyor", far and is_zero_approx(shadow._lean) and not shadow._occluder.visible)
	var lights: Array = _level.get_node("Campfire2/Glow")._lights.keys()
	_check("ateşin gölgesi yalnızca arkadaki yüzeylerde", lights.size() == 2 and lights.all(
			func(light: PointLight2D) -> bool: return not light.shadow_enabled or light.range_z_max < 0))


## Bütün bölge geçitleri ve kapılar (OD2-03): yol görünür biçimde açık olmalı, alp karonun içinden geçmemeli.
## Çıkıştan sonra yol ya haritanın kenarına kadar sürer ya da boyalı ağızla (karanlık, ışık) biter;
## üstü kayayla örtülü yolun ardında gök değil duvar görünür. Kapılar dolu karonun içinde durmaz.
func _test_passages() -> void:
	var pairs: Dictionary[String, int] = {}
	for path: String in ALL_LEVELS:
		_level = load(path).instantiate()
		root.add_child(_level)
		await _frames(2)
		var place: String = path.get_file().get_basename()
		var used: Rect2i = _level.tiles.get_used_rect()
		for exit: Node2D in get_nodes_in_group(&"level_exits"):
			pairs[exit.exit_id] = pairs.get(exit.exit_id, 0) + 1
			var feet: Vector2i = _level.tiles.local_to_map(exit.global_position + Vector2(0, -2))
			var way := int(exit.heading())
			var back := floori(absf(exit.arrival_offset.x) / 16.0)
			var blocked: Array[Vector2i] = []
			var sky: Array[Vector2i] = []
			var ahead := 0
			for step in range(-back, 40):
				var x := feet.x + step * way
				if x < used.position.x or x >= used.end.x:
					ahead = 99 # Yol haritanın kenarından çıkıyor
					break
				var column := range(3).map(func(up: int) -> Vector2i: return Vector2i(x, feet.y - up))
				if column.any(_is_solid):
					if step <= 0:
						blocked.append(column[0])
					break
				ahead = step
				if _has_roof(Vector2i(x, feet.y)) and column.any(func(cell: Vector2i) -> bool: return _level.get_node("BackTiles").get_cell_source_id(cell) == -1):
					sky.append(column[0])
			_check("%s %s: yol açık %s" % [place, exit.name, blocked], blocked.is_empty())
			_check("%s %s: kayanın altındaki yolun ardı duvar %s" % [place, exit.name, sky], sky.is_empty())
			var painted := roundi(exit.mouth_length / 16.0)
			_check("%s %s: yol duvarda bitmiyor (%d karo açık, %d boyalı)" % [place, exit.name, ahead, painted], ahead == 99 or (painted > 0 and painted >= ahead))
			_check("%s %s: üstünden atlanamıyor" % [place, exit.name], exit.get_node("CollisionShape2D").shape.size.y >= 64.0)
		for gate: Node2D in _level.find_children("*", "StaticBody2D", true, false):
			if gate.get_script() == load("res://scenes/objects/shortcut_gate.gd") or gate.name in [&"ExitDoor", &"Door"]:
				var cell: Vector2i = _level.tiles.local_to_map(gate.get_node("CollisionShape2D").global_position)
				_check("%s %s: kapı açıklıkta duruyor %s" % [place, gate.name, cell], not _is_solid(cell) and not _is_solid(cell + Vector2i.UP))
		_level.queue_free()
		await _frames(2)
	_check("her geçidin karşılığı var %s" % [pairs], pairs.values().all(func(count: int) -> bool: return count == 2))


## Her bölgenin dinlenme yeri kendine aittir (OT-34) ve Asena her birinde konuşur.
func _test_rest_places() -> void:
	var owners := {}
	for path: String in ALL_LEVELS:
		if "kokun_dibi" in path: # Ağacı yoktur: inince kendiliğinden kaydedilir (MD-40)
			continue
		var level: Node = load(path).instantiate()
		var looks := {}
		for tree in level.find_children("*", "SacredTree", true, false):
			looks[tree.get_node("Visual/Sprite").sprite_frames.resource_path] = true
			_check("%s: Asena konuşuyor" % tree.tree_id, not tree.guide_lines.is_empty())
		_check("%s: tek ve kendine ait dinlenme yeri" % path.get_file(), looks.size() == 1 and not owners.has(looks.keys()[0]))
		for look in looks:
			owners[look] = path
		level.free()


func _has_roof(cell: Vector2i) -> bool:
	return range(3, 9).any(func(up: int) -> bool: return _is_solid(cell - Vector2i(0, up)))


func _is_solid(cell: Vector2i) -> bool:
	var data: TileData = _level.tiles.get_cell_tile_data(cell)
	return data != null and data.get_custom_data("kind") in SOLID


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
