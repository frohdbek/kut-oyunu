class_name BreakableWall
extends StaticBody2D
## Kırılan duvar: çatlak taş örgü. Yalnızca ağır vuruş, seren vuruş ya da kalkan yaran silah (balta) çatlatır;
## hafif vuruş seker. `strength` kez çatlayınca yıkılır, ardındaki yol açılır ve kayda geçer.

const FLAG := "duvar:"
const HINT_TIME := 6.0 ## Hafif vuruş sekince ağır vuruş bu kadar hatırlatılır, sn

@export var wall_id := "" ## Bölüm içinde benzersiz olmalı; kayıtta kullanılır
@export var size := Vector2(16, 64) ## Duvarın boyu; alt kenarın ortası düğümün yeridir
@export var strength := 2 ## Kaç güçlü vuruşta yıkılır
@export var stone := Color(0.36, 0.34, 0.38)
@export var mortar := Color(0.16, 0.14, 0.18)

@export var is_earth := false ## Taş örgü yerine kökle tutulmuş toprak göçüğü
@export var pile: Texture2D ## Doluysa duvar yerine bu çizilir: yolu tıkayan yanık dal yığını
@export var by_hand := true ## Kapalıysa silahla kırılmaz, yalnızca `open` yıkar

var cracks := 0
var is_broken := false

var _bounced_at := -INF

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group(&"item_asks")
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = Vector2(0, -size.y * 0.5)
	var hurt_shape := hurtbox.get_child(0) as CollisionShape2D
	hurt_shape.shape = rect
	hurt_shape.position = shape.position
	hurtbox.handler = _receive_hit
	if GameManager.has_flag(_flag()):
		_crumble(true)


func _draw() -> void:
	if is_broken:
		return
	if pile != null:
		draw_texture(pile, Vector2(-pile.get_width() * 0.5, 8.0 - pile.get_height()))
		return
	if is_earth:
		_draw_earth()
		return
	var top := -size.y
	var row := 0
	var y := top
	while y < 0.0:
		var shift := 4.0 if row % 2 else 0.0
		var x := -size.x * 0.5 - shift
		while x < size.x * 0.5:
			var left := maxf(x, -size.x * 0.5)
			var right := minf(x + 8.0, size.x * 0.5)
			var tone := stone.darkened(0.08 * ((row + int(x)) % 3))
			draw_rect(Rect2(left, y, right - left - 1.0, 5.0), tone)
			x += 8.0
		y += 6.0
		row += 1
	draw_rect(Rect2(-size.x * 0.5, top, size.x, size.y), mortar, false, 1.0)
	# Çatlaklar: her güçlü vuruşta biraz daha
	for i in cracks + 1:
		var from := Vector2(-3.0 + i * 3.0, top + 8.0 + i * 14.0)
		draw_line(from, from + Vector2(5, 9), mortar, 1.0)
		draw_line(from + Vector2(5, 9), from + Vector2(1, 17), mortar, 1.0)


## Göçük: üst üste yığılmış toprak ve taş topakları, arasından geçen kökler. Dibe doğru genişler.
func _draw_earth() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(size.y)
	draw_rect(Rect2(-size.x * 0.5, -size.y, size.x, size.y), mortar)
	var y := 0.0
	while y < size.y:
		var spread := size.x * lerpf(0.95, 0.5, y / size.y)
		for i in 5:
			var at := Vector2(rng.randf_range(-spread, spread), -y - rng.randf() * 5.0)
			var radius := rng.randf_range(2.5, 6.5)
			var tone := stone.darkened(rng.randf_range(0.0, 0.35))
			draw_circle(at + Vector2(0, 1), radius, mortar)
			draw_circle(at, radius - 1.0, tone)
			draw_rect(Rect2((at + Vector2(-radius * 0.4, -radius * 0.6)).round(), Vector2(roundf(radius * 0.8), 1)), tone.lightened(0.18))
		y += 5.0
	for i in 5:
		var from := Vector2(rng.randf_range(-size.x * 0.4, size.x * 0.4), -size.y)
		for k in 6:
			var to := from + Vector2(rng.randf_range(-5.0, 5.0), size.y * rng.randf_range(0.08, 0.17))
			draw_line(from, to, Color(0.3, 0.21, 0.17), 2.0 if k < 3 else 1.0)
			from = to


func _flag() -> String:
	return "%s%s:%s" % [FLAG, owner.scene_file_path if owner != null else "", wall_id]


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_broken:
		return Hurtbox.Result.IGNORED
	var strong := hit.attack.force != AttackData.Force.LIGHT or hit.attack.breaks_guard
	strong = strong and by_hand
	if not strong:
		_bounced_at = Time.get_ticks_msec() / 1000.0 if by_hand else -INF
		AudioManager.play_at(&"block_1", global_position + Vector2(0, -size.y * 0.5))
		return Hurtbox.Result.BLOCKED
	cracks += 1
	GameFeel.spawn_dust(get_parent(), global_position + Vector2(-hit.direction * size.x * 0.5, -size.y * 0.4), 0.8)
	if cracks >= strength:
		GameManager.set_flag(_flag())
		_crumble(false)
	else:
		AudioManager.play_at(&"stone_crack", global_position)
		queue_redraw()
	return Hurtbox.Result.GUARD_BROKEN


## Hafif vuruşu seken duvar ağır vuruş ister.
func ask(_player: Player) -> ItemAsk:
	if is_broken or Time.get_ticks_msec() / 1000.0 - _bounced_at > HINT_TIME:
		return null
	return ItemAsk.of(null, "Hafif vuruş sekiyor. {heavy_attack}: ağır vur", "")


## Başka bir şey (düşen kaya) yıkar.
func open(instant := false) -> void:
	if is_broken:
		return
	GameManager.set_flag(_flag())
	_crumble(instant)


func _crumble(instant: bool) -> void:
	is_broken = true
	shape.set_deferred(&"disabled", true)
	hurtbox.set_deferred(&"monitorable", false)
	queue_redraw()
	if not instant:
		AudioManager.play_at(&"plank_crack" if pile != null else &"stone_shatter", global_position)
		for i in 3:
			GameFeel.spawn_dust(get_parent(), global_position + Vector2(0, -i * size.y / 3.0), 1.2)
