extends "res://tools/environment/prop.gd"
## Devrik kayın: kökünden sökülmüş ak kabuklu bir ağaç Kurgan Yazısı'na açılan yolu tıkar.
## Kök tabağı topraklı bir duvar gibi dikilmiş, Yazı'ya bakar; gövdesi ormanın içine, doğuya yatar.
## Ormandan itilince kayanın kenarından devrilir (ShortcutGate.topple).

const BIRCH: Array[Color] = [Color("2e2a30"), Color("6e6a70"), Color("a8a3a2"), Color("d8d2c6")]
const SOIL: Array[Color] = [Color("120d10"), Color("261b19"), Color("3b2c26"), Color("564236")]
const CUT_DARK := Color("3a2b22")
const CUT_MID := Color("9a7a52")
const ROOT: Array[Color] = [Color("120d10"), Color("2c2221"), Color("4d3c33"), Color("75604c")]


func _init() -> void:
	super()
	frame_size = Vector2i(100, 84)
	foot = Vector2(36, 80)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	# Gövde: kök tabağının ardından doğuya, yere doğru yatar
	canvas.capsule(Vector2(4, -30), Vector2(46, -6), 7.5, 6.0, BIRCH)
	for mark: Array in [[14, -27, 5], [24, -22, 4], [33, -17, 5], [40, -12, 3], [19, -32, 3], [29, -24, 3]]:
		canvas.line(Vector2(mark[0], mark[1]), Vector2(mark[0] + mark[2], mark[1] + 1.0), BIRCH[0], true)
	# Gövde yarıdan kırılmış: kıymıklı uç
	for splinter: Array in [[44, -13, 54, -16], [46, -9, 57, -9], [47, -5, 54, -1], [45, -2, 50, 1]]:
		canvas.cloth(PackedVector2Array([Vector2(splinter[0], splinter[1] - 1.5), Vector2(splinter[2], splinter[3]), Vector2(splinter[0], splinter[1] + 1.5)]), BIRCH)
	canvas.ellipse(Vector2(47, -7), Vector2(2.0, 5.5), [CUT_DARK, CUT_DARK, CUT_MID, CUT_MID])
	# Kırık dallar
	for branch: Array in [[22, -26, 28, -42], [36, -16, 44, -30], [38, -14, 35, -28]]:
		canvas.capsule(Vector2(branch[0], branch[1]), Vector2(branch[2], branch[3]), 1.6, 0.8, BIRCH)
	# Kök tabağı: sökülen toprak dik bir duvar gibi durur
	canvas.ellipse(Vector2(0, -34), Vector2(15, 34), SOIL)
	# Toprağı saran kökler, dışa ışınlanır
	for i in 15:
		var angle := -PI * 0.5 + (i / 14.0 - 0.5) * PI * 1.9 + (noise(i, 1.0) - 0.5) * 0.4
		var start := Vector2((noise(i, 7.0) - 0.5) * 8.0, -34 + (noise(i, 8.0) - 0.5) * 20.0)
		var reach := 17.0 + noise(i, 2.0) * 9.0
		var bend := (noise(i, 5.0) - 0.5) * 1.6
		var points: Array[Vector2] = []
		for k in 4:
			var t := k / 3.0
			var a := angle + bend * t
			points.append(start + Vector2(cos(a) * 1.0, sin(a) * 1.7) * reach * t)
		var parts := []
		for k in 3:
			parts.append([points[k], points[k + 1], lerpf(2.0, 0.7, k / 2.0), lerpf(1.6, 0.5, k / 2.0)])
		canvas.merged(parts, ROOT, ROOT[0])
	# Topraktaki taşlar ve sarkan kök uçları
	for stone: Array in [[-6, -52, 2.6], [5, -18, 3.0], [-4, -28, 2.0], [7, -46, 2.2], [-8, -12, 2.4]]:
		canvas.ellipse(Vector2(stone[0], stone[1]), Vector2(stone[2], stone[2] * 0.8), STONE)
	for i in 7:
		var x := -12.0 + i * 4.0
		canvas.line(Vector2(x, -3 - noise(i, 6.0) * 4.0), Vector2(x + 1.0, 0), ROOT[1], true)
	# Kökün dibine yığılmış toprak
	canvas.ellipse(Vector2(-2, -1), Vector2(17, 3), SOIL)
	# Yosun ve likenler
	for i in 18:
		var at := Vector2(-11.0 + noise(i, 3.0) * 22.0, -60.0 + noise(i, 9.0) * 52.0)
		if Vector2(at.x / 15.0, (at.y + 34.0) / 34.0).length() < 0.95:
			canvas.dot(at, LICHEN[2 + i % 2], true)
