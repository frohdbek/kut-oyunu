class_name CharacterVisual
extends Node2D
## Karakter görsellerinin ortak tabanı: yön, durum rengi, vurulma tepkisi, silah izi ve saldırı uyarısı.
## Burada yalnızca değerler hesaplanır; karakterin kendisini türeyen sınıf çizer (SpriteVisual).

@export var slash_color := Color(0.87, 0.83, 0.73, 0.75)
@export_range(0.05, 0.9) var slash_thickness := 0.42 ## İzin en kalın yeri, boyuna oranla
@export_range(1, 4) var slash_marks := 1 ## İz sayısı; pençede birden çok ince iz
@export var slash_fade_time := 0.12 ## Vuruş bitince kuyruğun ucuna yetişme süresi, sn

@export_group("Renk")
@export var telegraph_tint := Color.WHITE ## Saldırı hazırlığında karaktere binen renk
@export var stunned_tint := Color(1.9, 1.6, 0.8)
@export var ripped_tint := Color(0.75, 1.05, 1.6) ## Kutu koparılmış düşman
@export var danger_color := Color(1.0, 0.1, 0.07) ## Yalnızca taklayla kaçılan saldırıya hazırlanırken çevre çizgisi
@export var dissolve_color := Color(1.0, 0.42, 0.18) ## Dağılırken yanan kenar

@export_group("Tepki")
@export var jolt_distances: Array[float] = [2.0, 4.0, 5.0] ## Vurulunca itilme, AttackData.Force sırasıyla, px
@export var jolt_recovery := 28.0 ## İtilmenin saniyede toparlanan miktarı, px
@export var flash_time := 0.1
@export_range(0.0, 1.5) var softness := 1.0 ## Ezilme ve eğilme oranı; devlerde küçük
@export var squash_hits: Array[float] = [0.07, 0.12, 0.17] ## Darbeyle yassılma, Force sırasıyla
@export var lean_hits: Array[float] = [0.1, 0.16, 0.21] ## Darbe yönüne eğilme, radyan
@export var spring := 420.0 ## Ezilen gövdenin toparlanma sertliği
@export var spring_damping := 22.0

@export_group("Uyarı")
@export var glint_lead := 0.22 ## Parıltı vuruştan bu kadar önce çakar, sn
@export var danger_lead := 0.36 ## Kızıl uyarıda
@export var glint_scale := 1.0
@export var size_scale := 1.0 ## Çizimin boyu; ayak noktasından büyür (Yelbegen faz 2)

var tint := Color.WHITE
var visibility := 1.0 ## Karanlık arenada ışık dışında kalan karakter görünmez olur
var is_alert := false ## Çizimin ince kenarı (SpriteVisual.outline) tam parlasın mı?
var dissolve := 0.0 ## 0 bütün, 1 tamamen dağılmış

var trail := HitTrail.new()
var glint := HitGlint.new()

var _flash_left := 0.0
var _flash_total := 1.0
var _flash_end := Color.WHITE
var _telegraph := 0.0
var _is_danger := false
var _warned: AttackData ## Bu hazırlıkta parıltısı çakan saldırı
var _pulse := 0.0
var _pulse_color := Color.WHITE
var _jolt := 0.0
var _squash := 0.0 ## Artı: yassı ve geniş, eksi: uzun ve ince
var _squash_speed := 0.0
var _lean := 0.0
var _lean_speed := 0.0


func _ready() -> void:
	trail.fade_time = slash_fade_time
	add_child(trail)
	add_child(glint)


func _process(delta: float) -> void:
	_update_jolt(delta)
	_update_spring(delta)
	_flash_left -= delta
	_pulse = move_toward(_pulse, 0.0, delta * 2.5)
	trail.modulate.a = visibility


## Durum değişince çağrılır; animasyon adı durumun adıdır.
func play(animation: StringName) -> void:
	tint = stunned_tint if animation == &"Stunned" else Color.WHITE


func set_facing(direction: int) -> void:
	scale = Vector2(direction * size_scale, size_scale)


## forward_speed: baktığı yöndeki hız, px/sn. Geri geri yürürken eksidir.
func set_motion(_forward_speed: float) -> void:
	pass


## Karakter düz beyaz silüete döner, `end` renginde söner.
func flash(duration := flash_time, end := Color.WHITE) -> void:
	_flash_left = duration
	_flash_total = duration
	_flash_end = end


## Vurulan gövdenin bütün tepkisi: parlama, itilme, ezilme ve eğilme.
func take_hit(hit: HitInfo) -> void:
	var impact := GameFeel.impact_for(hit, Hurtbox.Result.HIT)
	flash(impact.flash_time, hit.blood.darkened(0.8 if hit.is_kill else 0.45))
	jolt(hit.direction, hit.attack.force)


## Vurulan gövde darbe yönünde itilir, hit-stop sürerken titrer.
func jolt(direction: int, force: int) -> void:
	_jolt = direction * jolt_distances[force]
	_squash = squash_hits[force] * softness
	_lean = direction * signf(scale.x) * lean_hits[force] * softness
	_squash_speed = 0.0
	_lean_speed = 0.0


## Artı değer ezer (iniş), eksi değer uzatır (zıplama, atılma).
func squash(amount: float) -> void:
	_squash = amount * softness
	_squash_speed = 0.0


## Çevresi bir an verilen renkte parlar.
func pulse(color: Color, strength := 1.0) -> void:
	_pulse = strength
	_pulse_color = color


func show_attack(hitbox: Hitbox) -> void:
	var is_winding_up := hitbox.phase == Hitbox.Phase.WINDUP
	_telegraph = hitbox.progress() if is_winding_up else 0.0
	_is_danger = is_winding_up and hitbox.attack.warning() == AttackData.Warning.ROLL
	if not is_winding_up:
		_warned = null
	elif _warned != hitbox.attack and hitbox.windup_left() <= (danger_lead if _is_danger else glint_lead):
		warn(hitbox.attack)
	if hitbox.phase == Hitbox.Phase.ACTIVE and hitbox.attack.leaves_trail():
		# İsabet anında iz tamamlanır; hit-stop, silahın vardığı yerde durur.
		trail.follow(hitbox.attack, 1.0 if hitbox.has_connected() else hitbox.progress(),
				slash_color, slash_thickness, slash_marks)


## Vuruştan hemen önceki parıltı. Yeri AttackData.glint_offset; sıfırsa yoktur.
func warn(attack: AttackData) -> void:
	_warned = attack
	if attack.glint_offset != Vector2.ZERO:
		glint.position = attack.glint_offset
		glint.play(attack.warning(), glint_scale)


## Silüet parlamasının rengi ve oranı: önce düz beyaz, sonra kan renginde sönen.
func flash_paint() -> Color:
	var left := clampf(_flash_left / _flash_total, 0.0, 1.0)
	return Color(Color.WHITE if left > 0.5 else _flash_end, minf(left * 1.9, 1.0))


func edge_paint() -> Color:
	if _is_danger:
		return Color(danger_color, 0.15 + 0.7 * _telegraph)
	return Color(_pulse_color, minf(_pulse, 1.0))


func body_paint() -> Color:
	var color := tint * Color.WHITE.lerp(telegraph_tint, _telegraph)
	# Vurulan düşman karanlıkta bile bir an belirir.
	color.a = tint.a * (maxf(visibility, 0.6) if _flash_left > 0.0 else visibility)
	return color


func _update_jolt(delta: float) -> void:
	if GameFeel.is_stopped():
		_jolt = -_jolt
	elif not GameFeel.is_frozen():
		_jolt = move_toward(_jolt, 0.0, jolt_recovery * delta)
	position.x = roundf(_jolt)


func _update_spring(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	var step := minf(delta, 1.0 / 60.0)
	_squash_speed += (-spring * _squash - spring_damping * _squash_speed) * step
	_squash += _squash_speed * step
	_lean_speed += (-spring * 0.6 * _lean - spring_damping * _lean_speed) * step
	_lean += _lean_speed * step
