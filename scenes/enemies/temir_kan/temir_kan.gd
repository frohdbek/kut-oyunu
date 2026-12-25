class_name TemirKan
extends Enemy
## Temir Kan: Erlik'in oğullarından (İnan s. 40), demirhanenin bekçisi. Mini boss.
## Demir pulları kılıcı tutar: pullar yerindeyken vuruşun yalnızca bir payı geçer (`armor_ratio`).
## Ruh her koparışta bir pul düşürür (`plate_frames`); pul kalmayınca kılıç tam işler.
## Dibindekine omuz vurur (parry edilir), ardından ayağını yere basar. Uzaktakine zincirli çokmarını atar: baş gider ve
## döner (`Cokmar`, kalkan tutar). Üç saldırıda bir çokmarı yere çakar, iki yanına kızgın demir saçar.

@export var slam_attack: AttackData ## Yere iniş
@export var iron_attack: AttackData ## Saçılan kızgın demirin vuruşu
@export var throw_attack: AttackData ## Zincirli çokmar
@export var throw_near := 66.0 ## Bundan yakındakine atmaz
@export var throw_range := 178.0
@export var throw_cooldown := 3.6
@export var slam_every := 3
@export var plates := 3
@export var armor_ratio := 0.35 ## Bütün pullar yerindeyken geçen pay
@export var iron_spread := 46.0 ## Kızgın demirin indiği yere uzaklığı
@export var plate_frames: Array[SpriteFrames] = [] ## Sırası kalan pul sayısıdır
@export var plate_glows: Array[SpriteFrames] = []

var plates_left := 3
var _attacks := 0
var _slam_next := false
var _was_windup := false
var _throw_left := 0.0
var _previous_state := &""
var _combo: Array[AttackData] = []


func _ready() -> void:
	super()
	state_machine.state_changed.connect(_on_state_changed)


func reset() -> void:
	plates_left = plates
	_attacks = 0
	_slam_next = false
	_throw_left = 0.0
	super()
	_show_plates()


func current_combo() -> Array[AttackData]:
	return _combo if not _combo.is_empty() else stats.combo


func can_attack() -> bool:
	if not super():
		return false
	_combo = stats.combo
	if gap() > throw_near:
		_combo = [throw_attack]
	elif _slam_next and slam_attack != null:
		_combo = [slam_attack]
	return true


## Çokmar hazırsa uzaktan da saldırır.
func is_in_attack_position(range_ratio: float) -> bool:
	if _can_throw() and gap() > throw_near:
		return can_sense_target(throw_range * range_ratio) and _has_line_of_sight()
	return super(range_ratio)


func gap() -> float:
	return absf(target.global_position.x - global_position.x) if target != null else INF


## Pulların bıraktığı pay: hepsi yerindeyken `armor_ratio`, hiç kalmayınca tam.
func damage_ratio() -> float:
	return lerpf(1.0, armor_ratio, float(plates_left) / float(plates))


func rip_kut(duration: float) -> void:
	if plates_left > 0:
		plates_left -= 1
		AudioManager.play_at(&"ring_glance", global_position)
		GameFeel.puff(get_parent(), global_position + Vector2(0, -56), -facing, 8, 1.0)
		_show_plates()
	super(duration)


## Atış, çokmar elinden çıkınca sayılır; dizginlenen saldırı beklemeyi harcamaz.
func shoot(attack: AttackData) -> void:
	_throw_left = throw_cooldown
	super(attack)


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_throw_left -= delta
	super(delta)
	var windup := hitbox.phase == Hitbox.Phase.WINDUP and hitbox.attack == slam_attack
	if _was_windup and not windup and hitbox.phase == Hitbox.Phase.ACTIVE:
		_scatter_iron()
	_was_windup = windup


func _can_throw() -> bool:
	return throw_attack != null and _throw_left <= 0.0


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
	GameFeel.slam(get_parent(), global_position + Vector2(facing * 48.0, 0.0), 1.2)
	if iron_attack == null or iron_attack.projectile == null:
		return
	for side: int in [-1, 1]:
		var iron: Node2D = iron_attack.projectile.instantiate()
		iron.position = position + Vector2(side * iron_spread, 0.0)
		get_parent().add_child(iron)
		iron.launch(iron_attack, Vector2(side, 0))


## Düşen pulun altından kor görünür.
func _show_plates() -> void:
	if plates_left < plate_frames.size():
		visual.set_frames(plate_frames[plates_left])
		visual.get_node(^"Glow").sprite_frames = plate_glows[plates_left]
