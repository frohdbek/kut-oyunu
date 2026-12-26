extends RefCounted
## İnsan iskeleti: kalça, gövde eğimi, el ve ayak hedeflerinden dirsek ve dizleri bulur.
## Karakterler bundan türer, parçaları draw() içinde giydirir ve animations() ile kareleri verir.

const Palette := preload("res://tools/sprites/palette.gd")
const Canvas := preload("res://tools/sprites/pixel_canvas.gd")

const THIGH := 9.5
const SHIN := 9.0
const UPPER_ARM := 7.0
const FOREARM := 7.0
const TORSO := 13.0
const ANKLE := 2.5 ## Bileğin tabandan yüksekliği
const GLOW_RINGS: Dictionary[float, float] = {5.2: 0.12, 3.2: 0.28, 1.0: 0.8} ## Hale yarıçapı → opaklık, dıştan içe

var frame_size := Vector2i(96, 80)
var foot := Vector2(48, 76) ## Ayak noktasının kare içindeki yeri; sahnede Sprite.offset = -foot
var zoom := 1.0
var is_lit := true ## Işık kabartısını göstersin mi? Kendi parlayan ruh, sis ve alevde kapalı
## Karanlıkta da parlayan renkler. Doluysa ayrı bir "<ad>_glow" sayfası üretilir.
var glow_colors: Array[Color] = []
## Rampa → doku adı (pixel_canvas "_textured"). Büyük gövdeler için; küçük karakterde kirlilik yapar.
var surfaces: Array = []

## Pozda verilmeyen değerler. Açılar derece, eller omuza göre, ayaklar yere göredir.
## blade: 0 yukarı, 90 ileri, 180 aşağı.
var rest := {
	hip = Vector2(0, -19.5), lean = 4.0, head = 0.0,
	near_foot = Vector2(-5, 0), far_foot = Vector2(5, 0), near_toe = 0.0, far_toe = 0.0,
	hand = Vector2(5, 11), far_hand = Vector2(4, 11), blade = 120.0,
	sway = 0.0,
}


## Animasyon listesi: ad → {fps, loop, frames: [poz, ...]}. Sıra, sprite sayfasının satır sırasıdır.
func animations() -> Dictionary:
	return {}


## Yere serilince gövdenin döndüğü açı; 0 ise serilme çizilmez.
func fall_angle() -> float:
	return 0.0


## animations() ve vurulma pozundan türetilen serilme kareleri.
func all_animations() -> Dictionary:
	var result := animations()
	if not is_zero_approx(fall_angle()):
		var struck: Dictionary = result.Hurt.frames[0]
		result.Fallen = {fps = 12.0, loop = false, frames = _turned(struck, [0.3, 0.65, 1.0])}
		result.Fallen_up = {fps = 9.0, loop = false, frames = _turned(struck, [1.0, 0.6, 0.25])}
	if fills_between():
		for id: String in result:
			if id not in stepped():
				result[id] = _filled(result[id])
	return result


## Pozların arasına kare türetilsin mi? Çevre nesnelerinde kapalıdır.
func fills_between() -> bool:
	return true


## Kareler dört yandan kırpılıp sıkı mı dizilsin (build_sprites.gd `_build_tight`)? Bütün karakterler böyledir; bunları
## character.gdshader boyar ve karenin tam yerini bilir (SpriteVisual). Nesnelerin gölgelendiricisi bütün kareye bakar.
func packs_tight() -> bool:
	return fills_between()


## Karesi oyun koduyla seçilen, bu yüzden sayısı değişmeyen animasyonlar.
func stepped() -> Array[String]:
	return []


## Her iki pozun arasına bir ara poz koyar, süre aynı kalır. Kumaş ve saç gövdenin hareketine gecikerek uyar.
func _filled(animation: Dictionary) -> Dictionary:
	var keys: Array = animation.frames
	var frames := []
	for i in keys.size():
		frames.append(keys[i])
		if i + 1 < keys.size():
			frames.append(_between(keys[i], keys[i + 1]))
		elif animation.loop and keys.size() > 1:
			frames.append(_between(keys[i], keys[0]))
	_drape(frames, animation.loop)
	return {fps = animation.fps * frames.size() / keys.size(), loop = animation.loop, frames = frames}


func _between(from: Dictionary, to: Dictionary) -> Dictionary:
	var result := from.duplicate()
	for key in from:
		# Yalnızca birinde bulunan işaret (takla, yere oturma) ara poz kaldırmaz: önceki poz sürer.
		if not to.has(key) or (from[key] is bool and key in ["grounded", "airborne"] and from[key] != to[key]):
			return result
	if to.size() != from.size():
		return result
	for key in from:
		if from[key] is float and to[key] is float:
			var step: float = to[key] - from[key]
			if key == "spark" and step < 0.0: # Kare sayacı başa dönüyor
				continue
			if key in ["wave", "step"]: # Döngünün başına dönerken geri sarmaz
				step = wrapf(step, -0.5, 0.5)
			elif key in ["blade", "club"] and absf(step) > 180.0:
				step = wrapf(step, -180.0, 180.0)
			result[key] = from[key] + step * 0.5
		elif from[key] is Vector2 and to[key] is Vector2:
			result[key] = from[key].lerp(to[key], 0.5)
	return result


## Gövde ileri atılınca kumaş arkada kalır, durunca öne savrulup oturur.
func _drape(frames: Array, loop: bool) -> void:
	if frames.size() < 2 or not frames[0].has("sway") or not frames[0].has("hip"):
		return
	var swing := 0.0
	var speed := 0.0
	var waved := []
	for lap in 2 if loop else 1: # Döngü ilk turda oturur, ikincisi yazılır.
		waved.clear()
		for i in frames.size():
			var last: Dictionary = frames[i - 1] if i > 0 or loop else frames[0]
			var push: float = shoulder(frames[i]).x - shoulder(last).x + (frames[i].hand.x - last.hand.x) * 0.12
			speed = speed * 0.6 + push * 0.55 - swing * 0.35
			swing = clampf(swing + speed, -3.5, 3.5)
			waved.append(pose({sway = frames[i].sway + swing, flutter = i / float(frames.size())}, frames[i]))
	for i in frames.size():
		frames[i] = waved[i]


func _turned(struck: Dictionary, amounts: Array) -> Array:
	var frames := []
	for amount: float in amounts:
		frames.append(pose({spin = fall_angle() * amount, pivot = Vector2(0, -20), grounded = true}, struck))
	return frames


func draw(_canvas: Canvas, _pose: Dictionary) -> void:
	pass


## Gövde yerleştirildikten sonra çizilenler (yere düşen silah gibi).
func finish(_canvas: Canvas, _pose: Dictionary) -> void:
	pass


## Çerçevesiz çizilenler: alev, kıvılcım, ışık.
func draw_light(_canvas: Canvas, _pose: Dictionary) -> void:
	pass


func render(pose: Dictionary) -> Image:
	var canvas := Canvas.new(frame_size, foot, zoom)
	for surface: Array in surfaces:
		canvas.surfaces[surface[0][2]] = surface[1]
	draw(canvas, pose)
	if pose.has("spin"):
		canvas.rotate(pose.get("pivot", Vector2(0, -12)), pose.spin)
	if pose.get("grounded", false):
		canvas.settle()
	finish(canvas, pose)
	if not pose.get("airborne", false):
		canvas.clip_below_ground()
	canvas.outline()
	draw_light(canvas, pose)
	if pose.has("dissolve"):
		canvas.dissolve(pose.dissolve, 11)
	return canvas.image


## Karenin yalnızca parlayan pikselleri, çevrelerinde uzaklaştıkça sönen hale ile.
func render_glow(frame: Image) -> Image:
	var glow := Image.create_empty(frame_size.x, frame_size.y, false, Image.FORMAT_RGBA8)
	var lit: Array[Vector2i] = []
	for y in frame_size.y:
		for x in frame_size.x:
			var color := frame.get_pixel(x, y)
			if color.a > 0.0 and glow_colors.any(color.is_equal_approx):
				lit.append(Vector2i(x, y))
	for radius: float in GLOW_RINGS:
		for pixel in lit:
			for y in range(-int(radius), int(radius) + 1):
				for x in range(-int(radius), int(radius) + 1):
					var at := pixel + Vector2i(x, y)
					if Vector2(x, y).length() <= radius and Rect2i(Vector2i.ZERO, frame_size).has_point(at):
						glow.set_pixelv(at, Color(glow_colors[0], GLOW_RINGS[radius]))
	for pixel in lit:
		glow.set_pixelv(pixel, frame.get_pixelv(pixel))
	return glow


func pose(changes: Dictionary, base := rest) -> Dictionary:
	var result := base.duplicate()
	result.merge(changes, true)
	return result


func blend(from: Dictionary, to: Dictionary, weight: float) -> Dictionary:
	var result := to.duplicate()
	for key in to:
		if from.has(key) and (to[key] is float or to[key] is Vector2):
			result[key] = lerp(from[key], to[key], weight)
	return result


## Yürüyüş ve koşu döngüsü. stride: ayağın yerde kaydığı yarım mesafe, stance: yerde kalma oranı.
func gait(base: Dictionary, count: int, stride: float, lift: float, stance: float, bob: float,
		arm_swing: float) -> Array:
	var frames := []
	for i in count:
		var phase := float(i) / count
		var near := _foot(phase, stride, lift, stance)
		var far := _foot(fposmod(phase + 0.5, 1.0), stride, lift, stance)
		var swing := cos(phase * TAU)
		frames.append(pose({
			near_foot = Vector2(near.x, near.y), near_toe = near.z,
			far_foot = Vector2(far.x, far.y), far_toe = far.z,
			hip = base.hip + Vector2(0, bob * cos(phase * TAU * 2.0)),
			hand = base.hand + Vector2(-swing * arm_swing, -absf(swing) * arm_swing * 0.25),
			far_hand = base.far_hand + Vector2(swing * arm_swing, -absf(swing) * arm_swing * 0.25),
			blade = base.blade + swing * arm_swing * 1.5,
			sway = sin(phase * TAU * 2.0) * 1.2 + base.sway,
		}, base))
	return frames


func joint(from: Vector2, to: Vector2, first: float, second: float, bend: float) -> Vector2:
	var line := to - from
	var distance := clampf(line.length(), absf(first - second) + 0.1, first + second - 0.05)
	var along := (first * first - second * second + distance * distance) / (2.0 * distance)
	var height := sqrt(maxf(first * first - along * along, 0.0))
	var direction := line.normalized() if line.length() > 0.01 else Vector2.DOWN
	return from + direction * along + direction.orthogonal() * height * bend


## Uzuv boyunu aşan hedefi ulaşılabilir noktaya çeker.
func reach(from: Vector2, to: Vector2, length: float) -> Vector2:
	return from + (to - from).limit_length(length - 0.05)


func shoulder(p: Dictionary) -> Vector2:
	return p.hip + Vector2(0, -TORSO).rotated(deg_to_rad(p.lean))


func knee(p: Dictionary, side: String) -> Vector2:
	return joint(hip_joint(p, side), ankle(p, side), THIGH, SHIN, 1.0)


func hip_joint(p: Dictionary, side: String) -> Vector2:
	return p.hip + (Vector2(-1.5, 0) if side == "near" else Vector2(1.5, 0))


func ankle(p: Dictionary, side: String) -> Vector2:
	# Topuk kalkınca bilek yükselir ki parmak ucu yere gömülmesin.
	var heel_lift := maxf(sin(deg_to_rad(p[side + "_toe"])), 0.0) * 4.0
	return reach(hip_joint(p, side), p[side + "_foot"] - Vector2(0, ANKLE + heel_lift), THIGH + SHIN)


func toe(p: Dictionary, side: String, length: float) -> Vector2:
	return ankle(p, side) + Vector2(length, 1.0).rotated(deg_to_rad(p[side + "_toe"]))


func blade_direction(angle: float) -> Vector2:
	return Vector2.UP.rotated(deg_to_rad(angle))


## Dalgalanan saç veya bez tutamının noktaları. Yere değen bölüm arkaya doğru yayılır.
func strand(root: Vector2, flow: Vector2, length: float, count: int, wave: float, sway: float, airborne := false) -> PackedVector2Array:
	var points := PackedVector2Array()
	var direction := flow.normalized()
	for i in count + 1:
		var t := i / float(count)
		var ripple := sin((wave - t * 0.9) * TAU) * sway * t
		var at := root + direction * length * flow.length() * t + direction.orthogonal() * ripple
		at.x += flow.x * t * t * 12.0
		if at.y > -2.0 and not airborne:
			at.x -= (at.y + 2.0) * 0.7
			at.y = -2.0
		points.append(at)
	return points


func chain_capsules(chain: PackedVector2Array, start: float, end: float) -> Array:
	var parts := []
	var count := chain.size() - 1
	for i in count:
		parts.append([chain[i], chain[i + 1], lerpf(start, end, i / float(count)), lerpf(start, end, (i + 1.0) / count)])
	return parts


# x, y: ayak yeri; z: parmak ucu açısı.
func _foot(phase: float, stride: float, lift: float, stance: float) -> Vector3:
	if phase < stance:
		return Vector3(lerpf(stride, -stride, phase / stance), 0.0, 0.0)
	var air := (phase - stance) / (1.0 - stance)
	var x := lerpf(-stride, stride, ease(air, -1.6))
	return Vector3(x, -sin(air * PI) * lift, lerpf(50.0, -18.0, air))
