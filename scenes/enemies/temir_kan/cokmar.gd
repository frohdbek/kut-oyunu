class_name Cokmar
extends Projectile
## Temir Kan'ın zincirli çokmarı: yere yakın gider, zinciri bitince geri çekilir. Hem giderken hem dönerken vurur.
## Kalkan tutar, takla içinden geçer, üstünden zıplanır. Sahibi sarsılırsa düşer.

@export var reach := 172.0
@export var return_speed := 215.0
@export var hang := 0.14 ## En uzakta asılı kaldığı süre, sn

var keeper: TemirKan
var _side := 1
var _out := true
var _hang_left := 0.0
var _struck := {}


func _ready() -> void:
	super()
	add_to_group(&"cokmar")
	for enemy in get_tree().get_nodes_in_group(&"enemies"):
		if enemy is TemirKan and (keeper == null or enemy.global_position.distance_to(global_position) < keeper.global_position.distance_to(global_position)):
			keeper = enemy


func launch(new_attack: AttackData, direction: Vector2) -> void:
	attack = new_attack
	_side = 1 if direction.x > 0.0 else -1
	_hang_left = hang


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if keeper == null or not is_instance_valid(keeper) or keeper.is_dead() or keeper.hitbox.attack != attack or keeper.hitbox.phase != Hitbox.Phase.ACTIVE:
		_drop()
		return
	var hand := _hand()
	if _out:
		position.x += _side * speed * delta
		_flown += speed * delta
		if _flown >= reach or has_overlapping_bodies():
			_out = false
			_struck.clear()
	elif _hang_left > 0.0:
		_hang_left -= delta
	else:
		position = position.move_toward(get_parent().to_local(hand), return_speed * delta)
		if global_position.distance_to(hand) < 6.0:
			queue_free()
			return
	for area in get_overlapping_areas():
		if area is Hurtbox and not _struck.has(area) and _try_hit(area):
			_struck[area] = true
	queue_redraw()


## Zinciri kolundadır: yel onu geri çevirmez, yalnızca döndürür.
func turn_back(_new_side: int) -> void:
	_out = false
	_hang_left = 0.0


func _hit_direction(_hurtbox: Hurtbox) -> int:
	return _side if _out else -_side


func _hand() -> Vector2:
	return keeper.global_position + Vector2(keeper.facing * 38.0, -38.0)


func _drop() -> void:
	GameFeel.puff(get_parent(), global_position, _side, 5, 0.8)
	queue_free()


## Zincir: eldeki uçtan başa sarkan halkalar.
func _draw() -> void:
	if keeper == null or not is_instance_valid(keeper):
		return
	var hand := to_local(_hand())
	var count := maxi(roundi(hand.length() / 5.0), 2)
	var slack := 5.0 if _out else 9.0
	for i in count:
		var t := i / float(count)
		var at := hand.lerp(Vector2.ZERO, t) + Vector2(0, sin(t * PI) * slack)
		var link := Rect2(at - Vector2(2, 1), Vector2(4, 2)) if i % 2 == 0 else Rect2(at - Vector2(1, 1.5), Vector2(2, 3))
		draw_rect(link.grow(1.0), Color("0a0912"))
		draw_rect(link, Color("5d6072") if i % 2 == 0 else Color("33353f"))
