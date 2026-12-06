class_name CharacterVisual
extends Node2D
## Geçici dikdörtgen görsellerin ortak tabanı. Gerçek sprite gelince bu arayüz
## (play / set_facing / show_attack / flash) aynı kalır, içi AnimatedSprite2D'ye yönlendirilir.

const SLASH_STEPS := 8

@export var slash_color := Color(0.87, 0.83, 0.73, 0.75)
@export var telegraph_tint := Color.WHITE ## Saldırı hazırlığında karaktere binen renk
@export var stunned_tint := Color(1.9, 1.6, 0.8)
@export var flash_time := 0.1
@export_range(-180, 180, 1, "radians_as_degrees") var rest_angle := deg_to_rad(125)
@export_range(-180, 180, 1, "radians_as_degrees") var windup_angle := deg_to_rad(-60)
@export_range(-180, 180, 1, "radians_as_degrees") var swing_angle := deg_to_rad(110)

var tint := Color.WHITE
var visibility := 1.0 ## Karanlık arenada ışık dışında kalan karakter görünmez olur

var _facing := 1
var _width := 1.0
var _flash_left := 0.0
var _telegraph := 0.0
var _slash: AttackData

@onready var weapon: Node2D = $Weapon
@onready var shield: CanvasItem = get_node_or_null(^"Shield")


func _process(delta: float) -> void:
	_flash_left -= delta
	if _flash_left > 0.0:
		# Vurulan düşman karanlıkta bile bir an belirir.
		modulate = Color(4, 4, 4, tint.a * maxf(visibility, 0.6))
	else:
		modulate = tint * Color.WHITE.lerp(telegraph_tint, _telegraph)
		modulate.a *= visibility


func play(animation: StringName) -> void:
	tint = stunned_tint if animation == &"Stunned" else Color.WHITE
	if shield != null:
		shield.visible = animation not in [&"Hurt", &"Stunned", &"Dead"]


func set_facing(direction: int) -> void:
	_facing = direction
	scale.x = _width * _facing


func flash() -> void:
	_flash_left = flash_time


func show_attack(hitbox: Hitbox) -> void:
	var progress := hitbox.progress()
	var slash: AttackData = null
	_telegraph = 0.0
	match hitbox.phase:
		Hitbox.Phase.WINDUP:
			weapon.rotation = lerpf(rest_angle, windup_angle, ease(progress, 0.4))
			_telegraph = progress
		Hitbox.Phase.ACTIVE:
			weapon.rotation = lerpf(windup_angle, swing_angle, progress)
			if hitbox.attack.projectile == null:
				slash = hitbox.attack
		Hitbox.Phase.RECOVERY:
			weapon.rotation = lerpf(swing_angle, rest_angle, progress)
		_:
			weapon.rotation = rest_angle
	if slash != _slash:
		_slash = slash
		queue_redraw()


func _draw() -> void:
	if _slash == null:
		return
	# Vuruş alanını kaplayan hilal.
	var outer := Vector2(_slash.offset.x + _slash.size.x * 0.5, _slash.size.y * 0.5)
	var center := Vector2(0, _slash.offset.y)
	var points := PackedVector2Array()
	for i in SLASH_STEPS + 1:
		points.append(center + _slash_direction(i) * outer)
	for i in range(SLASH_STEPS - 1, 0, -1):
		points.append(center + _slash_direction(i) * outer * Vector2(0.65, 0.9))
	draw_colored_polygon(points, slash_color)


func _slash_direction(step: int) -> Vector2:
	return Vector2.from_angle(lerpf(-1.4, 1.4, float(step) / SLASH_STEPS))
