class_name Yek
extends Enemy
## Yek (kara neme): Erlik'e bağlı kötü ruh (İnan s. 41). Üstü kapalı yerde tavanda bekler; alp altına gelince toz döküp
## düşer (parry edilmez). Yerde alçaktan koşar, kollarını açıp boylu boyunca sıçrar (parry edilir); duvara varırsa
## oraya tutunup geri atılır. Sürüsü sırayla saldırır: biri sıçrarken öteki hazırlanmaz.
## Kutu koparılınca nerede olursa olsun düşer.

@export var drop_attack: AttackData ## Tavandan düşüş
@export var body_height := 18.0 ## Tavana tutunduğunda ayağının tavandan uzaklığı
@export var ceiling_reach := 215.0 ## Bundan yüksek tavana çıkmaz
@export var crawl_speed := 74.0 ## Tavandaki hızı
@export var climb_cooldown := 6.0 ## İki tırmanış arası en az, sn
@export var pack_gap := 0.35 ## Sürüden biri hazırlanırken ya da yeni atılmışken ötekiler bekler, sn
@export var pack_reach := 260.0

var on_ceiling := false
var climb_left := 0.0
var pounced_ago := 9.0


func _ready() -> void:
	super()
	state_machine.state_changed.connect(_on_state_changed)
	_on_state_changed(state_machine.current.name)


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		climb_left -= delta
		pounced_ago += delta
	visual.is_alert = on_ceiling # Tepede bekleyen de kızıl karanlıkta seçilsin
	super(delta)


func reset() -> void:
	on_ceiling = false
	climb_left = 0.0
	super()
	if is_in_group(&"enemies"):
		perch.call_deferred()


## Doğduğu yerin tavanına yerleşir; tavan yoksa ya da çok yüksekse yerde çömelir.
func perch() -> void:
	if not is_inside_tree() or state_machine.current.name != &"Idle":
		return
	var above := ceiling_above()
	if not is_nan(above):
		_cling_to(above)
		_on_state_changed(&"Idle")


## Tepedeki tavanın y'si; erişilmezse NAN.
func ceiling_above(ahead := 0.0) -> float:
	var from := global_position + Vector2(ahead, -10.0)
	var hit := get_world_2d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters2D.create(from, from + Vector2(0, -ceiling_reach), 1))
	if hit.is_empty() or hit.normal.y < 0.5 or global_position.y - hit.position.y < 60.0 and not on_ceiling:
		return NAN
	return hit.position.y


func _cling_to(ceiling: float) -> void:
	on_ceiling = true
	velocity = Vector2.ZERO
	global_position.y = ceiling + body_height


## Tavan boyunca ilerler. Tavan bitiyor ya da basamak yapıyorsa durur ve false döner.
func crawl(direction: int, delta: float) -> bool:
	velocity.y = 0.0
	var here := global_position.y - body_height
	var ahead := ceiling_above(direction * 14.0)
	if is_nan(ahead) or absf(ahead - here) > 2.0:
		velocity.x = move_toward(velocity.x, 0.0, stats.friction * delta)
		return false
	velocity.x = direction * crawl_speed
	return true


func let_go() -> void:
	on_ceiling = false


func current_combo() -> Array[AttackData]:
	return [drop_attack] if on_ceiling else stats.combo


## Tavandan aşağıyı görür; yerdeyken ötekiler gibi yalnızca kendi hizasını.
func can_sense_target(distance: float) -> bool:
	if not on_ceiling:
		return super(distance)
	if target == null or target.is_dead():
		return false
	var offset := target.global_position - global_position
	return absf(offset.x) <= distance and offset.y > 0.0 and offset.y <= ceiling_reach + 20.0 and _has_line_of_sight()


## Tavandan düşmeye hazır mı? Bekleme burada kısadır: asıl uyarı dökülen tozdur.
func can_drop() -> bool:
	return not is_pack_busy() and can_sense_target(stats.attack_range)


func can_attack() -> bool:
	return super() and not is_pack_busy()


## Sürüden biri hazırlanıyor ya da yeni atıldı mı?
func is_pack_busy() -> bool:
	for other in get_tree().get_nodes_in_group(&"enemies"):
		var yek := other as Yek
		if yek != null and yek != self and yek.global_position.distance_to(global_position) < pack_reach \
				and (yek.hitbox.phase == Hitbox.Phase.WINDUP or yek.pounced_ago < pack_gap):
			return true
	return false


func wants_to_climb() -> bool:
	return climb_left <= 0.0 and is_on_floor() and not is_nan(ceiling_above())


func rip_kut(duration: float) -> void:
	let_go()
	super(duration)


func die() -> void:
	let_go()
	super()


func _react(hit: HitInfo) -> void:
	let_go()
	super(hit)


func _on_state_changed(state_name: StringName) -> void:
	if on_ceiling and state_name in [&"Idle", &"Chase"]:
		visual.play(&"Cling")
