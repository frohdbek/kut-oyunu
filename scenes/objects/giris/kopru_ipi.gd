class_name KopruIpi
extends Node2D
## Köprüyü asan ip. Yalnızca ok keser; kalın ipi ancak iyice gerilmiş ok keser.

signal cut

@export var is_thick := false
@export var tie := Vector2(0, -80) ## İpin bağlandığı kaya, düğüme göre, px
@export var hang := Vector2(0, 60) ## İpin öbür ucu (köprü), px
@export var drawn_share := 0.7 ## Kalın ip için yayın şarjının en az bu payı gerekir
@export var bow: WeaponData
@export_group("Çizim") ## tools/environment/kopru_props.gd
@export var strand: Texture2D
@export var thick_strand: Texture2D
@export var knot: SpriteFrames
@export var thick_knot: SpriteFrames
@export var frayed: Texture2D
@export var peg: Texture2D

var is_cut := false

var _loose := 0.0 ## Kesilen ipin savruluşu, 0–1
var _time := 0.0

const PIECE := 24.0 ## Bir ip parçasının boyu, px

@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	hurtbox.handler = _receive_hit


func _process(delta: float) -> void:
	_time += delta
	if is_cut:
		_loose = minf(_loose + delta * 1.4, 1.0)
	queue_redraw()


func _draw() -> void:
	var knot_frames := thick_knot if is_thick else knot
	if is_cut:
		_draw_cut()
	else:
		_line(tie, Vector2.ZERO)
		_line(Vector2.ZERO, hang)
		var frame := int(_time * knot_frames.get_animation_speed(&"Idle")) % knot_frames.get_frame_count(&"Idle")
		_stamp(knot_frames.get_frame_texture(&"Idle", frame), Vector2.ZERO, Vector2(16, 12))
	_stamp(peg, tie, Vector2(10, 10))


## Üst parça kayadan sarkıp salınır, ucu saçaklıdır; alt parça köprüye düşer.
func _draw_cut() -> void:
	var length := minf(36.0, tie.length() * 0.6)
	var angle := sin(_time * 5.0) * 0.5 * (1.0 - _loose) + (tie.angle_to_point(Vector2.ZERO) - PI * 0.5) * (1.0 - smoothstep(0.0, 0.35, _loose))
	var end := tie + Vector2(0, length).rotated(angle)
	_line(tie, end)
	_stamp(frayed, end, Vector2(8, 2), angle)
	if _loose < 0.6:
		var fall := Vector2(0, 260.0 * _loose * _loose)
		draw_set_transform(Vector2.ZERO)
		_line(Vector2.ZERO.lerp(hang, _loose) + fall, hang + fall * 0.4, 1.0 - _loose / 0.6)


## Bükülü ip parçalarını uç uca dizer.
func _line(from: Vector2, to: Vector2, alpha := 1.0) -> void:
	var texture := thick_strand if is_thick else strand
	var length := from.distance_to(to)
	draw_set_transform(from, from.angle_to_point(to))
	var done := 0.0
	while done < length:
		var part := minf(PIECE, length - done)
		draw_texture_rect_region(texture, Rect2(done, -4, part, 8), Rect2(0, 0, part, 8), Color(1, 1, 1, alpha))
		done += PIECE
	draw_set_transform(Vector2.ZERO)


func _stamp(texture: Texture2D, at: Vector2, foot: Vector2, angle := 0.0) -> void:
	draw_set_transform(at, angle)
	draw_texture(texture, -foot)
	draw_set_transform(Vector2.ZERO)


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
