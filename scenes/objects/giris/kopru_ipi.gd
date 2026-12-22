class_name KopruIpi
extends Node2D
## Köprüyü asan ip. Yalnızca ok keser; kalın ipi ancak iyice gerilmiş ok keser.

signal cut

@export var is_thick := false
@export var tie := Vector2(0, -80) ## İpin bağlandığı kaya, düğüme göre, px
@export var hang := Vector2(0, 60) ## İpin öbür ucu (köprü), px
@export var drawn_share := 0.7 ## Kalın ip için yayın şarjının en az bu payı gerekir
@export var bow: WeaponData
@export var rope := Color("5f4c38")
@export var shade := Color("17100f")
@export var flag := Color("a3322c")

var is_cut := false

var _loose := 0.0 ## Kesilen ipin savruluşu, 0–1
var _time := 0.0

@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	hurtbox.handler = _receive_hit


func _process(delta: float) -> void:
	_time += delta
	if is_cut:
		_loose = minf(_loose + delta * 1.4, 1.0)
	queue_redraw()


func _draw() -> void:
	var width := 5.0 if is_thick else 3.0
	if is_cut:
		_line(tie, tie + Vector2(sin(_time * 5.0) * 10.0 * (1.0 - _loose), minf(30.0, -tie.y * 0.5)), width)
		return
	_line(tie, Vector2.ZERO, width)
	_line(Vector2.ZERO, hang, width)
	var size := 6.0 if is_thick else 4.5
	draw_circle(Vector2.ZERO, size + 1.0, shade)
	draw_circle(Vector2.ZERO, size, rope)
	var sway := sin(_time * 2.2) * 2.0
	draw_colored_polygon(PackedVector2Array([Vector2(-3, 3), Vector2(3, 3), Vector2(5 + sway, 17), Vector2(sway, 13), Vector2(-4 + sway, 18)]), flag)


func _line(from: Vector2, to: Vector2, width: float) -> void:
	draw_line(from, to, shade, width + 1.0)
	draw_line(from, to, rope, width - 1.0)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_cut or hit.attack.projectile == null:
		return Hurtbox.Result.IGNORED
	if is_thick:
		var player: Player = get_tree().get_first_node_in_group(&"player")
		var needed := lerpf(1.0, bow.charge_multiplier, drawn_share) * player.hitbox.power
		if hit.damage < hit.attack.damage * needed:
			AudioManager.play_at(&"arrow_stick", global_position)
			return Hurtbox.Result.BLOCKED
	is_cut = true
	hurtbox.set_deferred(&"monitorable", false)
	AudioManager.play_at(&"plank_crack", global_position)
	cut.emit()
	return Hurtbox.Result.HIT
