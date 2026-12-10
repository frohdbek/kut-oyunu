class_name Spirit
extends CharacterBody2D
## Alp'in bedeninden ayrılan kutu. Uçar, ruh perdelerinden geçer; duvarlardan geçemez.
## Ne zaman çıkıp döneceğine oyuncunun Spirit durumu karar verir.

const CORD_STEP := 7.0

@export var speed := 165.0
@export var acceleration := 950.0
@export var return_speed := 640.0
@export var tether := 210.0 ## Bedenden en çok bu kadar uzaklaşır, px
@export var reach := 42.0 ## Kut koparma ve mühür çözme mesafesi, px
@export var rip_time := 0.32 ## Koparırken yerinde durma süresi, sn
@export var chest := Vector2(0, -24) ## Bağın bedendeki yeri
@export var cord_color := Color(0.55, 0.85, 1.0, 0.75)
@export var target_color := Color(0.8, 0.96, 1.0, 0.9)

## Şu an koparılabilecek düşman veya çözülebilecek mühür.
var target: Node2D

var _time := 0.0
var _rip_left := 0.0
var _drag := Vector2.ZERO ## Bu karede ruhu çeken kuvvet (Kara Kız)

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var body: Player = owner


func _process(delta: float) -> void:
	_time += delta
	if visible:
		queue_redraw()


func _draw() -> void:
	_draw_cord()
	if is_instance_valid(target):
		var at := to_local(point_of(target))
		var radius := 13.0 + sin(_time * 7.0) * 1.5
		for i in 4:
			var from := _time * 1.6 + i * TAU / 4.0
			draw_arc(at, radius, from, from + 0.9, 5, target_color, 1.0)


func leave(facing: int) -> void:
	global_position = home()
	velocity = Vector2(facing * 60.0, -90.0)
	sprite.flip_h = facing < 0
	_rip_left = 0.0
	target = null
	show()


func vanish() -> void:
	target = null
	hide()


func home() -> Vector2:
	return body.global_position + chest


func fly(delta: float) -> void:
	_rip_left -= delta
	var wish := Vector2.ZERO
	if _rip_left <= 0.0:
		wish = Vector2(body.move_input(), 0.0 if body.input_locked else Input.get_axis(&"move_up", &"move_down"))
		if body.is_held(&"jump"):
			wish.y = -1.0
	wish = wish.limit_length(1.0)
	velocity = velocity.move_toward(wish * speed, acceleration * delta)
	var own := velocity
	velocity += _drag # Sürüklenme ruhun kendi hızına karışmaz, yalnızca bu karede taşır
	_drag = Vector2.ZERO
	_hold_tether()
	move_and_slide()
	velocity = own if not is_on_wall() else velocity
	if not is_zero_approx(wish.x):
		sprite.flip_h = wish.x < 0.0
	if _rip_left <= 0.0:
		sprite.play(&"Fly" if wish.length() > 0.2 else &"Idle")
	target = _find_target()


## Ruhu bir yana sürükler (px/sn); her karede yeniden verilmeli (Kara Kız ipi dolarken).
func pull(force: Vector2) -> void:
	_drag += force


## Bedene doğru uçar; ulaşınca true döner. Duvarlara takılmaz.
func fly_home(delta: float) -> bool:
	target = null
	sprite.play(&"Fly")
	sprite.flip_h = home().x < global_position.x
	global_position = global_position.move_toward(home(), return_speed * delta)
	return global_position.is_equal_approx(home())


## Hedef varsa ona uzanır ve onu döndürür.
func grasp() -> Node2D:
	if not is_instance_valid(target) or _rip_left > 0.0:
		return null
	_rip_left = rip_time
	velocity = Vector2.ZERO
	sprite.flip_h = point_of(target).x < global_position.x
	sprite.play(&"Rip")
	return target


func point_of(node: Node2D) -> Vector2:
	return (node as Enemy).hurtbox.global_position if node is Enemy else node.global_position


# İp gerilince dışarı doğru hız kesilir, yanlara kaymak serbesttir.
func _hold_tether() -> void:
	var away := global_position - home()
	var length := tether_length()
	if away.length() < length:
		return
	var outward := away.normalized()
	velocity -= outward * maxf(velocity.dot(outward), 0.0)
	global_position = home() + outward * length


## İpin boyu: takılar uzatır (Bakır Ayna).
func tether_length() -> float:
	return tether * (1.0 + body.talisman_total(&"tether_bonus"))


func _find_target() -> Node2D:
	var best: Node2D = null
	var nearest := reach
	for node: Node2D in get_tree().get_nodes_in_group(&"enemies") + get_tree().get_nodes_in_group(&"spirit_seals"):
		if not (node.can_be_ripped() if node is Enemy else node.can_be_untied()):
			continue
		var distance := point_of(node).distance_to(global_position)
		if distance <= nearest and _is_clear(point_of(node)):
			nearest = distance
			best = node
	return best


func _is_clear(to: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, to, collision_mask)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _draw_cord() -> void:
	var start := Vector2(0, 4)
	var end := to_local(home())
	var count := maxi(int(end.length() / CORD_STEP), 1)
	var side := end.normalized().orthogonal()
	var last := start
	for i in range(1, count + 1):
		var t := i / float(count)
		var sway := sin(t * 9.0 - _time * 6.0) * 4.0 * sin(t * PI)
		var at := (start.lerp(end, t) + side * sway).round()
		var color := cord_color
		color.a *= 0.55 + 0.45 * sin(t * 14.0 - _time * 10.0)
		draw_line(last, at, color, 1.0)
		last = at
