extends Node2D
## Erlik'i kılıca kapatan kabuk. Form 2'de üstüne giydiği han kutu: gövdesinin ardında ışıyan bir gölge ve onu
## iki yandan saran zincir (arkadan geçen halkalar bedenin gerisinde kalır). Form 3'te yırtık göğsünden vuran kor.
## Kılıç işleyecekse (Erlik.is_vulnerable) söner, zincir kopup saçılır; seken vuruşta parlar.

const SILHOUETTE := preload("res://scenes/bosses/erlik/silhouette.gdshader")
const COILS := [ ## Zincir sarmalları: yükseklik, yarıçap, eğim, dönüş hızı, halka
	[-104.0, 46.0, 0.42, 0.7, 22], [-66.0, 54.0, -0.36, -0.55, 26], [-30.0, 48.0, 0.3, 0.6, 22]]

@export var han_color := Color(0.1, 0.34, 1.0)
@export var ember_color := Color(1.0, 0.42, 0.16)
@export var motes := 16

var _time := 0.0
var _shown := 0.0
var _ring := 0.0
var _sees_spirit := false
var _was_closed := false
var _shards: Array[Dictionary] = [] ## Kopan halkalar: {at, speed, turn, left}
var _halo := Node2D.new()
var _back := Node2D.new()

@onready var boss: ErlikHan = owner


func _ready() -> void:
	var paint := ShaderMaterial.new()
	paint.shader = SILHOUETTE
	_halo.material = paint
	for layer: Node2D in [_halo, _back]:
		layer.z_index = -3 # Bedenin gerisi
		add_child(layer)
	_halo.draw.connect(_draw_halo)
	_back.draw.connect(_draw_coils.bind(_back, false))


func color() -> Color:
	return han_color if boss.phase == 2 else ember_color


func ring() -> void:
	_ring = 1.0
	AudioManager.play_at(&"ring_glance", global_position)


## Ruh çıkınca kabuk daha açık görünür: sökülecek yer belli olur.
func show_spirit(active: bool) -> void:
	_sees_spirit = active


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	_ring = move_toward(_ring, 0.0, delta * 2.5)
	var closed := boss.phase > 1 and not boss.is_vulnerable() and not boss.is_dead() and not boss.is_shifting()
	if _was_closed and not closed and boss.phase == 2:
		_shatter()
	_was_closed = closed
	_shown = move_toward(_shown, 1.0 if closed else 0.0, delta * (2.2 if closed else 6.0))
	for shard in _shards.duplicate():
		shard.left -= delta
		shard.speed.y += 520.0 * delta
		shard.at += shard.speed * delta
		if shard.at.y > -2.0:
			shard.at.y = -2.0
			shard.speed *= Vector2(0.5, -0.4)
		if shard.left <= 0.0:
			_shards.erase(shard)
	visible = _shown > 0.0 or not _shards.is_empty()
	if visible:
		queue_redraw()
		_halo.queue_redraw()
		_back.queue_redraw()


func _strength() -> float:
	return _shown * (1.0 if _sees_spirit or _ring > 0.0 else 0.75)


## Ruh kutu sökünce zincir kopar, halkalar saçılıp yere düşer.
func _shatter() -> void:
	for coil: Array in COILS:
		for i in range(0, coil[4], 2):
			var turn := i * TAU / float(coil[4])
			_shards.append({at = _on_coil(coil, turn), speed = Vector2(cos(turn) * randf_range(90, 190), randf_range(-210, -60)),
					turn = randf() * TAU, left = randf_range(0.7, 1.3)})
	AudioManager.play_at(&"seal_untie", global_position)


func _on_coil(coil: Array, turn: float) -> Vector2:
	var at := Vector2(cos(turn) * coil[1], sin(turn) * coil[1] * 0.24)
	return at.rotated(coil[2]) + Vector2(0, coil[0] + sin(_time * 1.3 + coil[0]) * 2.0)


func _draw() -> void:
	var tone := GameFeel.unlit_color(color()) if boss.phase == 2 else color()
	if _ring > 0.0:
		for i in 2:
			draw_arc(Vector2(0, -70), 48.0 + (1.0 - _ring) * (30.0 + i * 16.0), 0.0, TAU, 40, Color(tone.lightened(0.4), _ring * (1.0 - i * 0.45)), 2.0)
	for shard in _shards:
		draw_arc(shard.at, 3.4, shard.turn, shard.turn + 4.6, 7, Color(tone, minf(shard.left * 2.0, 1.0)), 1.6)
	if boss.phase == 2:
		_draw_coils(self, true)
	elif _shown > 0.0: # Yırtık göğüsten yükselen köz
		for i in motes:
			var rise := fposmod(_time * (0.5 + i % 3 * 0.14) + i * 0.37, 1.0)
			var at := Vector2(sin(i * 2.4 + rise * 4.0) * (14.0 + i % 5 * 7.0), -14.0 - rise * 150.0)
			draw_circle(at, 2.4 * (1.0 - rise) + 0.5, Color(tone.lerp(Color(1.0, 0.85, 0.5), 1.0 - rise), _strength() * (1.0 - rise)))


## Sarmalın öndeki ya da arkadaki yarısı: bir yüzü görünen, bir yandan duran halkalar.
func _draw_coils(canvas: Node2D, front: bool) -> void:
	if boss.phase != 2 or _shown <= 0.0:
		return
	var tone := GameFeel.unlit_color(han_color)
	var light := GameFeel.unlit_color(han_color.lerp(Color(0.6, 0.9, 1.0), 0.6))
	var reach_out := lerpf(1.7, 1.0, ease(_shown, 0.3)) # Dışarıdan gelip sıkışır
	for coil: Array in COILS:
		for i: int in coil[4]:
			var turn: float = i * TAU / coil[4] + _time * coil[3]
			var depth := sin(turn)
			if (depth > 0.0) != front:
				continue
			var at := _on_coil(coil, turn) * Vector2(reach_out, 1.0)
			var along := (_on_coil(coil, turn + 0.05) - _on_coil(coil, turn - 0.05)).normalized()
			var shade := Color(tone if front else tone.darkened(0.45), _strength() * (0.95 if front else 0.6))
			if i % 2 == 0:
				canvas.draw_set_transform(at, along.angle(), Vector2(1.25, 0.8))
				canvas.draw_arc(Vector2.ZERO, 3.6, 0.0, TAU, 10, shade, 1.6)
				if front:
					canvas.draw_arc(Vector2.ZERO, 3.6, -2.4, -0.9, 4, Color(light, shade.a), 1.6)
				canvas.draw_set_transform(Vector2.ZERO)
			else:
				canvas.draw_line(at - along * 3.4, at + along * 3.4, shade, 2.0)
				if front:
					canvas.draw_line(at - along * 2.0 + Vector2(0, -0.6), at + along * 2.0 + Vector2(0, -0.6), Color(light, shade.a), 0.8)


## Bedenin ardındaki ışıyan gölge: form 2'de hanın kutu, form 3'te ocağın harı.
func _draw_halo() -> void:
	if _shown <= 0.0:
		return
	var sprite := boss.visual.sprite
	var image := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if image == null:
		return
	var tone := GameFeel.unlit_color(color()) if boss.phase == 2 else color()
	var layers := 1 if GameFeel.effects_level() == 0 else 3
	for i in layers:
		var grow := 1.05 + i * 0.055 + sin(_time * 2.2 + i) * 0.012
		var drift := Vector2(sin(_time * 1.5 + i * 1.9) * (1.5 + i * 1.5), 1.5 + i * 2.0)
		_halo.draw_set_transform(drift, 0.0, boss.visual.scale * grow)
		_halo.draw_texture(image, sprite.offset, Color(tone, _strength() * (0.55 - i * 0.15 + _ring * 0.3)))
	_halo.draw_set_transform(Vector2.ZERO)
