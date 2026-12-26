class_name Suyla
extends Enemy
## Suyla Kırığı: göğün koruyucu gözcüsü, artık kırık. Kutu bedeninden kopuk alp'i kötü ruh sanır, yolundan kovar.
## Yakındakini ayçadan orağıyla iki kez biçer (parry edilir). Uzaktakine gözünü diker: gözünden ince bir çizgi iner, çizgi
## donunca oradan ışık geçer (kalkan tutar, parry edilmez, takla içinden geçer, zıplanır). Bakıştan sonra gözü sönük
## kalır. Yalnızca kendi dalına basana saldırır.

const BEAM_HEIGHT := -35.0

@export var gaze_attack: AttackData
@export var gaze_range := 190.0
@export var gaze_near := 66.0 ## Bundan yakındakine bakmaz, biçer
@export var gaze_cooldown := 3.4
@export var eye := Vector2(21, -35) ## Bakarken gözün yeri

var _gaze_left := 0.0
var _combo: Array[AttackData] = []
var _reach := 0.0

@onready var _beam: Line2D = $Beam
@onready var _shade: Line2D = $Beam/Shade ## Işının koyu kılıfı: aydınlık gökte de seçilsin
@onready var _core: Line2D = $Beam/Core


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_gaze_left -= delta
	super(delta)
	_show_beam()


func reset() -> void:
	super()
	_gaze_left = 0.0
	_beam.hide()


func current_combo() -> Array[AttackData]:
	return _combo if not _combo.is_empty() else stats.combo


func can_attack() -> bool:
	if target == null or not target.is_on_floor() or not super():
		return false
	if _can_gaze() and absf(target.global_position.x - global_position.x) > gaze_near:
		_combo = [gaze_attack]
		_gaze_left = gaze_cooldown
	else:
		_combo = stats.combo
	return true


func is_in_attack_position(range_ratio: float) -> bool:
	return can_sense_target((gaze_range if _can_gaze() else stats.attack_range) * range_ratio) and _has_line_of_sight()


func _can_gaze() -> bool:
	return gaze_attack != null and _gaze_left <= 0.0


## Işık gözden çıkar, alp'in göğüs hizasında dümdüz uzanır; duvarda biter.
func _show_beam() -> void:
	var is_gazing := hitbox.attack == gaze_attack and hitbox.phase in [Hitbox.Phase.WINDUP, Hitbox.Phase.ACTIVE] \
			and state_machine.current.name == &"Attack"
	is_gazing = is_gazing and (hitbox.phase == Hitbox.Phase.ACTIVE or hitbox.progress() > 0.5) # Başını indirince
	_beam.visible = is_gazing
	if not is_gazing:
		return
	var from := global_position + Vector2(0, BEAM_HEIGHT)
	var hit := get_world_2d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters2D.create(from, from + Vector2(facing * (gaze_range + 30.0), 0), 1))
	_reach = absf(hit.position.x - from.x) if not hit.is_empty() else gaze_range + 30.0
	var points := PackedVector2Array([Vector2(eye.x * facing, eye.y), Vector2(_reach * facing, BEAM_HEIGHT)])
	_beam.points = points
	_core.points = points
	_shade.points = points
	var strikes := hitbox.phase == Hitbox.Phase.ACTIVE
	var ready_now := hitbox.windup_left() < 0.25
	_beam.width = 13.0 * (1.0 - hitbox.progress() * 0.5) if strikes else (3.0 if ready_now else 1.5)
	_shade.width = _beam.width + (6.0 if strikes else 3.5)
	_shade.default_color.a = 0.9 if strikes or ready_now else 0.35 + 0.4 * hitbox.progress()
	_core.width = _beam.width * 0.45 if strikes else 1.0
	_beam.default_color = Color(1, 0.62, 0.12, 1.0) if strikes else Color(1, 0.7, 0.2, 1.0 if ready_now else 0.5 + 0.4 * hitbox.progress())
	_core.visible = strikes or ready_now
