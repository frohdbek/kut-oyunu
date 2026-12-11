class_name ErlikHan
extends Boss
## Erlik Han: yeraltının hanı; saf kötü değil, alacaklı. Hanın ruhu otağında zincirlidir; borç ödenmeden
## Erlik'e kılıç az işler (`debt_ratio`). Ruh hanın zincirini çözünce Erlik borcunu almaya döner, diz çöker:
## o arada tam yaralanır, ilk vuruş kritiktir. Can yarıya inince öfkelenir ve iki Yek çağırır.

@export var debt_ratio := 0.25 ## Borç ödenmemişken vuruşun geçen payı
@export var collect_time := 5.0 ## Hanın ruhunu alırken diz çöktüğü süre
@export var servant: PackedScene
@export var servant_count := 2

var phase := 1


func _physics_process(delta: float) -> void:
	super(delta)
	if phase == 1 and not is_dead() and health.current <= health.max_health * 0.5:
		phase = 2
		_enrage()


func reset() -> void:
	super()
	phase = 1


func can_be_ripped() -> bool:
	return false


## Ruh hanın zincirini çözdü: Erlik verileni almaya döner, diz çöker.
func collect() -> void:
	if is_dead():
		return
	hitbox.cancel()
	velocity.x = 0.0
	stun_time = collect_time
	state_machine.transition_to(&"Stunned")
	visual.flash()
	AudioManager.play_at(stats.alert_sound, global_position)


func is_collecting() -> bool:
	return state_machine.current.name == &"Stunned"


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if not is_collecting():
		hit.damage *= debt_ratio
	return super(hit)


func _enrage() -> void:
	if arena != null:
		arena.set_rage(true)
	if servant == null or arena == null:
		return
	for i in servant_count:
		var yek: Node2D = servant.instantiate()
		yek.name = "ErlikYek%d" % (i + 1)
		yek.position = Vector2(arena.clamp_x(arena.global_position.x + (60.0 if i == 0 else 540.0), 40.0), global_position.y)
		get_parent().add_child(yek)
