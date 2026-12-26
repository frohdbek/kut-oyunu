class_name KutGocu
extends Node2D
## Obadan göğe çekilen kutlar: her biri bir ocağın üstünden kopar, önce asılı kalır, sonra hızlanarak yükselir.

const LIGHT := preload("res://assets/sprites/light.png")

@export var count := 64
@export var spread := Vector2(-58, 62) ## Obanın eni, px
@export var gather := 7.0 ## İlk kopuştan sonuncuya, sn
@export var climb := 4.2 ## Bir kutun ekrandan çıkışı, sn
@export var height := 190.0
@export var tint := Color(0.56, 0.86, 1.0)

var _time := -1.0
var _souls: Array[Vector3] = [] ## Yeri, kalkışı, salınımı


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	material = CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	set_process(false)


func rise() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 78
	for i in count:
		var start := pow(i / float(count - 1), 0.62) * gather # Önce tek tek, sonra bölük bölük
		_souls.append(Vector3(rng.randf_range(spread.x, spread.y), start, rng.randf() * TAU))
	_time = 0.0
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	if _time > gather + climb + 1.0:
		set_process(false)
	queue_redraw()


func _at(soul: Vector3, age: float) -> Vector2:
	var t := clampf(age / climb, 0.0, 1.0)
	return Vector2(soul.x * (1.0 - t * 0.35) + sin(age * 2.2 + soul.z) * 3.0, -2.0 - height * pow(t, 2.1))


func _draw() -> void:
	for soul in _souls:
		var age := _time - soul.y
		if age <= 0.0 or age > climb:
			continue
		var bright := smoothstep(0.0, 0.5, age)
		var at := _at(soul, age)
		draw_texture_rect(LIGHT, Rect2(at - Vector2(12, 12), Vector2(24, 24)), false, Color(tint, 0.75 * bright))
		for i in 14:
			var tail := _at(soul, maxf(age - i * 0.035, 0.0))
			draw_rect(Rect2(tail.round() - Vector2(0.5, 1), Vector2(1, 2)), Color(tint, bright * (1.0 - i / 14.0) * 0.8))
		draw_rect(Rect2(at.round() - Vector2(1, 1.5), Vector2(2, 3)), Color(0.92, 0.98, 1.0, bright))
