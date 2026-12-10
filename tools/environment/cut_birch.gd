extends "res://tools/environment/prop.gd"
## Kesik kutlu kayın: düz, ustaca kesilmiş ak kabuklu kütük. Dalları gitmiş, bağlı bezler hâlâ duruyor.
## Gövdenin kesilip götürülen parçası yoktur; yalnızca talaş ve bir yonga kalmış.

const BIRCH: Array[Color] = [Color("2e2a30"), Color("6e6a70"), Color("a8a3a2"), Color("d8d2c6")]
const CUT: Array[Color] = [Color("3a2b22"), Color("6b5238"), Color("9a7a52"), Color("c4a676")]
const CLOTHS: Array[Array] = [
	[Color("3a0d17"), Color("7a1c24"), Color("b02f30"), Color("d9574a")],
	[Color("4a4240"), Color("8c7f6e"), Color("cdbfa2"), Color("f1e6ca")],
	[Color("14203f"), Color("28457c"), Color("4a76b4"), Color("8ab4dc")],
]


func _init() -> void:
	super()
	frame_size = Vector2i(72, 48)
	foot = Vector2(36, 45)


func animations() -> Dictionary:
	return waves(6, 5.0)


func draw(canvas: Canvas, p: Dictionary) -> void:
	# Kökler ve gövde: dik, düz kesikli
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 7, -3), Vector2(side * 16, 0), 3.4, 1.2, BIRCH)
	canvas.cloth(PackedVector2Array([Vector2(-10, 0), Vector2(10, 0), Vector2(9, -22), Vector2(-9, -22)]), BIRCH, 2)
	# Kayının kara çizgileri
	for mark: Array in [[-6, -7, 4], [2, -11, 5], [-3, -16, 3], [5, -18, 3], [-7, -19, 2], [1, -5, 3]]:
		canvas.line(Vector2(mark[0], mark[1]), Vector2(mark[0] + mark[2], mark[1] - 0.6), BIRCH[0], true)
	# Düz kesik: halkalar ustaca, tek yönden
	canvas.ellipse(Vector2(0, -22.5), Vector2(8.8, 2.4), CUT)
	for ring in 3:
		canvas.ellipse(Vector2(0.5, -22.6), Vector2(6.5 - ring * 2.0, 1.6 - ring * 0.45), [CUT[1], CUT[1], CUT[2], CUT[2]])
	canvas.line(Vector2(-8, -21.5), Vector2(8, -21.5), CUT[0], true)
	# Gövdeye bağlı bezler, rüzgârda
	for i in 3:
		var at := Vector2(-6 + i * 6, -13 + (i % 2) * 3)
		var flow := Vector2(5.0 + sin((p.wave + i * 0.3) * TAU) * 2.0, 6.0 + cos((p.wave + i * 0.2) * TAU) * 1.5)
		var ramp: Array[Color] = []
		ramp.assign(CLOTHS[i])
		canvas.cloth(PackedVector2Array([at, at + Vector2(2, -1), at + flow + Vector2(1, 0), at + flow]), ramp)
	rope_tie(canvas, Vector2(0, -13), 9.0, 1)
	# Talaş ve yonga
	for i in 9:
		canvas.dot(Vector2(-20 + noise(i, 3.0) * 40.0, -noise(i, 5.0) * 1.5), CUT[2 + i % 2])
	canvas.cloth(PackedVector2Array([Vector2(18, 0), Vector2(26, -2), Vector2(28, 0)]), CUT)
