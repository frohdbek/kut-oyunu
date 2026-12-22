class_name KutPull
extends Node2D
## Erlik'in alp'in kutunu çekişi (form 3'e geçiş). Otağ kararır, Erlik'in ardında kızıl bir çark açılır, yerden
## ölülerin solukları kalkıp avucuna akar; kut her kalp atışında biraz daha sökülür, bağ incelip akkor kesilir ama
## kopmaz. `release()` ile lastik gibi bedene döner; geri fırlayışın dalgası bütün otağı yıkar.

@export var cord := Color(0.12, 0.45, 1.0)
@export var strained := Color(0.5, 0.85, 1.0)
@export var pull_color := Color(1.0, 0.3, 0.15)
@export var snap_time := 0.13
@export var wave_time := 0.75 ## Geri fırlayışın dalgası
@export var beats := 6 ## Kut kaç atışta sökülür

const HAND := Vector2(40, -98) ## Erlik'in uzanan eli, form 1 ölçeğinde
const MARKS := ["|", "/\\", "Y", ">", "X", "<"] # Çarktaki işaretler çizgiyle kurulur

var _cord := Color.WHITE ## Bağın bölüm ışığından arınmış rengi
var _player: Player
var _boss: Node2D
var _duration := 1.0
var _elapsed := 0.0
var _back := -1.0
var _far := 0.0
var _beat := 0
var _pulses: Array[float] = []
var _trail: Array[Vector2] = []
var _ground := 0.0
var _sprite := AnimatedSprite2D.new()
var _veil := Node2D.new() ## Karaltı ve çark: karakterlerin gerisinde


func begin(player: Player, boss: Node2D, duration: float) -> void:
	_player = player
	_boss = boss
	_duration = duration
	_cord = GameFeel.unlit_color(cord)
	strained = GameFeel.unlit_color(strained)
	_ground = to_local(boss.global_position).y
	z_index = 5
	var unlit := CanvasItemMaterial.new()
	unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unlit
	_veil.material = unlit
	_veil.z_as_relative = false
	_veil.z_index = -1
	_veil.draw.connect(_draw_veil)
	add_child(_veil)
	_sprite.sprite_frames = player.spirit.sprite.sprite_frames
	_sprite.offset = player.spirit.sprite.offset
	_sprite.centered = player.spirit.sprite.centered
	add_child(_sprite)
	_sprite.modulate = GameFeel.unlit_color(Color(0.3, 0.6, 1.0))
	_sprite.play(&"Fly")
	AudioManager.play(&"kut_stretch")


func release() -> void:
	_back = 0.0
	_far = _ratio()
	_pulses.clear()


func _physics_process(delta: float) -> void:
	_elapsed += delta
	if _back >= 0.0:
		_back += delta
		_sprite.visible = _back < snap_time
		if _back >= snap_time + wave_time:
			queue_free()
			return
	else:
		var beat := int(_strain() * beats)
		if beat > _beat: # Kalp atışı: her biri daha sert
			_beat = beat
			_pulses.append(0.0)
			AudioManager.play(&"intro_drum")
			GameFeel.shake(1.5 + 3.5 * _strain())
			GameFeel.punch_zoom(0.02 + 0.03 * _strain())
			GameFeel.rumble(Vector2(0.3, 0.5) * _strain(), 0.15)
		elif _strain() > 0.75:
			GameFeel.shake(2.0 * _strain())
	for i in range(_pulses.size() - 1, -1, -1):
		_pulses[i] += delta * 1.5
		if _pulses[i] >= 1.0:
			_pulses.remove_at(i)
	_trail.push_front(_sprite.position)
	if _trail.size() > 14:
		_trail.pop_back()
	queue_redraw()
	_veil.queue_redraw()


func _strain() -> float:
	return clampf(_elapsed / _duration, 0.0, 1.0)


## Kutun göğüsten ele uzaklığı: her atışta bir hamle sökülür, atış arasında bağ onu biraz geri alır.
func _ratio() -> float:
	if _back >= 0.0:
		return _far * maxf(1.0 - _back / snap_time, 0.0)
	var step := _strain() * beats
	var within := step - floorf(step)
	var jump := ease(minf(within * 3.0, 1.0), 0.3) - smoothstep(0.35, 1.0, within) * 0.35
	return 0.84 * ease(clampf((floorf(step) + jump) / beats, 0.0, 1.0), 0.6)


func _hand() -> Vector2:
	return to_local(_boss.global_position + Vector2(_boss.facing * HAND.x, HAND.y))


func _fade() -> float:
	if _back >= 0.0:
		return clampf(1.0 - _back / (snap_time + wave_time), 0.0, 1.0)
	return smoothstep(0.0, 0.16, _strain())


## Otağın karası, Erlik'in ardındaki çark ve ışınları.
func _draw_veil() -> void:
	var fade := _fade()
	_veil.draw_rect(Rect2(to_local(_boss.global_position) + Vector2(-900, -500), Vector2(1800, 800)), Color(0.03, 0.0, 0.02, 0.8 * fade))
	var center := to_local(_boss.global_position + Vector2(0, -104))
	var grow := ease(_strain(), 0.35)
	var beat_push := _pulses[-1] if not _pulses.is_empty() else 1.0
	var radius := 30.0 + 74.0 * grow + (1.0 - beat_push) * 7.0
	var tone := Color(pull_color, fade * 0.85)
	if GameFeel.effects_level() > 0:
		for i in 14: # Işınlar
			var angle := i * TAU / 14.0 + _elapsed * 0.12
			var wide := 0.05 + 0.025 * sin(_elapsed * 2.0 + i * 1.7)
			_veil.draw_colored_polygon(PackedVector2Array([center, center + Vector2.from_angle(angle - wide) * radius * 3.2, center + Vector2.from_angle(angle + wide) * radius * 3.2]),
					Color(pull_color, 0.09 * fade))
	for ring: Array in [[1.0, 2.5], [0.84, 1.0], [0.5, 1.5]]:
		_veil.draw_arc(center, radius * ring[0], 0.0, TAU, 56, tone, ring[1])
	for i in 12: # Çarkın işaretleri
		var angle := i * TAU / 12.0 - _elapsed * 0.5
		var at := center + Vector2.from_angle(angle) * radius * 0.92
		_veil.draw_set_transform(at, angle + PI * 0.5, Vector2.ONE)
		for stroke: Array in _strokes(i % MARKS.size()):
			_veil.draw_line(stroke[0], stroke[1], Color(1.0, 0.75, 0.4, fade), 1.2)
	for i in 6: # Karşıt dönen iç dişler
		var angle := i * TAU / 6.0 + _elapsed * 0.9
		_veil.draw_set_transform(Vector2.ZERO)
		_veil.draw_line(center + Vector2.from_angle(angle) * radius * 0.5, center + Vector2.from_angle(angle + 0.45) * radius * 0.84, tone, 1.4)
	_veil.draw_set_transform(Vector2.ZERO)


func _strokes(kind: int) -> Array:
	match kind:
		0: return [[Vector2(0, -4), Vector2(0, 4)]]
		1: return [[Vector2(-3, 4), Vector2(0, -4)], [Vector2(0, -4), Vector2(3, 4)]]
		2: return [[Vector2(0, 4), Vector2(0, 0)], [Vector2(0, 0), Vector2(-3, -4)], [Vector2(0, 0), Vector2(3, -4)]]
		3: return [[Vector2(-2, -4), Vector2(3, 0)], [Vector2(3, 0), Vector2(-2, 4)]]
		4: return [[Vector2(-3, -4), Vector2(3, 4)], [Vector2(3, -4), Vector2(-3, 4)]]
	return [[Vector2(-1.5, -4), Vector2(-1.5, 4)], [Vector2(-1.5, -1), Vector2(3, -4)]]


func _draw() -> void:
	var start := to_local(_player.spirit.home())
	var hand := _hand()
	var strain := _strain()
	var tremble := 0.0 if _back >= 0.0 else strain * strain * 3.4
	var at := start.lerp(hand, _ratio()) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * tremble
	_sprite.position = at + Vector2(0, 14)
	_sprite.flip_h = _boss.global_position.x < _player.global_position.x
	_sprite.scale = Vector2.ONE * (1.0 + 0.25 * strain)
	if _back >= 0.0:
		_draw_wave(start)
		if _back >= snap_time:
			return
	_draw_souls(hand)
	for pulse in _pulses: # Göğüsten yayılan atış
		draw_arc(start, 8.0 + pulse * 46.0, 0.0, TAU, 32, Color(_cord, (1.0 - pulse) * 0.8), 2.0)
	for i in _trail.size(): # Kutun ardında kalan izi
		draw_circle(_trail[i] - Vector2(0, 14), 7.0 * (1.0 - i / 14.0), Color(_cord, 0.16 * (1.0 - i / 14.0)))
	for glow in 3:
		draw_circle(at, 9.0 + glow * 7.0 + sin(_elapsed * 9.0) * 1.5, Color(_cord.lerp(strained, strain), 0.16 - glow * 0.045))
	var side := (at - start).normalized().orthogonal()
	var color := _cord.lerp(strained, strain)
	# Bağ: gevşekken kalın ve dalgalı, gerildikçe düz, ince, akkor
	for strand in 5:
		var last := start
		for i in range(1, 29):
			var t := i / 28.0
			var sway := sin(t * 11.0 + strand * 1.7 - _elapsed * 14.0) * sin(t * PI) * (lerpf(10.0, 1.4, strain) + tremble)
			var point := start.lerp(at, t) + side * sway
			draw_line(last, point, Color(color, 0.95 - strand * 0.17), lerpf(3.0, 1.6, strain) if strand == 0 else 1.0)
			last = point
	for i in 5: # Bağ boyunca bedene geri akan ışık: kopmamak için direniyor
		var t := 1.0 - fposmod(_elapsed * 1.3 + i * 0.2, 1.0)
		draw_circle(start.lerp(at, t), 2.4, Color(1.0, 1.0, 1.0, 0.9))
	if _back < 0.0: # Avuçtaki kızıl burgaç
		for i in 10:
			var t := fposmod(_elapsed * 1.6 + i * 0.1, 1.0)
			var swirl := Vector2.from_angle(i * 2.4 + t * 5.0) * (1.0 - t) * 26.0
			draw_circle(hand + swirl, 2.4 * (1.0 - t) + 0.6, Color(pull_color, t))
			draw_circle(at.lerp(hand, t), 2.0 * (1.0 - t) + 0.6, Color(pull_color, 0.7))
		for i in 3:
			draw_arc(hand, 8.0 + i * 5.0 + sin(_elapsed * 20.0 + i) * 1.5, _elapsed * (4.0 - i), _elapsed * (4.0 - i) + 4.4, 18, Color(pull_color, 0.9 - i * 0.25), 2.0)


## Yerden kalkıp Erlik'in avucuna akan soluklar.
func _draw_souls(hand: Vector2) -> void:
	if GameFeel.effects_level() == 0 or _back >= 0.0:
		return
	for i in 26:
		var t := fposmod(_elapsed * (0.32 + i % 4 * 0.05) + i * 0.618, 1.0)
		var from := Vector2(hand.x + (fposmod(i * 71.0, 520.0) - 260.0), _ground)
		var lift := from + Vector2(sin(_elapsed * 2.0 + i) * 5.0, -70.0)
		var point := from.lerp(lift, t).lerp(lift.lerp(hand, t), t)
		var before := from.lerp(lift, t - 0.05).lerp(lift.lerp(hand, t - 0.05), t - 0.05)
		var alpha := sin(t * PI) * 0.7 * _fade()
		draw_line(before, point, Color(0.85, 0.75, 0.9, alpha * 0.6), 1.4)
		draw_circle(point, 1.8, Color(1.0, 0.85, 0.85, alpha))


## Geri fırlayış: gök renkli çember ve bedenden saçılan ışınlar.
func _draw_wave(start: Vector2) -> void:
	var t := clampf((_back - snap_time) / wave_time, 0.0, 1.0)
	if t <= 0.0:
		return
	var out := ease(t, 0.35)
	for i in 3:
		draw_arc(start, 12.0 + out * (260.0 - i * 46.0), 0.0, TAU, 64, Color(_cord, (1.0 - t) * (0.9 - i * 0.25)), 5.0 - i * 1.5)
	for i in 16:
		var way := Vector2.from_angle(i * TAU / 16.0 + 0.2)
		draw_line(start + way * out * 90.0, start + way * (out * 90.0 + 46.0 * (1.0 - t)), Color(1.0, 1.0, 1.0, 1.0 - t), 2.0)
