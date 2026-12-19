extends "res://tools/environment/prop.gd"
## Tepegöz'ün ocağı üstündeki demir şiş (OT-23). Roast: çatalların üstünde koyun döner. Hot: et dökülmüş, ucu akkor.
## Held: alp'in elindeki şiş, ucu sağda. Dede Korkut: Basat şişi ocakta kızdırıp devin gözüne basar (Ergin s. 108).

const MEAT: Array[Color] = [Color("2a1210"), Color("5a2a1c"), Color("8e4a2a"), Color("c27b41")]


func _init() -> void:
	super()
	frame_size = Vector2i(112, 64)
	foot = Vector2(56, 60)
	rest = {wave = 0.0, kind = "roast", lit = 1.0}
	glow_colors = [EMBER[2], EMBER[3], WHITE_HOT]


func animations() -> Dictionary:
	var result := {}
	for kind: Array in [["Roast", "roast"], ["Hot", "hot"], ["Held", "held"], ["Empty", "empty"]]:
		var frames := []
		for i in 6:
			frames.append(pose({kind = kind[1], wave = i / 6.0, lit = 0.75 + 0.25 * sin(i / 6.0 * TAU)}))
		result[kind[0]] = {fps = 6.0, loop = true, frames = frames}
	return result


func draw(canvas: Canvas, p: Dictionary) -> void:
	if p.kind != "held":
		# Çatallı iki demir ayak
		for x: float in [-36.0, 30.0]:
			canvas.capsule(Vector2(x, 0), Vector2(x + 2, -28), 2.0, 1.6, METAL)
			canvas.capsule(Vector2(x + 2, -28), Vector2(x - 3, -35), 1.6, 1.0, METAL)
			canvas.capsule(Vector2(x + 2, -28), Vector2(x + 7, -35), 1.6, 1.0, METAL)
	if p.kind == "empty":
		return
	var y := -20.0 if p.kind == "held" else -31.0
	canvas.capsule(Vector2(-50, y), Vector2(48, y), 2.4, 1.8, METAL)
	# Deri sarılı kabza ve halka
	canvas.capsule(Vector2(-50, y), Vector2(-36, y), 3.0, 3.0, Palette.LEATHER)
	for i in 4:
		canvas.line(Vector2(-48 + i * 4, y - 3), Vector2(-46 + i * 4, y + 3), ROPE[2], true)
	canvas.ellipse(Vector2(-53, y), Vector2(3, 3), METAL)
	if p.kind == "roast":
		canvas.merged([[Vector2(-16, y + 1), Vector2(14, y + 1), 10.0, 8.0], [Vector2(-14, y + 6), Vector2(-20, y + 15), 3.4, 1.6],
				[Vector2(12, y + 6), Vector2(18, y + 14), 3.4, 1.6]], MEAT, MEAT[0])
		canvas.ellipse(Vector2(20, y - 2), Vector2(5, 4.5), MEAT)
		for i in 6:
			canvas.line(Vector2(-14 + i * 5, y - 6), Vector2(-13 + i * 5, y + 5), MEAT[0 if i % 2 else 3], true)
		return
	# Akkor uç: kabzaya doğru soğur
	for i in 60:
		var t := i / 59.0
		var heat: float = t * 1.25 * p.lit
		var tone := EMBER[0] if heat < 0.35 else EMBER[1] if heat < 0.6 else EMBER[2] if heat < 0.82 else EMBER[3] if heat < 1.02 else WHITE_HOT
		canvas.line(Vector2(-12 + i, y - 1), Vector2(-12 + i, y + (1 if t < 0.9 else 0)), tone)


func draw_light(canvas: Canvas, p: Dictionary) -> void:
	if p.kind != "hot" and p.kind != "held":
		return
	var y := -20.0 if p.kind == "held" else -31.0
	for i in 5:
		var rise := fposmod(p.wave + i * 0.23, 1.0)
		canvas.dot(Vector2(8 + i * 9 + sin(rise * 9.0 + i) * 2.0, y - 4 - rise * 18.0), EMBER[3 if rise < 0.4 else 2 if rise < 0.7 else 1])
