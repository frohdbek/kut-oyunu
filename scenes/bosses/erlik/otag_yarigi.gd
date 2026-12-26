class_name OtagYarigi
extends Node2D
## Erlik'in tahtının ardındaki yarık: han diz çökünce açılır, içinden kökün dibinin soğuk ışığı sızar.
## Zafer ekranı da bunu çizer. `amount` 0 kapalı, 1 bütünüyle açık.

@export var tall := 132.0
@export var wide := 30.0
@export var light := Color(0.36, 0.86, 0.9)
@export var amount := 0.0

var _time := 0.0

@onready var glow: Sprite2D = get_node_or_null(^"Glow")


func _process(delta: float) -> void:
	_time += delta
	visible = amount > 0.0
	if glow != null and not glow is FlickerLight:
		glow.modulate.a = amount * (0.8 + 0.12 * sin(_time * 2.1))
	elif glow != null:
		(glow as FlickerLight).lit = amount
	queue_redraw()


func open(time: float) -> void:
	AudioManager.play_at(&"root_grow", global_position)
	create_tween().tween_property(self, "amount", 1.0, 0.0 if UI.is_calm() else time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	if amount <= 0.0:
		return
	for layer: Array in [[1.0, Color(0.01, 0.02, 0.04)], [0.74, Color(light.darkened(0.55), 1.0)], [0.42, light.darkened(0.15)], [0.14, light.lightened(0.45)]]:
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for i in 13: # Kaya dümdüz yarılmaz: iki kıyı da kırık kırık iner
			var t := i / 12.0
			var y := -tall * (0.5 + (t - 0.5) * minf(amount * 1.3, 1.0))
			var bend := sin(i * 1.1) * 4.0 + sin(i * 2.9) * 1.6
			var half: float = wide * 0.5 * amount * layer[0] * pow(sin(clampf(t * 0.86 + 0.12, 0.0, 1.0) * PI), 0.7) * (0.85 + 0.2 * absf(sin(i * 3.7)))
			left.append(Vector2(bend - half, y).round())
			right.append(Vector2(bend + half, y).round())
		right.reverse()
		left.append_array(right)
		if left.size() > 3 and wide * amount * layer[0] > 2.0:
			draw_colored_polygon(left, layer[1])
	for i in 14: # Aşağıdan yükselen toz
		var life := fposmod(_time * 0.22 + i * 0.137, 1.0)
		var at := Vector2(sin(i * 4.1 + _time) * wide * (0.4 + life * 0.9), -tall * (0.05 + life * 0.95))
		draw_rect(Rect2(at.round(), Vector2.ONE * (2.0 if i % 3 == 0 else 1.0)), Color(light.lightened(0.4), sin(life * PI) * amount))
