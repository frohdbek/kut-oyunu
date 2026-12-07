class_name CharacterVisual
extends Node2D
## Karakter görsellerinin ortak tabanı: yön, renk, vurulma parlaması ve vuruş hilali.
## Karakterin kendisini türeyen sınıf çizer (SpriteVisual).

const SLASH_STEPS := 10
const SLASH_ANGLE := 1.45

@export var slash_color := Color(0.87, 0.83, 0.73, 0.75)
@export_range(1, 4) var slash_marks := 1 ## Hilal sayısı; pençede birden çok ince iz
@export var telegraph_tint := Color.WHITE ## Saldırı hazırlığında karaktere binen renk
@export var stunned_tint := Color(1.9, 1.6, 0.8)
@export var ripped_tint := Color(0.75, 1.05, 1.6) ## Kutu koparılmış düşman
@export var slash_fade_time := 0.1 ## Vuruş bitince hilalin sönme süresi, sn
@export var jolt_distances: Array[float] = [2.0, 4.0, 5.0] ## Vurulunca itilme, AttackData.Force sırasıyla, px
@export var jolt_recovery := 28.0 ## İtilmenin saniyede toparlanan miktarı, px
@export var flash_time := 0.1

var tint := Color.WHITE
var visibility := 1.0 ## Karanlık arenada ışık dışında kalan karakter görünmez olur

var _flash_left := 0.0
var _telegraph := 0.0
var _slash: AttackData
var _slash_sweep := 0.0 ## Hilalin çizilen oranı
var _slash_left := 0.0
var _jolt := 0.0


func _process(delta: float) -> void:
	_update_jolt(delta)
	_fade_slash(delta)
	_flash_left -= delta
	if _flash_left > 0.0:
		# Vurulan düşman karanlıkta bile bir an belirir.
		modulate = Color(4, 4, 4, tint.a * maxf(visibility, 0.6))
	else:
		modulate = tint * Color.WHITE.lerp(telegraph_tint, _telegraph)
		modulate.a *= visibility


## Durum değişince çağrılır; animasyon adı durumun adıdır.
func play(animation: StringName) -> void:
	tint = stunned_tint if animation == &"Stunned" else Color.WHITE


func set_facing(direction: int) -> void:
	scale.x = direction


## forward_speed: baktığı yöndeki hız, px/sn. Geri geri yürürken eksidir.
func set_motion(_forward_speed: float) -> void:
	pass


func flash() -> void:
	_flash_left = flash_time


## Vurulan gövde darbe yönünde itilir, hit-stop sürerken titrer.
func jolt(direction: int, force: int) -> void:
	_jolt = direction * jolt_distances[force]


func show_attack(hitbox: Hitbox) -> void:
	_telegraph = hitbox.progress() if hitbox.phase == Hitbox.Phase.WINDUP else 0.0
	if hitbox.phase == Hitbox.Phase.ACTIVE and hitbox.attack.slash_arc and hitbox.attack.projectile == null:
		_slash = hitbox.attack
		# Hilal vuruşun ilk yarısında tamamlanır ki kılıç hızlı görünsün.
		_slash_sweep = minf(0.35 + hitbox.progress() * 1.6, 1.0)
		_slash_left = slash_fade_time
		queue_redraw()


func _draw() -> void:
	if _slash == null:
		return
	# Vuruş alanını kaplayan hilal; birden çok iz iç içe ve ince çizilir.
	var outer := Vector2(_slash.offset.x + _slash.size.x * 0.5, _slash.size.y * 0.5)
	var thickness := Vector2(0.65, 0.9) if slash_marks == 1 else Vector2(0.91, 0.96)
	for mark in slash_marks:
		_draw_crescent(Vector2(0, _slash.offset.y), outer * (1.0 - mark * 0.2), thickness)


func _update_jolt(delta: float) -> void:
	if GameFeel.is_frozen():
		_jolt = -_jolt
	else:
		_jolt = move_toward(_jolt, 0.0, jolt_recovery * delta)
	position.x = roundf(_jolt)


func _fade_slash(delta: float) -> void:
	if _slash == null or GameFeel.is_frozen():
		return
	_slash_left -= delta
	if _slash_left <= 0.0:
		_slash = null
	queue_redraw()


func _draw_crescent(center: Vector2, outer: Vector2, thickness: Vector2) -> void:
	var points := PackedVector2Array()
	var edge := PackedVector2Array()
	for i in SLASH_STEPS + 1:
		edge.append(center + _slash_direction(i) * outer)
	points.append_array(edge)
	# Kuyruk ince, uç kalın.
	for i in range(SLASH_STEPS - 1, 0, -1):
		points.append(center + _slash_direction(i) * outer * Vector2.ONE.lerp(thickness, float(i) / SLASH_STEPS))
	var alpha := clampf(_slash_left / slash_fade_time, 0.0, 1.0)
	draw_colored_polygon(points, Color(slash_color, slash_color.a * alpha))
	draw_polyline(edge, Color(slash_color.lightened(0.6), alpha), 1.0)


func _slash_direction(step: int) -> Vector2:
	var angle := lerpf(-SLASH_ANGLE, SLASH_ANGLE, float(step) / SLASH_STEPS * _slash_sweep)
	return Vector2.from_angle(-angle if _slash.slash_reverse else angle)
