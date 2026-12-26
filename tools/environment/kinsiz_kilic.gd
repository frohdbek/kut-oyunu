extends "res://tools/environment/prop.gd"
## Ruhun elindeki kılıç (OT-144): duvardaki kılıcın kuta geçmiş hâli. Demiri yoktur: ruhla aynı gök renginden örülür,
## ağzı ak yanar, namlunun ardından kut tütüp dağılır. Kabza yukarıda, uç aşağıda; ölçüsü ruha göredir (1:1 piksel).

const KUT: Array[Color] = [Color("13233f"), Color("2f5482"), Color("6296c2"), Color("c4e6f5")]
const EDGE := Color("f4fdff")
const GRIP := Vector2(0, -66) ## Kabzanın kare içindeki yeri, ayağa göre


func _init() -> void:
	super()
	frame_size = Vector2i(40, 80)
	foot = Vector2(20, 76)
	rest = {wave = 0.0}
	glow_colors = [KUT[3], EDGE]


func animations() -> Dictionary:
	return {Ready = waves(8, 10.0).Idle}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var at := func(x: float, y: float) -> Vector2: return GRIP + Vector2(x, y)
	# Namlu dalgalanan bir alev gibi incelir
	for i in 35:
		var t := i / 34.0
		var y := 9.0 + i
		var drift := sin((p.wave - t * 1.3) * TAU) * t * 0.6
		var half := lerpf(1.9, 1.3, t) if t < 0.8 else lerpf(1.3, 0.1, (t - 0.8) / 0.2)
		for x in range(-3, 4):
			if absf(x) <= half + 0.4:
				canvas.dot(at.call(x + drift, y), KUT[2] if x > 0 else KUT[3] if x == 0 else EDGE)
	# Koçboynuzu balçak ve kabza
	canvas.capsule(at.call(-5, 7), at.call(5, 7), 1.4, 1.4, KUT)
	for side: float in [-1.0, 1.0]:
		canvas.line(at.call(side * 6, 8), at.call(side * 6.5, 10), KUT[2])
	canvas.dot(at.call(0, 7), EDGE)
	canvas.capsule(at.call(0, 0), at.call(0, 5), 1.2, 1.2, KUT)
	canvas.dot(at.call(0, -2), KUT[3])


func draw_light(canvas: Canvas, p: Dictionary) -> void:
	for i in 9: # Sırtından kopan kut
		var rise := fposmod(p.wave + noise(i, 5.0), 1.0)
		var y := 12.0 + noise(i, 6.0) * 30.0
		canvas.dot(GRIP + Vector2(3.0 + rise * 5.0, y - rise * 4.0), KUT[3] if rise < 0.35 else KUT[2] if rise < 0.7 else KUT[1])
