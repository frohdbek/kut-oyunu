class_name DrumWave
extends SpellEffect
## Davulun tek vuruşu: alp'in iki yanına yürüyen toz sırtı ve üstünde çakan altın tamga. Yalnızca görüntü;
## vuruşu SpellData yapar. Her vuruşta (`beat`) dalga yükselir ve kızıllaşır.

const TIME := 0.42
const DUST := Color(0.62, 0.54, 0.46)
const TAMGA: Array[Vector2] = [Vector2(-5, 5), Vector2(-5, -5), Vector2(0, 0), Vector2(5, -5), Vector2(5, 5)]

var beat := 0

var _puffed := 0


func _ready() -> void:
	z_index = 3
	add_glow(Color(1.0, 0.68, 0.28, 0.14 + beat * 0.07), 1.0 + beat * 0.3, Vector2(player.facing * 14, -28), 0.3)


func tick(_delta: float) -> void:
	var t := age / TIME
	if t >= 1.0:
		fade(0.1)
		return
	var step := int(t * 5.0)
	if step > _puffed and not is_calm():
		_puffed = step
		for side: int in [-1, 1]:
			var at := global_position + Vector2(side * _front(t), 0)
			var ground := ground_below(at + Vector2(0, -24), 48.0)
			if not is_nan(ground):
				GameFeel.puff(get_parent(), Vector2(at.x, ground), side, 4 + beat * 2, 0.8 + beat * 0.4)
	queue_redraw()


func _front(t: float) -> float:
	return spell.radius * ease(t, 0.45)


func _draw() -> void:
	var t := clampf(age / TIME, 0.0, 1.0)
	var alpha := (1.0 - t) * 0.85
	var front := _front(t)
	var height := (12.0 + beat * 8.0) * (1.0 - t * 0.6)
	for side: int in [-1, 1]:
		for i in 9: # Kalkan toprağın basamaklı sırtı
			var back := i * (3.0 + beat)
			if back > front:
				break
			var tall := height * pow(1.0 - i / 9.0, 1.4) * (0.75 + 0.25 * sin(i * 2.4 + beat))
			var x := side * (front - back)
			var tone := shine(Color(DUST.darkened(0.12 * (i % 3)), alpha * (0.62 - i * 0.05)), 0.2)
			for puff in 3: # Üst üste binen toz yumakları, yukarı doğru küçülür
				var size := (4.5 + beat - puff * 1.1) * (1.0 - i * 0.06)
				draw_circle(Vector2(x + sin(i * 3.1 + puff * 2.0) * 2.0, -tall * puff * 0.4 - 1.5), maxf(size, 1.0), tone)
	if t < 0.75: # Davulun derisinde çakan tamga
		var at := Vector2(player.facing * 12, -32)
		var size := 1.0 + t * (0.6 + beat * 0.3)
		var points := PackedVector2Array(TAMGA.map(func(p: Vector2) -> Vector2: return at + p * size))
		draw_polyline(points, shine(Color(1.0, 0.8, 0.36, 1.0 - t / 0.75)), 1.5 + beat * 0.5)
