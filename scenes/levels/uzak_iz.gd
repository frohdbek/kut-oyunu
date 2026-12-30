class_name UzakIz
extends Node2D
## İlk varışta uzakta görünen iz (`IlkVaris`). Kodla çizilir; açık havada arka planın önünde, karoların ardındadır ve
## uzak katman gibi yavaş kayar. Yeraltında duvarın önünde, dünyada sabit durur. Boss'ların yalnızca karaltısı görünür.

enum Kind { LAMPS, STONES, EYES, MOUNTAIN, ROOT, WING, RIFT, HORNS }

const FAR := Vector2(0.08, 0.0) ## Uzak katmanın kayma payı
const LAMP_SPOTS: Array[Vector2] = [Vector2(604, 128), Vector2(668, 122), Vector2(732, 130), Vector2(796, 124)]
const LAMP_OUT: Array[float] = [5.3, 3.9, 3.0, 2.2] ## Kandillerin sönüş anı
const STONE_SPOTS: Array[Vector3] = [Vector3(-206, 34, 17), Vector3(-176, 31, 21), Vector3(-147, 30, 16), Vector3(-119, 29, 20), Vector3(-90, 30, 18), Vector3(-61, 31, 22), Vector3(-32, 32, 17), Vector3(8, 34, 32)]
const EYE_SPOTS: Array[Vector2] = [Vector2(30, -34), Vector2(-80, -30), Vector2(58, 2), Vector2(-106, 6), Vector2(120, -2), Vector2(-54, 12), Vector2(6, 12)]

var kind := Kind.LAMPS
var life := 7.0

var _time := -1.0
var _home := Vector2.ZERO ## Kameranın manzaradaki yeri
var _figure: AnimatedSprite2D
var _gleam: AnimatedSprite2D
var _halo: GradientTexture2D


func _ready() -> void:
	var unlit := CanvasItemMaterial.new()
	unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unlit
	z_index = -19
	_halo = GradientTexture2D.new()
	_halo.fill = GradientTexture2D.FILL_RADIAL
	_halo.fill_from = Vector2(0.5, 0.5)
	_halo.fill_to = Vector2(1.0, 0.5)
	_halo.gradient = Gradient.new()
	_halo.gradient.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	_halo.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.4), Color(1, 1, 1, 0)])
	match kind:
		Kind.LAMPS:
			z_index = -4
			_figure = _shade("albasti", &"Idle", Vector2(165, 186), Color(0.02, 0.01, 0.03))
			_gleam = _shade("albasti_glow", &"Idle", Vector2(165, 186), Color.WHITE)
		Kind.HORNS:
			z_index = -4
			_figure = _shade("erlik", &"Idle", Vector2(176, 240), Color(0.03, 0.0, 0.01))
		Kind.WING:
			z_index = 6
			_figure = _shade("kara_kus", &"Soar", Vector2(192, 150), Color(0.09, 0.09, 0.14))
			_figure.scale = Vector2.ONE * 1.35
	hide()


func open() -> void:
	_time = 0.0
	show()


func _process(delta: float) -> void:
	if _time < 0.0 or GameFeel.is_frozen():
		return
	_time += delta
	var camera := get_viewport().get_camera_2d()
	if camera != null and z_index == -19:
		var center := camera.get_screen_center_position()
		if _time < 2.0:
			_home = center
		global_position = (center + (_home - center) * FAR).round()
	elif camera != null and kind == Kind.WING:
		global_position = camera.get_screen_center_position()
	_move()
	queue_redraw()


## 0 → 1 → 0: iz açılır, kalır, söner.
func _presence(rise := 0.8, fall := 1.0) -> float:
	return clampf(_time / rise, 0.0, 1.0) * clampf((life - _time) / fall, 0.0, 1.0)


func _shade(sheet: String, animation: StringName, foot: Vector2, color: Color) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = load("res://assets/sprites/%s_frames.tres" % sheet)
	sprite.centered = false
	sprite.offset = -foot
	sprite.modulate = color
	sprite.modulate.a = 0.0
	sprite.use_parent_material = true
	add_child(sprite)
	sprite.play(animation)
	return sprite


func _move() -> void:
	match kind:
		Kind.LAMPS:
			_figure.global_position = Vector2(706.0 - _time * 9.0, 219.0)
			_figure.flip_h = false
			_figure.modulate.a = smoothstep(2.9, 3.8, _time) * (1.0 - smoothstep(5.2, 5.4, _time)) * 0.95
			_gleam.global_position = _figure.global_position
			_gleam.modulate.a = smoothstep(4.0, 4.4, _time) * (1.0 - smoothstep(6.0, 6.3, _time))
		Kind.HORNS:
			_figure.global_position = Vector2(505, 197)
			_figure.scale = Vector2.ONE * 0.8
			_figure.modulate.a = smoothstep(1.0, 2.6, _time) * clampf((life - _time) / 0.8, 0.0, 1.0)
		Kind.WING:
			var pass_ratio := clampf((_time - 1.6) / 3.4, 0.0, 1.0)
			_figure.position = Vector2(lerpf(-520.0, 560.0, pass_ratio), -30.0 - sin(pass_ratio * PI) * 34.0)
			_figure.modulate.a = 0.62 if pass_ratio > 0.0 and pass_ratio < 1.0 else 0.0


func _draw() -> void:
	if _time < 0.0:
		return
	match kind:
		Kind.LAMPS: _draw_lamps()
		Kind.STONES: _draw_stones()
		Kind.EYES: _draw_eyes()
		Kind.MOUNTAIN: _draw_mountain()
		Kind.ROOT: _draw_root()
		Kind.WING: _draw_feathers()
		Kind.RIFT: _draw_rift()
		Kind.HORNS: _draw_horns()


func _glow(at: Vector2, size: Vector2, color: Color) -> void:
	draw_texture_rect(_halo, Rect2(at - size * 0.5, size), false, color)


func _dot(at: Vector2, size: Vector2, color: Color) -> void:
	draw_rect(Rect2(at.round(), size), color)


## Tavandan sarkan kandiller uzaktan yakına bir bir söner; sonuncunun önünde uzun saçlı bir karaltı durur.
func _draw_lamps() -> void:
	draw_set_transform(-global_position)
	for i in LAMP_SPOTS.size():
		var at := LAMP_SPOTS[i]
		var left := LAMP_OUT[i] - _time
		_dot(Vector2(at.x, 92), Vector2(1, at.y - 92), Color(0.1, 0.08, 0.1))
		_dot(at + Vector2(-5, 0), Vector2(11, 2), Color(0.36, 0.25, 0.16))
		_dot(at + Vector2(-4, 2), Vector2(9, 3), Color(0.24, 0.16, 0.12))
		_dot(at + Vector2(-2, 5), Vector2(5, 1), Color(0.16, 0.1, 0.09))
		if left > 0.0:
			var flicker := 0.86 + 0.14 * sin(_time * 11.0 + i * 2.0)
			if left < 0.5: # Sönmeden önce çırpınır
				flicker *= 0.35 + 0.65 * absf(sin(left * 26.0))
			_glow(at + Vector2(0, 22), Vector2(150, 160), Color(1.0, 0.55, 0.2, 0.62 * flicker))
			_dot(at + Vector2(-1, -5), Vector2(3, 5), Color(1.0, 0.62, 0.2, flicker))
			_dot(at + Vector2(0, -7 - int(flicker * 2.0)), Vector2(1, 5), Color(1.0, 0.9, 0.6, flicker))
		elif left > -1.8: # Söndükten sonra ince duman
			for k in 7:
				_dot(at + Vector2(sin(_time * 3.0 + k * 0.8) * (k * 0.5), -4 - k * 4 + left * 3.0), Vector2(1, 2), Color(0.6, 0.6, 0.7, 0.35 * (1.0 + left / 1.8)))


## Ufukta taş dizisi: her birinden bir ışık kalkıp Bayterek'e süzülür. En sondaki büyük taştan kalkmaz.
func _draw_stones() -> void:
	var show_ratio := _presence(1.2)
	for i in STONE_SPOTS.size():
		var spot := STONE_SPOTS[i]
		var is_last := i == STONE_SPOTS.size() - 1
		var body := Color(0.1, 0.12, 0.26, show_ratio) if is_last else Color(0.17, 0.21, 0.4, show_ratio)
		var edge := Color(0.36, 0.43, 0.72, show_ratio) if is_last else Color(0.56, 0.65, 0.95, show_ratio)
		for row in int(spot.z):
			var top := spot.z - row
			var wide := (11.0 if is_last else 8.0) - maxf(5.0 - top, 0.0) - (1.0 if (row + i) % 5 == 0 else 0.0)
			var lean := roundf(row * (0.1 if i % 2 == 0 else -0.07))
			var left := spot.x - 4.0 + lean + maxf(4.0 - top, 0.0)
			_dot(Vector2(left, spot.y - row), Vector2(wide, 1), body)
			_dot(Vector2(left + wide - 2.0, spot.y - row), Vector2(2, 1), edge) # Ay sağdadır
		_dot(Vector2(spot.x - 7, spot.y), Vector2(16, 2), Color(0.03, 0.04, 0.1, 0.8 * show_ratio))
		if is_last:
			continue
		var age := _time - 0.9 - i * 0.42
		if age < 0.0:
			continue
		var lift := clampf(age / 3.6, 0.0, 1.0)
		var from := Vector2(spot.x, spot.y - spot.z - 2)
		var to := Vector2(133, -8)
		var at := from.lerp(to, lift * lift) + Vector2(sin(age * 3.0 + i) * 3.0, -58.0 * sin(lift * PI * 0.85))
		var alpha := minf(age * 2.0, 1.0) * (1.0 - smoothstep(0.85, 1.0, lift)) * clampf(life - _time, 0.0, 1.0)
		_glow(at, Vector2(26, 26), Color(0.5, 0.78, 1.0, 0.6 * alpha))
		_dot(at - Vector2(1, 1), Vector2(3, 3), Color(0.85, 0.96, 1.0, alpha))
		for k in 5:
			var back := maxf(lift - 0.02 * (k + 1), 0.0)
			var tail := from.lerp(to, back * back) + Vector2(sin(age * 3.0 + i - k * 0.2) * 3.0, -58.0 * sin(back * PI * 0.85))
			_dot(tail, Vector2(1, 1), Color(0.6, 0.84, 1.0, alpha * (0.6 - k * 0.11)))


## Sisin ardında yedi boyun kalkar, gözler bir bir açılır, birlikte kapanır.
func _draw_eyes() -> void:
	var rise := smoothstep(0.0, 2.2, _time) * clampf((life - _time) / 0.9, 0.0, 1.0)
	var body := Vector2(8, 96)
	var ink := Color(0.0, 0.05, 0.07, 0.62 * rise)
	for i in EYE_SPOTS.size():
		var head := EYE_SPOTS[i] + Vector2(sin(_time * 0.9 + i) * 2.0, (1.0 - rise) * 26.0)
		var bend := Vector2(lerpf(body.x, head.x, 0.7) + signf(head.x - body.x) * 14.0, lerpf(body.y, head.y, 0.35))
		var neck := PackedVector2Array()
		for k in 15:
			var ratio := k / 14.0
			neck.append(body.lerp(bend, ratio).lerp(bend.lerp(head + Vector2(0, 6), ratio), ratio))
		draw_polyline(neck, ink, 13.0)
		draw_set_transform(head, 0.0, Vector2(1.5, 1.0))
		draw_circle(Vector2.ZERO, 9.0, ink)
		draw_set_transform(Vector2.ZERO)
	for i in EYE_SPOTS.size():
		var opens := clampf((_time - 1.5 - i * 0.34) * 5.0, 0.0, 1.0) * clampf((life - 1.0 - _time) * 7.0, 0.0, 1.0)
		if fposmod(_time + i * 0.73, 3.1) < 0.09:
			opens = 0.0
		if opens <= 0.0:
			continue
		var head := EYE_SPOTS[i] + Vector2(sin(_time * 0.9 + i) * 2.0, (1.0 - rise) * 26.0)
		_glow(head, Vector2(48, 34), Color(1.0, 0.72, 0.2, 0.5 * opens))
		for side: float in [-7.0, 3.0]:
			var inner := 3.0 if side < 0.0 else 0.0 # Göz iç köşesine doğru iner
			_dot(head + Vector2(side, -1), Vector2(5, 1.0 + roundf(opens)), Color(1.0, 0.84, 0.36))
			_dot(head + Vector2(side + inner, 1), Vector2(2, 1), Color(1.0, 0.6, 0.2))


## Dağın yamacında tek bir göz açılır, yolu tarar, kapanır.
func _draw_mountain() -> void:
	var at := Vector2(-22, -10)
	var opens := smoothstep(1.0, 2.6, _time) * (1.0 - smoothstep(life - 1.5, life - 0.8, _time))
	if absf(_time - 3.5) < 0.12:
		opens *= 0.1
	var shown := _presence(1.4, 0.7)
	_glow(at, Vector2(190, 120), Color(1.0, 0.42, 0.1, 0.6 * opens))
	var half := 26
	var look := roundf(sin((_time - 2.6) * 1.5) * 9.0) if _time > 2.6 else 0.0
	for x in range(-half - 4, half + 5):
		var ratio := absf(float(x)) / (half + 5)
		var lid := pow(1.0 - pow(ratio, 1.7), 0.9)
		_dot(at + Vector2(x, -roundf(lid * 13.0)), Vector2(1, roundf(lid * 13.0) + roundf(lid * 9.0)), Color(0.13, 0.03, 0.04, 0.9 * shown)) # Kovuk
		var up := roundf(maxf(lid - 0.12, 0.0) * 11.0 * opens)
		var down := roundf(maxf(lid - 0.12, 0.0) * 8.0 * opens)
		for y in range(int(-up), int(down)):
			var away := Vector2(x - look, y * 1.05).length()
			var color := Color(0.42, 0.1, 0.07)
			if away < 11.0:
				color = Color(1.0, 0.5, 0.12) if away > 8.0 else (Color(1.0, 0.72, 0.24) if away > 5.0 else Color(1.0, 0.9, 0.55))
			if absf(x - look) < 1.6 and absf(y) < 8.0:
				color = Color(0.1, 0.02, 0.03)
			if y < -up + 2: # Üst kapağın gölgesi
				color = color.darkened(0.45)
			_dot(at + Vector2(x, y), Vector2.ONE, color)


## Bayterek'in gövdesinden köke altın ışıklar iner, kökte kararır; dallardan yapraklar dökülür.
func _draw_root() -> void:
	var tree := get_tree().get_first_node_in_group(&"landmarks") as Landmark
	if tree == null:
		return
	draw_set_transform(-global_position)
	var foot := Vector2(tree.global_position.x, minf(tree.global_position.y, _home.y + 30.0)) # Gövdenin dibi pusun ardındadır
	var tall := tree.image.texture.get_height() * tree.image.scale.y
	var alpha := _presence(0.8)
	for i in 26:
		var age := _time - 0.4 - i * 0.16
		if age < 0.0 or age > 2.6:
			continue
		var ratio := age / 2.6
		var x := foot.x + (float(i * 7 % 11) - 5.0) / 5.0 * tall * lerpf(0.035, 0.055, ratio)
		var y := foot.y - tall * 0.55 * (1.0 - ratio * ratio)
		var heat := (1.0 - smoothstep(0.72, 1.0, ratio)) * alpha
		_glow(Vector2(x, y), Vector2(20, 26), Color(1.0, 0.72, 0.2, 0.75 * heat))
		for k in 7:
			_dot(Vector2(x, y - k * 2.0), Vector2(2, 2), Color(1.0, 0.95 - k * 0.05, 0.66 - k * 0.06, heat * (1.0 - k * 0.13)))
	var stain := smoothstep(2.4, 4.6, _time) * alpha
	for i in 11: # Kökten yukarı yürüyen kara damarlar
		var x := foot.x + (i - 5) * tall * 0.011
		var reach := tall * (0.1 + 0.12 * absf(sin(i * 2.3))) * stain
		for k in int(reach / 2.0):
			_dot(Vector2(x + sin(k * 0.4 + i) * 0.8, foot.y - k * 2.0), Vector2(3, 2), Color(0.05, 0.02, 0.06, stain * (1.0 - k * 2.0 / maxf(reach, 1.0) * 0.6)))
	for i in 22:
		var age := _time - 1.6 - i * 0.13
		if age < 0.0:
			continue
		var from := foot + Vector2((float(i * 13 % 23) / 11.0 - 1.0) * tall * 0.24, -tall * (0.6 + 0.2 * float(i * 5 % 7) / 7.0))
		var at := from + Vector2(sin(age * 2.2 + i) * 7.0 - age * 5.0, age * 22.0)
		_dot(at, Vector2(3, 2) if sin(age * 5.0 + i) > 0.0 else Vector2(2, 3), Color(0.56, 0.42, 0.12, alpha * clampf((foot.y - at.y) / 14.0, 0.0, 1.0)))


## Kanadın ardından ağır ağır inen tüyler.
func _draw_feathers() -> void:
	for i in 6:
		var age := _time - 2.4 - float(i * 5 % 6) * 0.3
		if age < 0.0:
			continue
		var at := Vector2(-170.0 + float(i * 5 % 6) * 58.0 + sin(age * 1.8 + i * 2.1) * 18.0, -96.0 + float(i * 7 % 5) * 9.0 + age * (22.0 + i % 3 * 7.0))
		var tilt := cos(age * 1.8 + i) * 0.7
		draw_set_transform(at.round(), tilt)
		var alpha := _presence(0.5) * minf(age * 3.0, 1.0)
		draw_rect(Rect2(-8, -1, 14, 3), Color(0.12, 0.12, 0.18, alpha))
		draw_rect(Rect2(-5, -2, 9, 1), Color(0.2, 0.2, 0.29, alpha))
		draw_rect(Rect2(6, 0, 4, 1), Color(0.55, 0.5, 0.42, alpha))


## Ufukta yer yarılmıştır; yarık solukla parlayıp söner, korlar göğe çıkar.
func _draw_rift() -> void:
	var at := Vector2(-104, 34)
	var alpha := _presence(1.2)
	var breath := 0.5 + 0.5 * sin(_time * 2.1 - 1.2)
	_glow(at + Vector2(0, -26), Vector2(300, 210), Color(0.2, 0.02, 0.07, 0.75 * alpha))
	for i in 16: # Yarıktan çıkan kara duman
		var age := fposmod(_time * 0.16 + i / 16.0, 1.0)
		var puff := at + Vector2(sin(age * 5.0 + i * 1.7) * 12.0 + age * 34.0, -age * 118.0)
		_glow(puff, Vector2.ONE * (24.0 + age * 58.0), Color(0.09, 0.02, 0.06, alpha * 0.6 * (1.0 - age) * minf(age * 6.0, 1.0)))
	_glow(at + Vector2(0, -6), Vector2(230, 60 + 46 * breath), Color(1.0, 0.25, 0.07, alpha * (0.5 + 0.5 * breath)))
	_glow(at + Vector2(0, -14), Vector2(90, 90 + 60 * breath), Color(1.0, 0.5, 0.16, alpha * (0.25 + 0.5 * breath)))
	for x in range(-62, 63):
		var edge := pow(1.0 - absf(x) / 63.0, 0.7)
		var jag := float((x * 7 + 130) % 5 == 0) + float((x * 11 + 140) % 7 < 2)
		var up := roundf(edge * 5.0 - jag)
		var down := roundf(edge * 6.0 + jag * 0.5)
		_dot(at + Vector2(x, -up - 2), Vector2(1, up + down + 4), Color(0.08, 0.01, 0.03, alpha))
		if up + down < 2.0:
			continue
		_dot(at + Vector2(x, -up + 1), Vector2(1, up + down - 1), Color(0.78, 0.14, 0.05, alpha))
		var core := roundf((up + down) * (0.25 + 0.4 * breath))
		_dot(at + Vector2(x, down - core), Vector2(1, core), Color(1.0, lerpf(0.45, 0.85, edge * breath), 0.2, alpha))
	for i in 30:
		var age := fposmod(_time * 0.45 + i * 0.137, 1.0)
		var spark := at + Vector2((float(i * 17 % 29) / 14.0 - 1.0) * 46.0 + sin(age * 6.0 + i) * 7.0, -4.0 - age * (56.0 + i % 5 * 14.0))
		_dot(spark, Vector2(1, 1) if i % 3 else Vector2(2, 2), Color(1.0, 0.66, 0.25, alpha * (1.0 - age)))


## Duvarda boynuzlu, taçlı bir gölge doğrulur; iki göz açılır.
func _draw_horns() -> void:
	draw_set_transform(-global_position)
	var alpha := _presence(1.0, 0.8)
	var throb := 0.85 + 0.15 * sin(_time * 2.6)
	_glow(Vector2(505, 130), Vector2(300, 230), Color(1.0, 0.2, 0.07, 0.75 * alpha * throb))
	_glow(Vector2(505, 118), Vector2(170, 150), Color(1.0, 0.46, 0.16, 0.5 * alpha * throb))
