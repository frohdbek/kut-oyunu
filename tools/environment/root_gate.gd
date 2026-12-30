extends "res://tools/environment/prop.gd"
## Kök kapısı: Bayterek'in dibinde, kökler arasındaki taş eşik. Kökler kapıyı sarmış; ardı Dallar'a çıkar.

const BIRCH: Array[Color] = [Color("3a3238"), Color("77706f"), Color("b3aca4"), Color("e6e0d2")]
const LEAF: Array[Color] = [Color("17506e"), Color("2b8db0"), Color("63cfe4"), Color("d2f8ff")]
const ROOT: Array[Color] = [Color("120d10"), Color("2c2221"), Color("4d3c33"), Color("75604c")]


var kind := "kapi": ## "kemer": Bayterek'in gövdesine girilen açık kök kemeri
	set(value):
		kind = value
		frame_size = Vector2i(184, 128) if value == "kemer" else Vector2i(128, 112)
		foot = Vector2(92, 125) if value == "kemer" else Vector2(64, 109)


func _init() -> void:
	super()
	kind = "kapi"


func draw(canvas: Canvas, _p: Dictionary) -> void:
	if kind == "kemer":
		_arch(canvas)
		return
	# Taş eşik ve kapı boşluğu
	canvas.cloth(PackedVector2Array([Vector2(-24, 0), Vector2(24, 0), Vector2(22, -60), Vector2(0, -74), Vector2(-22, -60)]), STONE)
	canvas.cloth(PackedVector2Array([Vector2(-15, 0), Vector2(15, 0), Vector2(14, -52), Vector2(0, -62), Vector2(-14, -52)]), CHAR)
	# Kapıyı saran kökler
	# Kapının iki yanından çıkıp kemerin üstünde birleşen kökler
	for side: float in [-1.0, 1.0]:
		for strand in 3:
			var spread := 1.0 + strand * 0.35
			var points: Array[Vector2] = []
			for i in 9:
				var t := i / 8.0
				var angle := lerpf(PI * 0.98, PI * 0.5, t)
				points.append(Vector2(side * (cos(angle) * -1.0) * 30.0 * spread * (1.0 - t * 0.5), -sin(angle) * (64.0 + strand * 9.0) * t - (1.0 - t) * 2.0) + Vector2(side * (sin(t * 9.0 + strand) * 1.5), 0))
			var parts := []
			for i in points.size() - 1:
				var width := lerpf(4.2 - strand, 1.2, i / 8.0)
				parts.append([points[i], points[i + 1], width, width * 0.85])
			canvas.merged(parts, ROOT, ROOT[0])
	# Köklere bağlı bezler
	for knot: Array in [[Vector2(-17, -44), 0], [Vector2(18, -38), 1], [Vector2(3, -70), 0]]:
		var at: Vector2 = knot[0]
		canvas.cloth(PackedVector2Array([at, at + Vector2(3, 0), at + Vector2(4, 8), at + Vector2(1, 7)]), RED if knot[1] == 0 else FELT)


## Gövdenin dibinden çıkıp ağzın üstünde kavuşan ak kökler; aralarında gök yapraklar ve adak bezleri.
func _arch(canvas: Canvas) -> void:
	for strand in 4:
		for side: float in [-1.0, 1.0]:
			var wide := 36.0 + strand * 11.0
			var tall := 82.0 + strand * 9.0
			var parts := []
			var from := Vector2(side * (wide + 6.0), 0)
			for i in range(1, 15):
				var t := i / 14.0
				var angle := t * PI * 0.54
				var to := Vector2(side * (wide * cos(angle) + sin(t * 11.0 + strand * 2.0) * 2.2), -tall * sin(angle) + sin(t * 8.0 + strand) * 1.6)
				var width := lerpf(6.6 - strand * 0.9, 1.7, t)
				parts.append([from, to, width, width * 0.92])
				from = to
			canvas.merged(parts, ROOT if strand % 2 == 1 else BIRCH, ROOT[0])
			# Toprağa yayılan ayak
			canvas.merged([[Vector2(side * wide, -3), Vector2(side * (wide + 13.0), 0), 4.0 - strand * 0.6, 1.4]], ROOT if strand % 2 == 1 else BIRCH, ROOT[0])
	for i in 13: # Yapraklar kemerin sırtında
		var angle := lerpf(0.16, 0.84, i / 12.0) * PI
		var at := Vector2(cos(angle) * (58.0 + noise(i, 1.0) * 10.0), -sin(angle) * (96.0 + noise(i, 2.0) * 9.0))
		canvas.ellipse(at, Vector2(4.4, 2.6), LEAF)
		canvas.ellipse(at + Vector2(4, 3), Vector2(2.6, 1.8), LEAF)
	for knot: Array in [[-0.34, 0], [-0.18, 1], [0.05, 0], [0.24, 1], [0.38, 0]]:
		var at := Vector2(sin(knot[0] * PI) * 40.0, -cos(knot[0] * PI) * 80.0)
		canvas.cloth(PackedVector2Array([at, at + Vector2(3, 0), at + Vector2(5, 11), at + Vector2(1, 9)]), RED if knot[1] == 0 else FELT)
