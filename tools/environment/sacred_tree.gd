extends "res://tools/environment/prop.gd"
## Dilek ağacı: burkulmuş yaşlı gövde, gümüşi yapraklar, dallara bağlanmış bezler.

const BARK: Array[Color] = [Color("17121a"), Color("33292e"), Color("54453f"), Color("81705a")]
const LEAF: Array[Color] = [Color("0e1c20"), Color("1c3a3c"), Color("33645c"), Color("7fb59a")]
const FAR_LEAF: Array[Color] = [Color("0b161b"), Color("122528"), Color("1c3a3b"), Color("2b5450")]
const CLOTHS: Array[Array] = [
	[Color("3a0d17"), Color("7a1c24"), Color("b02f30"), Color("d9574a")],
	[Color("4a4240"), Color("8c7f6e"), Color("cdbfa2"), Color("f1e6ca")],
	[Color("14203f"), Color("28457c"), Color("4a76b4"), Color("8ab4dc")],
	[Color("4d3018"), Color("8f6226"), Color("cf9836"), Color("f6d36e")],
]
## Dallar: gövdeden uca noktalar ve baştaki kalınlık
const BRANCHES := [
	[[Vector2(-1, -48), Vector2(-14, -62), Vector2(-33, -67), Vector2(-50, -62)], 4.6],
	[[Vector2(-16, -62), Vector2(-25, -80), Vector2(-28, -96)], 3.0],
	[[Vector2(0, -50), Vector2(5, -70), Vector2(0, -90), Vector2(4, -106)], 4.4],
	[[Vector2(2, -44), Vector2(19, -57), Vector2(38, -61), Vector2(54, -54)], 4.2],
	[[Vector2(21, -58), Vector2(30, -76), Vector2(37, -92)], 2.8],
]
const FAR_CLUSTERS: Array[Vector3] = [Vector3(-18, -86, 17), Vector3(18, -92, 18), Vector3(-40, -74, 13), Vector3(42, -74, 13), Vector3(0, -108, 14)]
const CLUSTERS: Array[Vector3] = [
	Vector3(-50, -70, 12), Vector3(-30, -98, 14), Vector3(2, -114, 14), Vector3(38, -98, 14), Vector3(55, -64, 11),
	Vector3(-12, -100, 10), Vector3(20, -108, 11), Vector3(-42, -86, 10), Vector3(50, -82, 9),
]
## Bezlerin bağlandığı yerler: dal, dal boyunca oran, boy, renk
const KNOTS := [
	[0, 0.42, 15.0, 0], [0, 0.56, 11.0, 1], [0, 0.68, 17.0, 2], [0, 0.8, 12.0, 0], [0, 0.92, 14.0, 3],
	[3, 0.34, 12.0, 1], [3, 0.46, 17.0, 3], [3, 0.58, 13.0, 0], [3, 0.7, 16.0, 2], [3, 0.82, 11.0, 1], [3, 0.94, 14.0, 0],
]


func _init() -> void:
	super()
	frame_size = Vector2i(152, 140)
	foot = Vector2(76, 137)


func animations() -> Dictionary:
	return waves(8, 6.0)


func draw(canvas: Canvas, p: Dictionary) -> void:
	for cluster in FAR_CLUSTERS:
		_leaves(canvas, cluster, FAR_LEAF, p.wave)
	_wood(canvas)
	for knot: Array in KNOTS:
		_cloth(canvas, knot, p.wave)
	for cluster in CLUSTERS:
		_leaves(canvas, cluster, LEAF, p.wave)
	_trunk_band(canvas, p.wave)


func _wood(canvas: Canvas) -> void:
	var parts := [
		[Vector2(0, -6), Vector2(-4, -20), 8.5, 6.8], [Vector2(-4, -20), Vector2(3, -36), 6.8, 6.0], [Vector2(3, -36), Vector2(0, -52), 6.0, 5.2],
		# Kökler
		[Vector2(-3, -7), Vector2(-15, -3), 5.0, 2.8], [Vector2(-15, -3), Vector2(-26, 0), 2.8, 1.0],
		[Vector2(3, -7), Vector2(14, -3), 5.0, 2.6], [Vector2(14, -3), Vector2(24, 0), 2.6, 1.0],
		[Vector2(0, -5), Vector2(-7, 0), 4.0, 2.0], [Vector2(1, -5), Vector2(8, 0), 4.0, 2.0],
	]
	for branch: Array in BRANCHES:
		var points: Array = branch[0]
		for i in points.size() - 1:
			var start: float = branch[1] * (1.0 - i / float(points.size()))
			parts.append([points[i], points[i + 1], start, maxf(start - branch[1] / points.size(), 0.8)])
	canvas.merged(parts, BARK, BARK[0])
	# Gövdeyi saran kabuk kıvrımları
	for i in 7:
		var x := -5.0 + i * 1.8
		var bend := 0.0
		var previous := Vector2(x * 1.3, -3)
		for y in range(8, 52, 6):
			bend = sin(y * 0.11 + i * 0.5) * 2.2
			var next := Vector2(x * (1.1 - y * 0.008) + bend - 1.5 + (3.0 if y > 30 else 0.0), -y)
			if (i + y) % 5 != 0:
				canvas.line(previous, next, BARK[1] if i % 3 else BARK[3], true)
			previous = next
	# Kovuk
	canvas.ellipse(Vector2(-1, -29), Vector2(2.6, 4.4), [BARK[0], Color("0a0810"), Color("0a0810"), BARK[0]])


func _leaves(canvas: Canvas, cluster: Vector3, ramp: Array[Color], wave: float) -> void:
	var sway := Vector2(sin((wave + cluster.x * 0.006) * TAU) * 1.6, cos((wave + cluster.x * 0.006) * TAU) * 0.7)
	var center := Vector2(cluster.x, cluster.y) + sway
	var puffs := []
	for i in 9:
		var turn := i * 2.4 + cluster.x
		var reach_out := cluster.z * (0.25 + 0.5 * noise(i, cluster.x))
		var at := center + Vector2(cos(turn) * reach_out * 1.25, sin(turn) * reach_out * 0.75)
		var radius := cluster.z * (0.34 + 0.2 * noise(i, cluster.y))
		puffs.append([at, at + Vector2(0.1, 0), radius, radius])
	canvas.merged(puffs, ramp, ramp[0])
	# Tek tek yapraklar: kenarı dağıtır, ışığı kırar
	for i in int(cluster.z * 5.0):
		var turn := noise(i, cluster.x + 1.0) * TAU
		var far := sqrt(noise(i, cluster.y + 2.0)) * cluster.z * 1.12
		var at := center + Vector2(cos(turn) * far * 1.25, sin(turn) * far * 0.82)
		var lit := at.y < center.y - cluster.z * 0.1 and at.x > center.x - cluster.z * 0.6
		var tone: Color = ramp[3] if lit and i % 2 == 0 else ramp[1] if not lit else ramp[2]
		canvas.dot(at, tone)
		canvas.dot(at + Vector2(1, 0), tone)
	# Sarkan sürgünler
	for i in 3:
		var from := center + Vector2((i - 1) * cluster.z * 0.7, cluster.z * 0.5)
		for y in int(5 + noise(i, cluster.x + 4.0) * 7.0):
			canvas.dot(from + Vector2(sin((wave + y * 0.06 + i * 0.3) * TAU) * y * 0.12, y), ramp[1 if y % 3 else 2])


func _cloth(canvas: Canvas, knot: Array, wave: float) -> void:
	var points: Array = BRANCHES[knot[0]][0]
	var along: float = knot[1] * (points.size() - 1)
	var index := mini(int(along), points.size() - 2)
	var from: Vector2 = points[index].lerp(points[index + 1], along - index) + Vector2(0, 1.5)
	var ramp: Array[Color] = []
	ramp.assign(CLOTHS[knot[3]])
	var tail := strand(from, Vector2(0.16, 1.0), knot[2], 6, wave + knot[1], 2.6)
	canvas.merged(chain_capsules(tail, 1.3, 1.5), ramp, ramp[0])
	canvas.dot(from, ramp[3])


## Gövdeye dolanmış al kuşak
func _trunk_band(canvas: Canvas, wave: float) -> void:
	var ramp: Array[Color] = []
	ramp.assign(CLOTHS[0])
	canvas.merged([[Vector2(-9, -17), Vector2(3.5, -15), 1.6, 1.6]], ramp, ramp[0])
	canvas.merged([[Vector2(-10.5, -21), Vector2(2, -20), 1.1, 1.1]], [CLOTHS[1][0], CLOTHS[1][1], CLOTHS[1][2], CLOTHS[1][3]], CLOTHS[1][0])
	for i in 2:
		canvas.merged(chain_capsules(strand(Vector2(2.5, -15), Vector2(0.3 - i * 0.25, 1.0), 10.0 - i * 2.0, 4, wave + i * 0.3, 1.6), 1.3, 0.9), ramp, ramp[0])
