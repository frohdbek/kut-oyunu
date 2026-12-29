class_name BossFarewell
extends Node2D
## Boss yenildikten sonraki kısa sessizlik (OT-154): kamera boss'un düştüğü yerde kalır, orada bir iz belirir, alttaki
## şeritte iki söz okunur. İlki hikâyeyi bir adım ilerletir, ikincisi yeni bir soru bırakır. BossArena oynatır; basılı tutunca geçilir.
## Arenada `Farewell` adıyla durur; iz koddan çizilir.

enum Sign { LEAVES, LIVES, MOON, TALLY, CORDS }

@export var sign := Sign.LEAVES
@export var lines: PackedStringArray = []
@export var wait := 1.8 ## Boss'un ölümünden sonra, sn
@export var line_time := 3.6
@export var focus := Vector2(0, -56)
@export var sound := &""
@export var tone := Color(1.0, 0.86, 0.55)

## Kökler: yanı ve boyu, kabarması, kıvrımı, kalınlığı
const ROOTS := [[-118.0, 9.0, 3.0, 6.0], [-58.0, 20.0, 1.4, 5.0], [84.0, 13.0, 2.0, 7.0], [41.0, 26.0, 1.1, 4.0], [136.0, 6.0, 4.0, 4.0]]
const LOOSE_X := -84.0 ## Kopmayan ipin yeri: alp ile ananın arası

var _time := -1.0


func _ready() -> void:
	var unlit := CanvasItemMaterial.new()
	unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unlit
	z_index = 5
	hide()


func total() -> float:
	var sum := 0.8
	for i in lines.size():
		sum += line_seconds(i)
	return sum


func line_seconds(index: int) -> float:
	return UI.read_time(lines[index], line_time)


func open(at: Vector2) -> void:
	global_position = at.round()
	_time = 0.0
	show()
	if sound != &"":
		AudioManager.play_at(sound, at)
	create_tween().tween_property(self, "modulate:a", 0.0, 1.6).set_delay(total() + 0.6)


func _process(delta: float) -> void:
	if _time < 0.0 or GameFeel.is_frozen():
		return
	_time += delta
	queue_redraw()
	if _time > total() + 2.4:
		_time = -1.0
		hide()


func _draw() -> void:
	if _time < 0.0:
		return
	match sign:
		Sign.LEAVES: _draw_leaves()
		Sign.LIVES: _draw_lives()
		Sign.MOON: _draw_moon()
		Sign.TALLY: _draw_tally()
		Sign.CORDS: _draw_cords()


## Umay'ın kayınının altın yaprakları: yavaşça iner, yere değince kararır.
func _draw_leaves() -> void:
	for i in 26:
		var start := i * 0.21
		var age := _time - start
		if age <= 0.0:
			continue
		var fall := minf(age * (26.0 + fposmod(i * 7.3, 12.0)), 150.0)
		var x := (fposmod(i * 61.7, 1.0) if i == 0 else fposmod(i * 0.618, 1.0)) * 260.0 - 130.0
		x += sin(age * 1.7 + i) * 9.0 * (1.0 if fall < 150.0 else 0.0)
		var landed := clampf((age - 150.0 / (26.0 + fposmod(i * 7.3, 12.0))) / 1.2, 0.0, 1.0)
		var color := tone.lerp(Color(0.16, 0.09, 0.08), landed)
		color.a = minf(age * 2.0, 1.0)
		var at := Vector2(x, -150.0 + fall).round()
		var flip := sin(age * 4.0 + i * 2.0) if landed == 0.0 else 0.2
		var wide := 2.0 + absf(flip) * 2.0 # Dönen yaprak: bir enli, bir kenardan
		draw_circle(at, 7.0, Color(color, 0.05 * (1.0 - landed) * color.a))
		draw_colored_polygon(PackedVector2Array([at + Vector2(-5, 1), at + Vector2(-1, -wide * 0.6), at + Vector2(4, -1),
				at + Vector2(1, wide * 0.6 + 0.5)]), color)
		draw_line(at + Vector2(-5, 1), at + Vector2(3, -1), color.darkened(0.45), 1.0)
		draw_rect(Rect2(at + Vector2(-7, 1), Vector2(2, 1)), color.darkened(0.45))


## Çaldığı canlar: yerden kalkar, dolanarak yükselir; sonuncusu alp'in hizasında bekler, sonra o da gider.
func _draw_lives() -> void:
	for i in 24:
		var last := i == 23
		var age := _time - 0.3 - i * 0.12
		if age <= 0.0:
			continue
		var rise := age * (24.0 + fposmod(i * 5.1, 16.0))
		if last:
			rise = minf(age * 16.0, 44.0) + maxf(age - 5.2, 0.0) * 60.0
		var spin := age * (1.1 + fposmod(i * 0.37, 0.7)) + i * 1.9
		var at := Vector2(sin(spin) * (14.0 + rise * 0.28) + (fposmod(i * 0.618, 1.0) - 0.5) * 90.0, -8.0 - rise)
		var alpha := minf(age * 1.6, 1.0) * (1.0 if last else clampf(1.8 - rise / 110.0, 0.0, 1.0))
		var big := 1.5 if last else 1.0
		for step in 6:
			var back := spin - step * 0.09
			var trail := Vector2(sin(back) * (14.0 + rise * 0.28) + (fposmod(i * 0.618, 1.0) - 0.5) * 90.0, at.y + step * 3.0)
			draw_rect(Rect2(trail.round(), Vector2.ONE), Color(tone, alpha * (0.5 - step * 0.08)))
		draw_circle(at, 9.0 * big, Color(tone, 0.10 * alpha))
		draw_circle(at, 5.0 * big, Color(tone, 0.26 * alpha))
		draw_circle(at, 2.0 * big, Color(tone.lightened(0.6), alpha))


## Kusulan ay yerine döner: ışığı yere iner, topraktan kara kökler kabarır.
func _draw_moon() -> void:
	var open := smoothstep(0.0, 2.2, _time)
	for step in 5: # Kademeli kenar: ışık huzmesi keskin durmaz
		var half := (78.0 - step * 13.0) * open
		draw_colored_polygon(PackedVector2Array([Vector2(-half * 0.45 - 46.0, -270), Vector2(half * 0.45 - 46.0, -270),
				Vector2(half, 0), Vector2(-half, 0)]), Color(tone, 0.07))
	draw_rect(Rect2(-78.0 * open, -1, 156.0 * open, 1), Color(tone, 0.8 * open))
	var grow := smoothstep(1.2, 4.2, _time)
	for root: Array in ROOTS: # Topraktan kabaran kara kökler; içlerindeki kızıllık ortaya, sonra aşağı çekilir
		var side: float = signf(root[0])
		var reach: float = absf(root[0])
		var last := Vector2(side * 2.0, 3.0)
		for i in range(1, 31):
			var share := i / 30.0
			if share > grow:
				break
			var knot := sin(i * 2.7 + reach) * 2.2 + sin(i * 0.9 + reach * 0.3) * 2.4 # Boğumlu, eğri büğrü
			var hump: float = absf(sin(share * PI * root[2])) * root[1] * (1.0 - share * 0.4)
			var next := Vector2(side * (2.0 + share * reach), minf(4.0 - hump + knot * (1.0 - share * 0.5), 5.0)).round()
			var wide := lerpf(root[3], 1.0, share)
			draw_line(last, next, Color(0.03, 0.015, 0.04), wide + 2.0)
			draw_line(last, next, Color(0.17, 0.09, 0.12), wide)
			draw_line(last + Vector2(0, -wide * 0.35), next + Vector2(0, -wide * 0.35), Color(0.32, 0.22, 0.27), 1.0)
			var pulse := maxf(sin(_time * 3.4 + share * 8.0 + reach), 0.0)
			draw_line(last, next, Color(0.95, 0.2, 0.22, pulse * pulse * 0.9), maxf(wide * 0.3, 1.0))
			if i % 7 == 3: # Yan filiz
				var sprig := next + Vector2(side * (5.0 + knot), -5.0 - absf(knot))
				draw_line(next, sprig, Color(0.03, 0.015, 0.04), 3.0)
				draw_line(next, sprig, Color(0.2, 0.11, 0.14), 1.0)
			last = next
	var pull := 0.5 + 0.5 * sin(_time * 3.4 - 1.0)
	draw_circle(Vector2(0, 2), 7.0, Color(0.03, 0.015, 0.04, grow))
	draw_circle(Vector2(0, 2), 4.0, Color(0.95, 0.2, 0.22, 0.75 * pull * grow))
	for i in 12:
		var life := fposmod(_time * 0.16 + i * 0.29, 1.0)
		draw_rect(Rect2(Vector2(sin(i * 3.3) * 60.0, -life * 150.0).round(), Vector2.ONE), Color(tone.lightened(0.4), sin(life * PI) * open))


## Taşa çentik: her gün iki. İkişer ikişer tutuşur, son çift yarım kalır.
func _draw_tally() -> void:
	for i in 36:
		var pair := i / 2
		var age := _time - 0.5 - pair * 0.2
		if age <= 0.0:
			continue
		var column := pair % 9
		var row := pair / 9
		var at := Vector2(-116.0 + column * 28.0 + (i % 2) * 7.0 + sin(pair * 2.7) * 2.0, -112.0 + row * 34.0 + sin(pair * 1.9) * 2.0).round()
		var hot := clampf(1.0 - age / 1.6, 0.0, 1.0)
		var alive := 0.6 + 0.15 * sin(_time * 2.0 + pair)
		var last := i == 35
		var color := Color(0.62, 0.17, 0.1).lerp(Color(1.0, 0.82, 0.5), hot)
		var tall := (20.0 if not last else 20.0 * clampf((_time - 5.0) * 0.4, 0.0, 0.5)) * minf(age * 5.0, 1.0)
		draw_line(at + Vector2(1, 1), at + Vector2(3, tall + 1.0), Color(0, 0, 0, 0.6), 4.0)
		draw_line(at, at + Vector2(2, tall), Color(color, alive + hot * 0.4), 2.0)
		draw_circle(at + Vector2(1, tall * 0.5), 9.0, Color(color, 0.10 * hot))


## Kara ipler çözülür: kopan parçalar külden gök rengine döner, yuvanın üstünde söner.
func _draw_cords() -> void:
	for cord in 2:
		var side := -1.0 if cord == 0 else 1.0
		for i in 34:
			var share := i / 33.0
			var age := _time - 0.4 - (1.0 - share) * 1.8
			var rest := Vector2(side * lerpf(14.0, 220.0, share), -46.0 + 40.0 * 4.0 * share * (1.0 - share) * 0.5 + share * 26.0)
			if age <= 0.0:
				draw_circle(rest, 4.0, Color(0.05, 0.02, 0.08))
				draw_circle(rest, 2.0, Color(0.62, 0.3, 0.95))
				continue
			var drift := rest + Vector2(sin(age * 1.4 + i) * 10.0, -age * (14.0 + fposmod(i * 3.7, 14.0)))
			var fade := clampf(1.0 - age / 4.6, 0.0, 1.0)
			var color := Color(0.62, 0.3, 0.95).lerp(tone, clampf(age / 1.4, 0.0, 1.0))
			draw_circle(drift, 7.0, Color(color, 0.2 * fade))
			draw_rect(Rect2(drift.round(), Vector2(3, 3) if i % 3 == 0 else Vector2(2, 2)), Color(color, fade))
	# Kopmayan uç: yuvadan aşağı, köke iner; ışıltısı aşağı çekilir.
	var shown := smoothstep(2.6, 4.2, _time)
	var before := Vector2(LOOSE_X, -40.0)
	for i in range(1, 33):
		var next := Vector2(LOOSE_X + sin(i * 0.5 + _time * 1.3) * 4.0 * (1.0 - i / 32.0), -40.0 + i * 2.4)
		draw_line(before, next, Color(0.05, 0.02, 0.08, shown), 5.0)
		var pulse := maxf(sin(_time * 5.0 - i * 0.55), 0.0)
		draw_line(before, next, Color(0.45, 0.2, 0.75).lerp(Color(0.95, 0.75, 1.0), pulse * pulse) * Color(1, 1, 1, shown), 2.0)
		before = next
