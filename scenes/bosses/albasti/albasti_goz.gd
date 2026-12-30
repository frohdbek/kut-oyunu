extends AnimatedSprite2D
## Karanlıkta parlayan gözler ve ağız: gövdeyle aynı kareyi gösterir (Albasti), çevresindeki haleyi burada çizer.

var _halo := Halo.new()


func _ready() -> void:
	add_child(_halo)


func _process(_delta: float) -> void:
	if visible:
		var boss := owner as Albasti
		_halo.position = boss.points().face(animation, frame)
		_halo.color = boss._look.shine[0]
		# Gövde görünürken hale yüzünü örtmesin; karanlıkta büyür
		_halo.power = clampf(1.0 - boss.visual.visibility, 0.0, 1.0)
		(material as ShaderMaterial).set_shader_parameter(&"dark", _halo.power)


class Halo extends Node2D:
	var color := Color.RED
	var power := 0.0

	func _init() -> void:
		show_behind_parent = true
		light_mask = 0
		var unlit := CanvasItemMaterial.new()
		unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		material = unlit

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		if power < 0.02:
			return
		for step in 4:
			draw_circle(Vector2(1, 1), 22.0 - step * 5.0, Color(color, (0.035 + step * 0.012) * power))
