class_name ErlikHan
extends Boss
## Erlik Han: yeraltının hanı; saf kötü değil, alacaklı. Oyunun en uzun savaşı.
## Form 1: kılıç işler. Ruh hanın zincirini çözerse Erlik borcunu almaya diz çöker.
## Form 2: hanın kutunu üstüne giyer; kılıç işlemez. Ruh o kutu sökünce diz çöker, bir süre kılıca açılır.
## Form 3: alp'in kutunu çeker, bağ kopmaz: kut bedene geri fırlar, ikisi bir olur. Artık yalnızca kutu bedeniyle
## birken (Player.is_united) vuran alp yaralar; birlik Tin harcar, öbür vuruşlar Tin toplar.
## Yenilince ölmez, diz çöker ve otağında kalır (erlik_yield.gd).

@export var talk_reach := 130.0 ## Diz çökmüş Erlik'le konuşulan alanın eni, px

var phase := 1
var open_left := 0.0 ## Form 2'de kılıca açık kaldığı süre
var kneel_left := 0.0 ## Ruhun açtığı diz çökme; vuruşlar kısaltmaz

var _move: ErlikMove
var _critical_ready := false ## Diz çökünce yalnızca ilk vuruş kritiktir
var _was_winding_up := false
var _hinted := 0 ## İpucu yazılan son form
var _pending: Array[Dictionary] = [] ## Yerden çıkacaklar: {left, x, hand}
var _servants: Array[Node2D] = []

@onready var shroud: Node2D = $Shroud
@onready var talk: LoreSpot = $Soz ## Diz çökünce açılır
@onready var _frames := visual.sprite.sprite_frames


func _ready() -> void:
	super()
	var near := RectangleShape2D.new()
	near.size = Vector2(talk_reach, 40.0)
	(talk.look.get_node(^"CollisionShape2D") as CollisionShape2D).shape = near
	talk.look.enabled = false
	talk.look.body_entered.connect(func(_body: Node2D) -> void: # Kızıl gövdenin üstünde okunsun
		talk.look.prompt.self_modulate = GameFeel.unlit_color(Color.WHITE))
	talk.read.connect(func(index: int) -> void: _say(talk.lines[index]))


func _physics_process(delta: float) -> void:
	super(delta)
	if GameFeel.is_frozen():
		return
	var striking := hitbox.phase == Hitbox.Phase.ACTIVE
	if striking and _was_winding_up:
		_strike(hitbox.attack)
	_was_winding_up = hitbox.phase == Hitbox.Phase.WINDUP
	_raise_pending(delta)
	kneel_left = maxf(kneel_left - delta, 0.0)
	if open_left > 0.0:
		open_left -= delta
		if open_left <= 0.0 and phase == 2:
			AudioManager.play_at(&"seal_tie", global_position)
	if not is_dead() and not is_shifting() and phase < 3 and health.current <= health.max_health * form_floor() + 0.01:
		phase += 1
		state_machine.transition_to(&"PhaseShift")


func form() -> int:
	return phase


func form_count() -> int:
	return 3


func boss_stats() -> ErlikStats:
	return stats as ErlikStats


func is_shifting() -> bool:
	return state_machine.current.name == &"PhaseShift"


## Formun bittiği can oranı; vuruş bir formdan öbürüne taşmaz.
func form_floor() -> float:
	return [boss_stats().form_two_ratio, boss_stats().form_three_ratio, 0.0][phase - 1]


func reset() -> void:
	super()
	if arena == null or arena.is_defeated():
		return
	phase = 1
	open_left = 0.0
	kneel_left = 0.0
	_move = null
	_hinted = 0
	_clear_field()
	visual.set_frames(_frames)
	visual.size_scale = 1.0
	_apply_form()
	arena.get_node(^"HanChain").reset()
	# Birlik bu savaşta kazanılır: yenilen alp onu da yitirir, üçüncü formda yeniden açılır.
	GameManager.clear_flag(GameManager.UNITY)
	if target != null and target.is_united:
		target.unite(false)


func die() -> void:
	super()
	_clear_field()
	arena.get_node(^"HanChain").reset() # Hanın kutu zincirine döner


func stays_beaten() -> bool:
	return true


## Bölüme yenildikten sonra dönülünce: aynı yerde diz çökmüş durur.
func rest_beaten() -> void:
	phase = 3
	_apply_form()
	health.current = 0.0
	(state_machine.get_node(^"Dead") as Node).is_settled = true
	state_machine.transition_to(&"Dead")
	talk.look.enabled = true


func last_word() -> String:
	return talk.lines[0]


## Yenilince son sözü; sonra E ile yine konuşur. Sahne sözü kendi yazdıysa (`ErlikArena`) yalnızca konuşma açılır.
func speak_beaten(aloud := true) -> void:
	if aloud:
		(arena.owner as Level).hud.show_subtitle(last_word(), 5.0)
	talk.look.enabled = true


# ---- Hamleler ----

func moves() -> Array[ErlikMove]:
	return [boss_stats().moves_one, boss_stats().moves_two, boss_stats().moves_three][phase - 1]


func current_combo() -> Array[AttackData]:
	return _move.combo if _move != null else stats.combo


## Bekleme bitince uzaklığa uyan hamlelerden birini seçer; aynı hamleyi üst üste yapmaz.
func can_attack() -> bool:
	if _cooldown_left > 0.0 or not is_facing_target() or target == null or target.is_dead():
		return false
	var distance := absf(target.global_position.x - global_position.x)
	var options: Array[ErlikMove] = []
	var total := 0.0
	for move in moves():
		if move != _move and distance >= move.reach.x and distance <= move.reach.y:
			options.append(move)
			total += move.weight
	if options.is_empty():
		_move = null if distance <= stats.attack_range else _move
		return false
	var roll := randf() * total
	for move in options:
		roll -= move.weight
		if roll <= 0.0 or move == options[-1]:
			_move = move
			return true
	return false


func start_attack_cooldown() -> void:
	_cooldown_left = boss_stats().rest[phase - 1] + randf() * stats.cooldown_variance


func _strike(attack: AttackData) -> void:
	if attack.animation == "slam":
		GameFeel.slam(arena, global_position + Vector2(facing * 70.0, 0), 5.0)
		for side: int in [-1, 1]:
			for i in boss_stats().wave_count:
				# Dibi güvenlidir: kılıcı savuşturup yanında kalan, saplı kılıcın açıklığını kullanır.
				var x := global_position.x + side * (boss_stats().wave_gap + (50.0 if side == facing else 0.0) + i * boss_stats().wave_spacing)
				_pending.append({left = i * boss_stats().wave_delay, x = x, hand = false})
	elif attack.animation == "call" and _move != null:
		if _move.effect == ErlikMove.Effect.HANDS:
			for i in boss_stats().hand_count:
				_pending.append({left = i * boss_stats().hand_delay, x = NAN, hand = true})
		elif _move.effect == ErlikMove.Effect.INFERNO:
			_overflow()


## Ocak taşar: alev sütunları iki dalgada, ikincisi ilkinin aralarından çıkar.
func _overflow() -> void:
	var spacing := boss_stats().inferno_spacing
	var left := arena.global_position.x + arena.bounds.position.x
	for wave in 2:
		var x := left + spacing * (0.25 + 0.5 * wave)
		while x < left + arena.bounds.size.x:
			_pending.append({left = wave * boss_stats().inferno_delay, x = x, hand = false, slow = true})
			x += spacing


func _raise_pending(delta: float) -> void:
	for entry in _pending.duplicate():
		entry.left -= delta
		if entry.left > 0.0:
			continue
		_pending.erase(entry)
		var x: float = entry.x
		if is_nan(x):
			x = target.global_position.x
		if not is_equal_approx(arena.clamp_x(x, 6.0), x):
			continue
		var spike: RootSpike = (boss_stats().hand_scene if entry.hand else boss_stats().flame_scene).instantiate()
		if entry.get("slow", false):
			spike.warn_time = 0.9
		spike.position = Vector2(x, _spawn_position.y) - arena.global_position
		arena.add_child(spike)
		spike.launch(boss_stats().hand_attack if entry.hand else boss_stats().flame_attack, Vector2.DOWN)


# ---- Açıklıklar ----

## Kılıç şu an işler mi?
func is_vulnerable() -> bool:
	match phase:
		2:
			return open_left > 0.0
		3:
			return target != null and target.is_united
	return true


## Ruh hanın zincirini çözdü: Erlik verileni almaya döner, diz çöker (form 1).
func collect() -> void:
	if phase == 1 and not is_dead():
		_kneel(boss_stats().collect_time)


func is_collecting() -> bool:
	return kneel_left > 0.0


func can_be_ripped() -> bool:
	return phase == 2 and open_left <= 0.0 and not is_dead() and not is_intangible


## Ruh, üstüne giydiği han kutunu söker: diz çöker ve kılıca açılır.
func rip_kut(_duration: float) -> void:
	open_left = boss_stats().open_time
	_kneel(boss_stats().rip_kneel)


func _kneel(duration: float) -> void:
	hitbox.cancel()
	velocity.x = 0.0
	stun_time = duration
	kneel_left = duration
	_critical_ready = true
	state_machine.transition_to(&"Stunned")
	visual.flash()
	AudioManager.play_at(&"erlik_roar", global_position)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_intangible or is_dead() or is_shifting():
		return Hurtbox.Result.IGNORED
	if not is_vulnerable():
		return _glance(hit)
	if is_collecting():
		if not _critical_ready:
			hit.critical_multiplier = 1.0
		_critical_ready = false
	var room := health.current - health.max_health * form_floor()
	var scale := hit.critical_multiplier if state_machine.current.name == &"Stunned" else 1.0
	if phase < 3:
		hit.damage = minf(hit.damage, room / scale)
	return super(hit)


## Vuruş seker: can gitmez. Oyuncu yine de Tin toplar (form 3'ün düzeni budur).
func _glance(hit: HitInfo) -> Hurtbox.Result:
	hit.damage = 0.0
	hit.is_glancing = true
	hit.blood = shroud.color()
	shroud.ring()
	if _hinted < phase:
		_hinted = phase
		_say(boss_stats().hint_two if phase == 2 else boss_stats().hint_three)
	return Hurtbox.Result.HIT


## Ruhun açtığı diz çökmeyi vuruşlar kısaltmaz.
func _react(hit: HitInfo) -> void:
	if not is_collecting():
		super(hit)


# ---- Formlar ----

## Formun sayıları, çizimi ve havası.
func _apply_form() -> void:
	hitbox.tempo = boss_stats().tempo[phase - 1]
	hitbox.power = boss_stats().power[phase - 1]
	if phase == 3:
		visual.set_frames(boss_stats().form_three_frames)
		create_tween().tween_property(visual, "size_scale", boss_stats().form_three_scale, 0.6)


func summon_servants() -> void:
	for i in boss_stats().servant_count:
		var yek: Node2D = boss_stats().servant.instantiate()
		yek.name = "ErlikYek%d" % (i + 1)
		yek.position = Vector2(arena.clamp_x(target.global_position.x + (-230.0 if i == 0 else 230.0), 40.0), global_position.y)
		get_parent().add_child(yek)
		_servants.append(yek)


func _clear_field() -> void:
	_pending.clear()
	for yek in _servants:
		if is_instance_valid(yek):
			yek.queue_free()
	_servants.clear()


func _say(text: String) -> void:
	(arena.owner as Level).hud.show_subtitle(text)
