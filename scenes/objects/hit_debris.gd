class_name HitDebris
extends Node2D
## Bölümdeki bütün uçuşanlar tek yerde: kan damlası, kıvılcım, toz, kül ve oyuncuya akan Kut.
## Damlalar yere değince iz bırakır. Sayıları sınırlıdır; düğüm açıp kapatmaz. GameFeel oluşturur.

enum Kind { DROP, SPARK, DUST, ASH, KUT, SHARD }

const PUFF_SIZES := 11 ## Tozun piksel piksel büyüdüğü boylar
const HALO := preload("res://assets/sprites/light.png")

@export var max_bits := 220
@export var max_stains := 90
@export var max_rays := 48 ## Bir karede yere değmeyi denetleyen en çok damla
@export var stain_time := 14.0 ## İzin kalma süresi, sn
@export var stain_fade := 4.0
@export var gravity := 420.0
@export var frozen_rate := 0.15 ## Hit-stop sırasında uçuşanların hızı
@export var kut_wait := 0.35 ## Kut oyuncuya yönelmeden önce havada asılı kalır, sn
@export var kut_speed := 420.0
@export_flags_2d_physics var ground_mask := 1

class Bit:
	var kind := Kind.DROP
	var at := Vector2.ZERO
	var speed := Vector2.ZERO
	var color := Color.WHITE
	var size := 1.0
	var age := 0.0
	var life := 0.5

class Stain:
	var at := Vector2.ZERO
	var color := Color.WHITE
	var width := 2
	var drip := 0
	var left := 0.0

var bits: Array[Bit] = []
var stains: Array[Stain] = []
var collector: Node2D ## Kut'un aktığı oyuncu

var _glow := Node2D.new() ## Kendi parlayanlar: kıvılcım, kül, Kut
var _ground := Node2D.new() ## Yerdeki izler; seyrek çizilir
var _puffs: Array[Texture2D] = []
var _query := PhysicsRayQueryParameters2D.new()
var _stain_clock := 0.0


func _ready() -> void:
	z_index = 5
	_glow.z_index = 4 # Karanlık arenanın üstünde kalsın
	var shine := CanvasItemMaterial.new()
	shine.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_glow.material = shine
	_glow.draw.connect(_draw_glow)
	_ground.z_index = -4
	_ground.draw.connect(_draw_stains)
	add_child(_glow)
	add_child(_ground)
	for size in PUFF_SIZES:
		_puffs.append(_make_puff(size + 1))
	_query.collision_mask = ground_mask


func _physics_process(delta: float) -> void:
	_age_stains(delta)
	if bits.is_empty():
		return
	var step := delta * (frozen_rate if GameFeel.is_frozen() else 1.0)
	var rays := max_rays
	for i in range(bits.size() - 1, -1, -1):
		var bit := bits[i]
		bit.age += step
		if bit.age >= bit.life or not _move(bit, step, rays > 0):
			bits[i] = bits[-1]
			bits.pop_back()
		rays -= int(bit.kind == Kind.DROP)
	queue_redraw()
	_glow.queue_redraw()


## Darbe yönüne savrulan damlalar. `power` büyüdükçe uzağa ve geniş açıyla gider.
func spray(at: Vector2, direction: int, color: Color, amount: int, power: float) -> void:
	for i in amount:
		# Az sayıda iri ve hızlı, çok sayıda ufak damla
		var pace := pow(randf(), 1.6)
		var angle := randf_range(-0.75, 0.3) - 0.15
		var bit := _add(Kind.DROP, at + Vector2(randf_range(-3, 3), randf_range(-6, 6)), color)
		if bit == null:
			return
		bit.speed = Vector2(cos(angle) * direction, sin(angle)) * lerpf(40.0, 230.0, pace) * power
		bit.size = 2.0 if randf() < 0.35 else 1.0
		bit.color = color.lerp(color.darkened(0.45), randf())
		bit.life = 1.6


## Kırılan nesnenin parçaları: savrulur, yerde seker, bir süre kalıp söner.
func shards(at: Vector2, direction: int, colors: Array[Color], amount: int, power := 1.0) -> void:
	for i in amount:
		var bit := _add(Kind.SHARD, at + Vector2(randf_range(-8, 8), randf_range(-6, 4)), colors.pick_random())
		if bit == null:
			return
		bit.speed = Vector2(direction * randf_range(-20.0, 120.0), randf_range(-170.0, -30.0)) * power
		bit.size = [2.0, 3.0, 3.0, 4.0].pick_random() * sqrt(power)
		bit.life = randf_range(2.0, 3.5)


func sparks(at: Vector2, direction: int, color: Color, amount: int) -> void:
	for i in amount:
		var bit := _add(Kind.SPARK, at, color)
		if bit == null:
			return
		var angle := randf_range(-1.35, 0.7)
		bit.speed = Vector2(cos(angle) * direction, sin(angle)) * randf_range(90.0, 330.0)
		bit.life = randf_range(0.14, 0.42)


func dust(at: Vector2, direction: int, color: Color, amount: int, power := 1.0, big := 1.0) -> void:
	for i in amount:
		var bit := _add(Kind.DUST, at + Vector2(randf_range(-4, 4) * pow(big, 1.8), randf_range(-3, 0) * big), color)
		if bit == null:
			return
		bit.speed = Vector2(direction * randf_range(12.0, 70.0), randf_range(-26.0, -4.0)) * power
		bit.size = randf_range(1.2, 3.2) * big
		bit.life = randf_range(0.3, 0.65) * sqrt(big)


## Dağılan bedenden yükselen köz.
func ash(area: Rect2, color: Color, amount: int) -> void:
	for i in amount:
		var bit := _add(Kind.ASH, area.position + area.size * Vector2(randf(), randf()), color)
		if bit == null:
			return
		bit.speed = Vector2(randf_range(-14.0, 14.0), randf_range(-46.0, -14.0))
		bit.size = 2.0 if randf() < 0.2 else 1.0
		bit.life = randf_range(0.5, 1.2)


func release_kut(at: Vector2, color: Color, amount: int) -> void:
	for i in amount:
		var bit := _add(Kind.KUT, at + Vector2(randf_range(-5, 5), randf_range(-9, 9)), color)
		if bit == null:
			return
		bit.speed = Vector2.from_angle(randf() * TAU) * randf_range(30.0, 95.0) + Vector2(0, -35)
		bit.age = -randf() * 0.18
		bit.size = 2.0 if i % 3 == 0 else 1.0
		bit.life = 2.4


func clear() -> void:
	bits.clear()
	stains.clear()
	for canvas: CanvasItem in [self, _glow, _ground]:
		canvas.queue_redraw()


func _add(kind: Kind, at: Vector2, color: Color) -> Bit:
	if bits.size() >= max_bits:
		return null
	var bit := Bit.new()
	bit.kind = kind
	bit.at = at
	bit.color = color
	bits.append(bit)
	return bit


## false dönerse parça biter.
func _move(bit: Bit, delta: float, may_land: bool) -> bool:
	match bit.kind:
		Kind.DROP:
			bit.speed.y += gravity * delta
			var next := bit.at + bit.speed * delta
			if may_land and _land(bit, next):
				return false
			bit.at = next
		Kind.SHARD:
			if bit.speed == Vector2.ZERO:
				return true
			bit.speed.y += gravity * 1.3 * delta
			var next := bit.at + bit.speed * delta
			_query.from = bit.at
			_query.to = next
			var hit := get_world_2d().direct_space_state.intersect_ray(_query)
			if hit.is_empty():
				bit.at = next
			elif (hit.normal as Vector2).y < -0.5 and absf(bit.speed.y) < 70.0:
				bit.at = (hit.position as Vector2) + Vector2(0, -1)
				bit.speed = Vector2.ZERO
			else:
				bit.speed = bit.speed.bounce(hit.normal) * Vector2(0.55, 0.35)
		Kind.SPARK:
			bit.speed.y += gravity * 0.6 * delta
			bit.speed *= 1.0 - 2.2 * delta
			bit.at += bit.speed * delta
		Kind.DUST:
			bit.speed *= 1.0 - 4.5 * delta
			bit.at += bit.speed * delta
		Kind.ASH:
			bit.speed.x += sin(bit.age * 9.0 + bit.life * 40.0) * 60.0 * delta
			bit.at += bit.speed * delta
		Kind.KUT:
			return _fly_to_collector(bit, delta)
	return true


func _land(bit: Bit, next: Vector2) -> bool:
	_query.from = bit.at
	_query.to = next
	var hit := get_world_2d().direct_space_state.intersect_ray(_query)
	if hit.is_empty():
		return false
	var stain := Stain.new()
	stain.at = (hit.position as Vector2).round()
	stain.color = bit.color.darkened(0.45)
	stain.left = stain_time * randf_range(0.75, 1.0)
	if (hit.normal as Vector2).y < -0.5:
		# Yolun derinliğine dağılır ki tek bir çizgiye dizilmesin.
		stain.at.y += randi_range(-4, 1)
		stain.width = int(bit.size) + randi_range(1, 2 + int(absf(bit.speed.x) * 0.02))
		stain.drip = randi_range(0, 1)
	else:
		stain.width = 1
		stain.drip = randi_range(2, 5)
	if stains.size() >= max_stains:
		stains.pop_front()
	stains.append(stain)
	_ground.queue_redraw()
	return true


func _fly_to_collector(bit: Bit, delta: float) -> bool:
	if not is_instance_valid(collector):
		return false
	if bit.age < kut_wait:
		bit.speed *= 1.0 - 4.0 * delta
	else:
		var goal := collector.global_position + Vector2(0, -24)
		var pull := (bit.age - kut_wait) * 4.0
		bit.speed = bit.speed.lerp(bit.at.direction_to(goal) * kut_speed * minf(0.35 + pull, 1.0), minf(delta * (5.0 + pull * 10.0), 1.0))
		if bit.at.distance_to(goal) < maxf(9.0, bit.speed.length() * delta):
			GameFeel.kut_arrived(collector)
			return false
	bit.at += bit.speed * delta
	return true


func _age_stains(delta: float) -> void:
	if stains.is_empty():
		return
	for i in range(stains.size() - 1, -1, -1):
		stains[i].left -= delta
		if stains[i].left <= 0.0:
			stains.remove_at(i)
	_stain_clock -= delta
	if _stain_clock <= 0.0:
		_stain_clock = 0.2 # Yavaş solduğu için her karede çizilmez.
		_ground.queue_redraw()


func _draw() -> void:
	for bit in bits:
		var left := 1.0 - maxf(bit.age, 0.0) / bit.life
		match bit.kind:
			Kind.DROP:
				# Hızlı damla uçuş yönünde uzar.
				var tail := (bit.at - bit.speed * 0.018).floor()
				if bit.speed.length_squared() > 8000.0:
					draw_line(tail, bit.at.floor(), bit.color.darkened(0.2), bit.size)
				draw_rect(Rect2(bit.at.floor(), Vector2.ONE * bit.size), bit.color)
			Kind.SHARD:
				var tone := Color(bit.color, minf(left * 4.0, 1.0))
				var at := (bit.at - Vector2(bit.size * 0.5, bit.size - 1.0)).floor()
				draw_rect(Rect2(at, Vector2(bit.size, maxf(bit.size - 1.0, 1.0))), tone)
				draw_rect(Rect2(at + Vector2(0, bit.size - 2.0), Vector2(bit.size, 1)), tone.darkened(0.45))
			Kind.DUST:
				var size := clampi(int(bit.size * (0.6 + 1.2 * (1.0 - left))), 0, PUFF_SIZES - 1)
				var puff := _puffs[size]
				draw_texture(puff, (bit.at - puff.get_size() * 0.5).floor(), Color(bit.color, bit.color.a * left * 0.6))


func _draw_glow() -> void:
	for bit in bits:
		var left := 1.0 - maxf(bit.age, 0.0) / bit.life
		match bit.kind:
			Kind.SPARK:
				var hot := bit.color.lerp(Color(1.0, 0.98, 0.9), left)
				_glow.draw_line(bit.at.floor(), (bit.at - bit.speed * 0.022).floor(), Color(hot, minf(left * 2.0, 1.0)), 1.0)
			Kind.ASH:
				var tone := bit.color.lerp(bit.color.darkened(0.7), 1.0 - left)
				_glow.draw_rect(Rect2(bit.at.floor(), Vector2.ONE * bit.size), Color(tone, minf(left * 2.0, 1.0)))
			Kind.KUT:
				if bit.age < 0.0:
					continue
				var halo := Vector2.ONE * (9.0 + bit.size * 3.0)
				_glow.draw_texture_rect(HALO, Rect2(bit.at - halo * 0.5, halo), false, Color(bit.color, 0.5))
				if bit.age > kut_wait:
					_glow.draw_line(bit.at.floor(), (bit.at - bit.speed * 0.03).floor(), Color(bit.color, 0.6), 1.0)
				_glow.draw_rect(Rect2((bit.at - Vector2.ONE * bit.size * 0.5).floor(), Vector2.ONE * bit.size), bit.color.lightened(0.6))


func _draw_stains() -> void:
	for stain in stains:
		var color := Color(stain.color, 0.8 * minf(stain.left / stain_fade, 1.0))
		_ground.draw_rect(Rect2(stain.at - Vector2(stain.width / 2, 0), Vector2(stain.width, 1)), color)
		if stain.width > 3:
			_ground.draw_rect(Rect2(stain.at + Vector2(1 - stain.width / 2, 1), Vector2(stain.width - 2, 1)), color)
		elif stain.drip > 0:
			_ground.draw_rect(Rect2(stain.at + Vector2(0, 1), Vector2(1, stain.drip)), Color(color, color.a * 0.8))


func _make_puff(radius: int) -> Texture2D:
	var side := radius * 2 + 1
	var image := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	for y in side:
		for x in side:
			var far := Vector2(x - radius, y - radius).length() / (radius + 0.3)
			if far <= 1.0:
				# Altı dolgun, üstü seyrek: hacimli dursun.
				image.set_pixel(x, y, Color(1, 1, 1, 0.85 if y > x * 0.4 + radius * 0.6 else 0.5))
	return ImageTexture.create_from_image(image)
