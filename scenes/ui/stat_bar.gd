class_name StatBar
extends Control
## Can / stamina barı. Azalan miktar kısa süre iz olarak görünür.
## `frame` verilirse çerçeve dokuz dilimli çizim olarak çizilir; dolgu `frame_margins` içinde kalır.

@export var fill_color := Color(0.62, 0.13, 0.15)
@export var trail_color := Color(0.87, 0.72, 0.35)
@export var back_color := Color(0.06, 0.06, 0.1)
@export var border_color := Color(0.55, 0.51, 0.43)
@export var trail_speed := 0.6 ## İzin saniyede kapandığı bar oranı
@export var frame: Texture2D ## Dokuz dilimli çerçeve (assets/ui/frames/)
@export var frame_margins := Vector4i(1, 1, 1, 1) ## Sol, üst, sağ, alt; çizimin kenar payıyla aynı
@export var frame_tint := Color.WHITE

var _ratio := 1.0
var _trail := 1.0
var _style: StyleBoxTexture


func set_value(current: float, maximum: float) -> void:
	_ratio = clampf(current / maximum, 0.0, 1.0) if maximum > 0.0 else 0.0
	_trail = maxf(_trail, _ratio)
	queue_redraw()


func set_tint(color: Color) -> void:
	frame_tint = color
	queue_redraw()


func _process(delta: float) -> void:
	if _trail > _ratio:
		_trail = move_toward(_trail, _ratio, trail_speed * delta)
		queue_redraw()


func _draw() -> void:
	var margins := frame_margins if frame != null else Vector4i.ONE
	var inner := Rect2(Vector2(margins.x, margins.y), size - Vector2(margins.x + margins.z, margins.y + margins.w))
	if frame == null:
		draw_rect(Rect2(Vector2.ZERO, size), border_color)
	draw_rect(inner, back_color)
	draw_rect(Rect2(inner.position, Vector2(roundf(inner.size.x * _trail), inner.size.y)), trail_color)
	draw_rect(Rect2(inner.position, Vector2(roundf(inner.size.x * _ratio), inner.size.y)), fill_color)
	if inner.size.y >= 3.0: # Dolgunun üstünde ince ışık
		draw_rect(Rect2(inner.position, Vector2(roundf(inner.size.x * _ratio), 1)), fill_color.lightened(0.25))
	if frame != null:
		if _style == null or _style.texture != frame:
			_style = StyleBoxTexture.new()
			_style.texture = frame
			for side in 4:
				_style.set_texture_margin(side as Side, [margins.x, margins.y, margins.z, margins.w][side])
		_style.modulate_color = frame_tint
		draw_style_box(_style, Rect2(Vector2.ZERO, size))
