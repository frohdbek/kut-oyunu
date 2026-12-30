class_name Albasti
extends Boss
## Üç formun çizimi ve vuruş alanı ayrıdır (AlbastiForm): kambur, dört ayak, saçtan yükselen.
## Form 1: pençe kombosu, yere çakılma, ışınlanma.
## Form 2: arena kararır, yalnızca ışıkta görünür ve gölge klonları çağırır; saçını yere vurur, üst üste çakılır.
## Form 3: kendisi hayalet olur: kılıç içinden geçer, arenayı boydan boya süzülür. Ruh kutunu koparınca diz çöker,
## ete kemiğe bürünür ve yalnızca o sürede kılıçla yaralanır; süre bitince yine hayalete döner.

const FORMS := "res://data/enemies/albasti_form_%d.tres"
const GHOST_EDGE := Color(0.55, 0.92, 1.0, 0.55) ## Hayaletin soğuk kenarı
const SOLID_EDGE := Color(1.0, 0.72, 0.3, 0.9) ## Kılıca açıkken sıcak kenar
const SOLID_WARN := 1.4 ## Açıklığın son bu kadarında kenar yanıp söner, sn

var phase := 1
var shown_form := 0 ## Çizimi görünen form; geçişin ortasında `phase`e yetişir
var lit_height := 60.0 ## Ateşin aydınlattığı yeri, ayaktan yukarı; form değişince aydınlanma payı değişmez
var shade := 0.0 ## Form geçişinde karanlık gövdeyi örter (ArenaDarkness)
var is_casting := false
var is_ghost := false
var solid_damage := 0.0 ## Bu açıklıkta yediği hasar; `solid_limit` dolunca yine hayalet olur
var solid_left := 0.0 ## Form 3'te kılıca açık kaldığı süre

var _hinted := false
var _look: AlbastiForm
var _hurt := RectangleShape2D.new()
var _body := RectangleShape2D.new()
var _asked := "" ## Arka planda yüklenen form
var _ripple: Tween
var _clones: Array[Enemy] = []
var _clone_cooldown_left := 0.0

@onready var eye_glow: AnimatedSprite2D = $EyeGlow
@onready var slam_marker: Node2D = $SlamMarker
@onready var lights: CanIsiklari = $Visual/CanIsiklari
@onready var hurt_shape: CollisionShape2D = $Hurtbox/CollisionShape2D


func _ready() -> void:
	hurt_shape.shape = _hurt
	($CollisionShape2D as CollisionShape2D).shape = _body
	show_form(1)
	super()


func _physics_process(delta: float) -> void:
	super(delta)
	_clone_cooldown_left -= delta
	if phase == 3 and not is_ghost and not GameFeel.is_frozen():
		solid_left -= delta
		if solid_left <= 0.0 and state_machine.current.name not in [&"Fade", &"PhaseShift", &"Dead"]:
			state_machine.transition_to(&"Fade")
	hurt_shape.position.x = _look.hurt.get_center().x * facing
	_paint_edge()
	# Karanlıkta görünmese de saldırı hazırlığında gözleri parlar. Göz katmanı gövdeyle aynı kareyi gösterir.
	eye_glow.visible = phase >= 2 and (hitbox.phase == Hitbox.Phase.WINDUP or is_casting)
	eye_glow.modulate.a = 1.0 - visual.dissolve
	eye_glow.scale = visual.sprite.scale * Vector2(facing, 1)
	eye_glow.animation = visual.sprite.animation
	eye_glow.frame = visual.sprite.frame
	eye_glow.queue_redraw()
	if arena != null and arena.is_fighting and not is_dead() and state_machine.current.name != &"PhaseShift":
		lights.settle(_form_share())


## Bu formdaki canın kalan payı: 1 formun başı, 0 sonu.
func _form_share() -> float:
	var own := boss_stats()
	var tops: Array[float] = [1.0, own.phase_two_ratio, own.phase_three_ratio, 0.0]
	return inverse_lerp(tops[phase], tops[phase - 1], health.current / health.max_health)


func points() -> AlbastiNoktalari:
	return _look.points if _look != null else null


## Formun çizimi, vurulan alanı, yol kesen bedeni ve gölgesi birlikte değişir. Sıradaki form arka planda yüklenir.
func show_form(number: int) -> void:
	if number != shown_form:
		shown_form = number
		_look = load(FORMS % number)
		visual.set_frames(_look.frames)
		eye_glow.sprite_frames = _look.frames
		var paint := eye_glow.material as ShaderMaterial
		paint.set_shader_parameter(&"eye", _look.shine[0])
		paint.set_shader_parameter(&"mouth", _look.shine[1])
	_hurt.size = _look.hurt.size
	hurtbox.position.y = _look.hurt.get_center().y
	hurt_shape.position = Vector2(_look.hurt.get_center().x * facing, 0)
	_body.size = _look.body
	$CollisionShape2D.position.y = -_look.body.y * 0.5
	$Shadow.half_width = _look.shadow
	_ask(number + 1)


## Tek seferde bir form istenir; yüklenen, geçişte `show_form` alana kadar bellekte bekler.
func _ask(number: int) -> void:
	if number > form_count() or arena == null or not arena.is_fighting or _asked == FORMS % number:
		return
	_asked = FORMS % number
	ResourceLoader.load_threaded_request(_asked)


func wake() -> void:
	super()
	_ask(shown_form + 1)


## Hayalet soğuk, kılıca açık beden sıcak kenarlıdır; açıklık biterken kenar yanıp söner.
func _paint_edge() -> void:
	if phase < 3 or is_dead() or state_machine.current.name == &"PhaseShift":
		visual.outline = Color(GHOST_EDGE, 0.0)
	elif is_ghost:
		visual.outline = GHOST_EDGE
	else:
		var blink := 1.0 if solid_left > SOLID_WARN else 0.35 + 0.65 * absf(sin(solid_left * 9.0))
		visual.outline = Color(SOLID_EDGE, SOLID_EDGE.a * blink)
	if state_machine.current.name != &"PhaseShift" and not is_dead():
		lights.strength = move_toward(lights.strength, 1.0 if phase < 3 else 1.4 if is_ghost else 0.55, 0.04)


func form() -> int:
	return phase


func form_count() -> int:
	return 3


func boss_stats() -> AlbastiStats:
	return stats as AlbastiStats


func current_combo() -> Array[AttackData]:
	return stats.combo if phase == 1 else boss_stats().phase_two_combo


func think_time() -> float:
	var limits: Vector2 = [boss_stats().think_time, boss_stats().phase_two_think_time, boss_stats().phase_three_think_time][phase - 1]
	return randf_range(limits.x, limits.y)


## Formun hamleleri: ad → ağırlık.
func moves(is_close: bool) -> Dictionary[StringName, float]:
	var own := boss_stats()
	match phase:
		1:
			return own.close_moves if is_close else own.far_moves
		2:
			return own.phase_two_close_moves if is_close else own.phase_two_far_moves
	return own.phase_three_close_moves if is_close else own.phase_three_far_moves


## Yerden fırlayan saç kazığı; `delay` kadar geç çıkar.
func raise_hair(x: float, delay := 0.0) -> void:
	if not is_equal_approx(arena.clamp_x(x, 8.0), x):
		return
	var hair: RootSpike = boss_stats().hair_scene.instantiate()
	hair.position = Vector2(x, floor_y()) - arena.global_position
	hair.warn_time += delay
	arena.add_child(hair)
	hair.launch(boss_stats().hair_attack, Vector2.DOWN)


## Hayalete döner: kılıç işlemez, saydamlaşır.
func become_ghost() -> void:
	is_ghost = true
	_paint_ghost()


func show_spirit(_active: bool) -> void:
	if is_ghost and not is_dead():
		_paint_ghost()


func can_be_ripped() -> bool:
	return is_ghost and not is_dead() and not is_intangible and state_machine.current.name != &"Stunned"


## Ruh kutunu koparır: diz çöker, bir süre ete kemiğe bürünür.
func rip_kut(_duration: float) -> void:
	is_ghost = false
	solid_left = boss_stats().solid_time
	solid_damage = 0.0
	hitbox.cancel()
	create_tween().tween_property(visual, "modulate", Color.WHITE, 0.2)
	super(boss_stats().solid_stun)
	is_ripped = false # Bitirici değil, açıklık: ilk vuruş kritiktir
	AudioManager.play_at(&"albasti_scream", global_position)


func _paint_ghost() -> void:
	var color := boss_stats().ghost_color
	if target != null and target.is_spirit_out():
		color.a = 0.95
	create_tween().tween_property(visual, "modulate", color, 0.3)


## Geçişin doruğu (PhaseShift çağırır): formun havası, müziği, boyası.
func enter_form() -> void:
	arena.set_rage(true)
	if phase == 2:
		arena.set_darkness(true)
		return
	_clear_clones()
	arena.darkness.fade_to(boss_stats().phase_three_darkness)


func blocks_body() -> bool:
	return super() and not is_ghost and not is_intangible


func floor_y() -> float:
	return _spawn_position.y


## Hedefin arkasında, arenanın içinde kalan bir nokta.
func teleport_behind_target() -> void:
	var offset := -target.facing * boss_stats().teleport_distance
	var x := target.global_position.x + offset
	if not is_equal_approx(arena.clamp_x(x, boss_stats().wall_margin), x):
		x = target.global_position.x - offset
	global_position = Vector2(arena.clamp_x(x, boss_stats().wall_margin), floor_y())
	facing = 1 if target.global_position.x > x else -1


func can_summon() -> bool:
	return phase == 2 and _clone_cooldown_left <= 0.0 and _clones.is_empty()


func summon_clones() -> void:
	_clone_cooldown_left = boss_stats().clone_cooldown
	for i in boss_stats().clone_count:
		var side := 1 if i % 2 == 0 else -1
		var x := target.global_position.x + side * boss_stats().clone_distance
		var clone: Enemy = boss_stats().clone_scene.instantiate()
		clone.position = Vector2(arena.clamp_x(x, boss_stats().wall_margin), floor_y()) - arena.global_position
		clone.start_facing = -side
		clone.died.connect(_clones.erase)
		_clones.append(clone)
		arena.add_child(clone)


func reset() -> void:
	super()
	if arena == null or arena.is_defeated():
		return
	phase = 1
	shade = 0.0
	_asked = ""
	show_form(1)
	lights.reset()
	is_casting = false
	_make_solid()
	_hinted = false
	_clone_cooldown_left = 0.0
	_clear_clones()
	arena.set_darkness(false)


func die() -> void:
	super()
	_make_solid()
	_clear_clones()
	arena.set_darkness(false)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_ghost and not is_intangible and not is_dead() and not hit.attack.is_spell:
		_pass_through(hit.direction)
		return Hurtbox.Result.IGNORED
	var before := health.current
	var result := super(hit)
	if is_dead():
		return result
	if phase == 3:
		solid_damage += before - health.current
		if solid_damage >= health.max_health * boss_stats().solid_limit:
			solid_left = 0.0
		return result
	var limit := boss_stats().phase_two_ratio if phase == 1 else boss_stats().phase_three_ratio
	if health.current <= health.max_health * limit:
		phase += 1
		state_machine.transition_to(&"PhaseShift")
	return result


func _make_solid() -> void:
	is_ghost = false
	solid_left = 0.0
	visual.modulate = Color.WHITE


## Kılıç hayaletin içinden geçer; ilk seferinde nedeni yazılır.
func _pass_through(direction: int) -> void:
	if not _hinted:
		_hinted = true
		(arena.owner as Level).hud.show_subtitle(boss_stats().ghost_hint)
	if _ripple != null and _ripple.is_running():
		return
	AudioManager.play_at(&"spirit_leave", global_position)
	_ripple = create_tween()
	_ripple.tween_property(visual.sprite, "position:x", direction * 4.0 * facing, 0.1)
	_ripple.tween_property(visual.sprite, "position:x", 0.0, 0.25)


func _clear_clones() -> void:
	for clone in _clones:
		clone.queue_free()
	_clones.clear()
