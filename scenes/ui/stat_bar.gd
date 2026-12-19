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
@export var tick_every := 0.0 ## Bu kadar puanda bir çentik; 0 ise yok
@export var warn_ratio := 0.0 ## Altına inince dolgu nabız gibi atar
@export var is_flowing := false ## Dolgunun içinden ışık akar (Tin)

var _ratio := 1.0
var _trail := 1.0
var _style: StyleBoxTexture
var _maximum := 0.0
var _time := 0.0


func set_value(current: float, maximum: float) -> void:
	_ratio = clampf(current / maximum, 0.0, 1.0) if maximum > 0.0 else 0.0
	_trail = maxf(_trail, _ratio)
	_maximum = maximum
	queue_redraw()


func set_tint(color: Color) -> void:
	frame_tint = color
	queue_redraw()


func _process(delta: float) -> void:
	if (is_flowing or _ratio < warn_ratio) and not UI.is_calm():
		_time += delta
		queue_redraw()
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
	_draw_fill(inner)
	if frame != null:
		if _style == null or _style.texture != frame:
			_style = StyleBoxTexture.new()
			_style.texture = frame
			for side in 4:
				_style.set_texture_margin(side as Side, [margins.x, margins.y, margins.z, margins.w][side])
		_style.modulate_color = frame_tint
		draw_style_box(_style, Rect2(Vector2.ZERO, size))


## Dolgu: üstte ışık, altta gölge, ucunda parlak çizgi; çentikler ve akan ışık üstüne biner.
func _draw_fill(inner: Rect2) -> void:
	var width := roundf(inner.size.x * _ratio)
	if width <= 0.0:
		return
	var color := fill_color
	if _ratio < warn_ratio:
		color = color.lerp(color.lightened(0.45), 0.5 + 0.5 * sin(_time * 7.0))
	var at := inner.position
	draw_rect(Rect2(at, Vector2(width, inner.size.y)), color)
	if inner.size.y < 3.0:
		return
	var shade := maxf(floorf(inner.size.y / 3.0), 1.0)
	draw_rect(Rect2(at + Vector2(0, inner.size.y - shade), Vector2(width, shade)), color.darkened(0.3))
	draw_rect(Rect2(at, Vector2(width, 1)), color.lightened(0.35))
	if is_flowing and not UI.is_calm():
		var head := fposmod(_time * 34.0, inner.size.x + 40.0) - 20.0
		for i in 5:
			var x := head + i * 2.0
			if x >= 0.0 and x < width - 2.0:
				draw_rect(Rect2(at + Vector2(floorf(x), 1), Vector2(2, inner.size.y - 1)), Color(color.lightened(0.5), 0.5 - absf(i - 2) * 0.16))
	if tick_every > 0.0 and _maximum > 0.0:
		var gap := inner.size.x * tick_every / _maximum
		var x := gap
		while x < inner.size.x - 1.0:
			draw_rect(Rect2(at + Vector2(roundf(x), 0), Vector2(1, inner.size.y)), Color(0.02, 0.02, 0.05, 0.45))
			x += gap
	if _ratio < 1.0:
		draw_rect(Rect2(at + Vector2(width - 1.0, 0), Vector2(1, inner.size.y)), color.lightened(0.6))
