class_name TemirKan
extends Enemy
## Temir Kan: Erlik'in oğullarından (İnan s. 40), demirhanenin bekçisi. Mini boss.
## Demir pulları kılıcı tutar: pullar yerindeyken vuruşun yalnızca bir payı geçer (`armor_ratio`).
## Ruh her koparışta bir pul düşürür; pul kalmayınca kılıç tam işler. Üç saldırıda bir örs çekicini yere
## indirir, iki yanına kızgın demir saçar (parry edilmez, demir birkaç saniye yanar).

@export var slam_attack: AttackData ## Yere iniş
@export var iron_attack: AttackData ## Saçılan kızgın demirin vuruşu
@export var slam_every := 3
@export var plates := 3
@export var armor_ratio := 0.35 ## Bütün pullar yerindeyken geçen pay
@export var iron_spread := 46.0 ## Kızgın demirin indiği yere uzaklığı

var plates_left := 3
var _attacks := 0
var _slam_next := false
var _was_windup := false
var _previous_state := &""


func _ready() -> void:
	super()
	state_machine.state_changed.connect(_on_state_changed)


func reset() -> void:
	plates_left = plates
	_attacks = 0
	_slam_next = false
	super()
	_tint_plates()


func current_combo() -> Array[AttackData]:
	if _slam_next and slam_attack != null:
		return [slam_attack]
	return stats.combo


## Pulların bıraktığı pay: hepsi yerindeyken `armor_ratio`, hiç kalmayınca tam.
func damage_ratio() -> float:
	return lerpf(1.0, armor_ratio, float(plates_left) / float(plates))


func rip_kut(duration: float) -> void:
	if plates_left > 0:
		plates_left -= 1
		AudioManager.play_at(&"ring_glance", global_position)
		_tint_plates()
	super(duration)


func _physics_process(delta: float) -> void:
	super(delta)
	var windup := hitbox.phase == Hitbox.Phase.WINDUP and hitbox.attack == slam_attack
	if _was_windup and not windup and hitbox.phase == Hitbox.Phase.ACTIVE:
		_scatter_iron()
	_was_windup = windup


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	hit.damage *= damage_ratio()
	return super(hit)


## Her saldırı bitince sayılır; sırası gelen saldırı yere iniştir.
func _on_state_changed(state_name: StringName) -> void:
	if _previous_state == &"Attack" and state_name != &"Attack":
		_attacks += 1
		_slam_next = _attacks % slam_every == slam_every - 1
	_previous_state = state_name


func _scatter_iron() -> void:
	GameFeel.shake(6.0)
	if iron_attack == null or iron_attack.projectile == null:
		return
	for side: int in [-1, 1]:
		var iron: Node2D = iron_attack.projectile.instantiate()
		iron.position = position + Vector2(side * iron_spread, 0.0)
		get_parent().add_child(iron)
		iron.launch(iron_attack, Vector2(side, 0))


## Pullar düştükçe demirin koru görünür.
func _tint_plates() -> void:
	var lost := 1.0 - float(plates_left) / float(plates)
	visual.modulate = Color(1.0, 1.0, 1.0).lerp(Color(1.35, 0.8, 0.6), lost)
