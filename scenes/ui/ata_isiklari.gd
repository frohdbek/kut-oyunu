class_name AtaIsiklari
extends Control
## Ölüm ekranında alp'i tutan ataların ışıkları (OT-185): her on ölümde biri söner, son beşte sonuncusu titrer.

const LIGHT := preload("res://assets/sprites/light.png")

@export var gap := 30.0
@export var arc := 9.0 ## Ortadakilerin yukarı kalkışı, px
@export var tint := Color(0.5, 0.82, 1.0)

var total := 0
var holding := 0
var dying := 0.0 ## Sönmekte olanın kalan ışığı
var weakness := 0.0 ## Son ışığın titreyişi, 0–1
var _time := 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func _process(delta: float) -> void:
	_time += delta
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	for i in total:
		var side := i - (total - 1) * 0.5
		var at := size * 0.5 + Vector2(side * gap, absf(side) * arc * 0.5)
		var power := 1.0 if i < holding else dying if i == holding else 0.0
		if i == holding - 1 and weakness > 0.0:
			power *= 1.0 - weakness * (0.45 + 0.35 * sin(_time * 9.0) * sin(_time * 5.3))
		if i == holding and dying > 0.0 and dying < 1.0: # Sönen ışık dağılıp yükselir
			at.y -= (1.0 - dying) * 14.0
		draw_rect(Rect2(at.round() - Vector2(1, 1), Vector2(2, 2)), Color(0.36, 0.4, 0.5, 0.55)) # Yeri durur
		if power <= 0.0:
			continue
		var flame := 1.0 if UI.is_calm() else 0.92 + 0.08 * sin(_time * 4.0 + i * 1.7)
		var reach := 13.0 * lerpf(0.6, 1.0, power) * flame
		draw_texture_rect(LIGHT, Rect2(at - Vector2(reach, reach * 1.25), Vector2(reach * 2.0, reach * 2.5)), false, Color(tint, 0.75 * power))
		draw_colored_polygon(PackedVector2Array([at + Vector2(-2.2, 1), at + Vector2(0, -6.0 * flame), at + Vector2(2.2, 1), at + Vector2(0, 3)]), Color(0.9, 0.97, 1.0, power))
