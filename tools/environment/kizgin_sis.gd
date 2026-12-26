extends "res://tools/environment/prop.gd"
## Tepegöz'ün ocağı üstündeki demir şiş (OT-23). Roast: çatalların üstünde koyun döner. Hot: et dökülmüş, ucu akkor.
## Held: yere bırakılan şiş, ucu sağda. Boyu her yerde aynı: LENGTH (elde `alp_sis.gd`). Dede Korkut: Basat şişi ocakta kızdırıp devin gözüne basar (Ergin s. 108).

const LENGTH := 50.0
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
		for x: float in [-19.0, 15.0]:
			canvas.capsule(Vector2(x, 0), Vector2(x + 2, -24), 2.0, 1.6, METAL)
			canvas.capsule(Vector2(x + 2, -24), Vector2(x - 2, -30), 1.6, 1.0, METAL)
			canvas.capsule(Vector2(x + 2, -24), Vector2(x + 6, -30), 1.6, 1.0, METAL)
	if p.kind == "empty":
		return
	var y := -20.0 if p.kind == "held" else -26.0
	var tail := -LENGTH * 0.5
	canvas.capsule(Vector2(tail + 2, y), Vector2(-tail, y), 1.5, 1.1, METAL)
	# Deri sarılı kabza ve halka
	canvas.capsule(Vector2(tail + 5, y), Vector2(tail + 12, y), 1.7, 1.7, Palette.LEATHER)
	canvas.ellipse(Vector2(tail + 1.5, y), Vector2(2, 2), METAL)
	if p.kind == "roast":
		canvas.merged([[Vector2(-10, y + 1), Vector2(8, y + 1), 7.5, 6.0], [Vector2(-9, y + 4), Vector2(-13, y + 11), 2.6, 1.3],
				[Vector2(7, y + 4), Vector2(11, y + 10), 2.6, 1.3]], MEAT, MEAT[0])
		canvas.ellipse(Vector2(13, y - 1.5), Vector2(3.8, 3.4), MEAT)
		for i in 6:
			canvas.line(Vector2(-9 + i * 3.4, y - 4), Vector2(-8 + i * 3.4, y + 4), MEAT[0 if i % 2 else 3], true)
		return
	# Akkor uç: kabzaya doğru soğur
	for i in 26:
		var t := i / 25.0
		var heat: float = t * 1.25 * p.lit
		var tone := EMBER[0] if heat < 0.35 else EMBER[1] if heat < 0.6 else EMBER[2] if heat < 0.82 else EMBER[3] if heat < 1.02 else WHITE_HOT
		canvas.line(Vector2(-1 + i, y - 1), Vector2(-1 + i, y + (0 if t < 0.9 else -1)), tone)


func draw_light(canvas: Canvas, p: Dictionary) -> void:
	if p.kind != "hot" and p.kind != "held":
		return
	var y := -20.0 if p.kind == "held" else -26.0
	for i in 5:
		var rise := fposmod(p.wave + i * 0.23, 1.0)
		canvas.dot(Vector2(2 + i * 5 + sin(rise * 9.0 + i) * 2.0, y - 4 - rise * 18.0), EMBER[3 if rise < 0.4 else 2 if rise < 0.7 else 1])
