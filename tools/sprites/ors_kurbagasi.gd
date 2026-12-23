extends "res://tools/environment/prop.gd"
## Örs Kurbağası: Erlik örse her vurduğunda kurbağa, yılan, ayı çıkar (İnan s. 17–18; Ögel M1 s. 462).
## Kızgın demirden doğmuş iri kurbağa: sırtı örs gibi yassı ve kararmış, karnı ve çatlakları közle parlar.
## Sıçrayıp üstüne iner; ölünce kızgın demir gibi yerde yanar.

const IRON: Array[Color] = [Color("120c10"), Color("2a1d1f"), Color("4a3530"), Color("6e5446")]
const HOT: Array[Color] = [Color("3d0a16"), Color("8c1a22"), Color("dd3a2c"), Color("ffa05a")]


func _init() -> void:
	super()
	frame_size = Vector2i(64, 56)
	foot = Vector2(32, 52)
	rest = {lift = 0.0, stretch = 0.0, squash = 0.0, mouth = 0.0, tilt = 0.0, heat = 0.0, dead = 0.0}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var stretch: float = p.stretch
	var squash: float = p.squash
	var body := Vector2(0, -7.0 - p.lift + squash * 2.0)
	var tilt: float = deg_to_rad(p.tilt)
	var forward := Vector2.RIGHT.rotated(tilt)
	var up := forward.rotated(-PI * 0.5)
	var half := Vector2(10.0 + stretch * 3.0 + squash * 3.0, 6.0 - squash * 2.0 + stretch * 0.5)
	# Arka bacak: katlıyken gövdenin yanında, sıçrarken geriye uzanır
	var thigh := body - forward * 6.0 + up * -2.0
	var heel := thigh - forward * (4.0 + stretch * 9.0) + Vector2(0, 5.0 + p.lift * 0.3 - squash)
	heel.y = minf(heel.y, 0.0) if p.lift < 1.0 else heel.y
	canvas.capsule(thigh, heel, 3.2, 2.0, IRON)
	canvas.capsule(heel, heel + Vector2(5.0 + stretch * 2.0, 0.5), 1.4, 1.2, IRON)
	# Gövde: örs gibi yassı sırt
	canvas.ellipse(body, half, IRON)
	canvas.line(body + up * (half.y - 1.0) - forward * (half.x - 3.0), body + up * (half.y - 1.0) + forward * (half.x - 4.0), IRON[3])
	# Karın közü ve sırttaki çatlaklar
	var glow: Array[Color] = HOT.duplicate()
	if p.dead >= 0.5:
		glow[3] = HOT[2]
	canvas.ellipse(body - up * 3.0 + forward * 1.0, Vector2(half.x - 4.0, 1.8), glow)
	for i in 3:
		var at := body + up * (2.0 + (i % 2)) + forward * (-5.0 + i * 4.0)
		canvas.line(at, at + up * 2.0 + forward * 1.0, HOT[2] if p.heat > 0.5 or i == 1 else HOT[1])
	# Baş ve ağız
	var head := body + forward * (half.x - 1.0) + up * 2.0
	canvas.ellipse(head, Vector2(5.0, 3.6), IRON)
	var jaw: float = p.mouth * 3.0
	canvas.line(head + forward * 1.0 - up * (0.5 + jaw * 0.3), head + forward * 5.0 - up * (0.2 + jaw), HOT[2] if p.mouth > 0.3 else IRON[0])
	if p.mouth > 0.3:
		canvas.ellipse(head + forward * 3.0 - up * (1.0 + jaw * 0.5), Vector2(2.0, 0.5 + jaw * 0.5), HOT)
	# Göz: tepede kızıl kabarcık
	canvas.ellipse(head + up * 3.0 - forward * 0.5, Vector2(1.8, 1.6), IRON)
	canvas.dot(head + up * 3.2, Palette.EYE[0] if p.dead < 0.5 else IRON[1])
	# Ön ayak
	var hand := head - forward * 2.0 - up * 3.0
	canvas.line(hand, hand + Vector2(1.0 + stretch * 3.0, 4.0 - stretch * 2.0 + squash), IRON[2])
	canvas.outline()


func fills_between() -> bool:
	return true


func animations() -> Dictionary:
	var breath := []
	for i in 4:
		breath.append(pose({squash = 0.15 + 0.15 * sin(i / 4.0 * TAU), heat = 1.0 if i == 1 else 0.0}))
	var hops := []
	for amount: Array in [[0.3, 0.0, 0.0], [0.0, 0.6, 5.0], [0.0, 0.8, 9.0], [0.0, 0.4, 5.0], [0.4, 0.0, 0.0]]:
		hops.append(pose({squash = amount[0], stretch = amount[1], lift = amount[2], tilt = -8.0 if amount[2] > 6.0 else 0.0}))
	return {
		Idle = {fps = 4.0, loop = true, frames = breath},
		Chase = {fps = 6.0, loop = true, frames = breath},
		Chase_move = {fps = 10.0, loop = true, frames = hops},
		# Çömelir, karnı kızarır; sonra sıçrayıp üstüne iner
		leap_windup = {fps = 8.0, loop = false, frames = [
			pose({squash = 0.6, heat = 1.0}), pose({squash = 0.9, heat = 1.0, mouth = 0.5}), pose({squash = 1.0, heat = 1.0, mouth = 1.0}),
		]},
		leap_active = {fps = 8.0, loop = false, frames = [
			pose({stretch = 1.0, lift = 10.0, tilt = -18.0, mouth = 1.0, heat = 1.0}),
			pose({stretch = 0.8, lift = 12.0, tilt = 0.0, mouth = 1.0, heat = 1.0}),
			pose({stretch = 0.4, lift = 6.0, tilt = 16.0, mouth = 0.6, heat = 1.0}),
		]},
		leap_recovery = {fps = 7.0, loop = false, frames = [
			pose({squash = 1.0, mouth = 0.3}), pose({squash = 0.5}), pose({squash = 0.2}),
		]},
		Hurt = {fps = 10.0, loop = false, frames = [pose({squash = 0.8, tilt = -12.0, mouth = 1.0, heat = 1.0}), pose({squash = 0.3})]},
		Stunned = {fps = 4.0, loop = true, frames = [pose({squash = 1.0, tilt = 8.0}), pose({squash = 0.8, tilt = 4.0})]},
		Dead = {fps = 8.0, loop = false, frames = [
			pose({squash = 0.6, mouth = 1.0, heat = 1.0, tilt = -10.0}),
			pose({squash = 1.0, heat = 1.0, dead = 1.0}),
			pose({squash = 1.2, heat = 1.0, dead = 1.0}),
		]},
	}
