class_name SacSagnagi
extends Node2D
## Eşyalar koridoru: Albastı soluk alır, ardından tavandan bütün koridora saçı boşanır. Ateşten korkar: yanan mangalın
## çevresine (`shelter`) inmez. Alp ateşten ateşe geçer. Kendisi görünmez; Albastı ölünce durur.
## Düğüm koridorun sol alt köşesindedir (zemin).

const HINT := "Soluğu duyulunca ateşin dibine sokul."
const STEP := 13.0 ## Tutamların arası, px

@export var size := Vector2(640, 112)
@export var fires: Array[Node2D] ## Sığınılan mangallar
@export var shelter := 34.0 ## Ateşin koruduğu yarı en, px
@export var quiet_time := 2.7
@export var warn_time := 1.25 ## Soluk: uyarı. Zorluk çarpar
@export var lash_time := 0.45
@export var attack: AttackData

var _age := 0.0
var _is_inside := false
var _has_hit := false
var _sway := 0.0


func _ready() -> void:
	add_to_group(&"traps")
	add_to_group(&"sac_sagnagi")


func reset() -> void:
	_age = 0.0


## Saç inmek üzere ya da iniyor mu.
func is_falling() -> bool:
	return _is_inside and _age > quiet_time


func is_sheltered(at: Vector2) -> bool:
	for fire in fires:
		if absf(fire.global_position.x - at.x) < shelter:
			return true
	return false


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	var inside := not AlbastiIzi.is_gone() and player != null and not player.is_dead() \
			and Rect2(0, -size.y, size.x, size.y + 20.0).has_point(to_local(player.global_position))
	if inside and not _is_inside:
		_age = quiet_time * 0.35
		if not GameManager.has_flag("ipucu:sagnak"):
			GameManager.set_flag("ipucu:sagnak")
			(owner as Level).hud.show_subtitle(HINT)
	_is_inside = inside
	if not inside:
		_age = 0.0
		queue_redraw()
		return
	_sway += delta
	var warn := GameManager.warn_time(warn_time)
	var before := _age
	_age += delta
	if before < quiet_time and _age >= quiet_time:
		_has_hit = false
		AudioManager.play_at(&"al_soluk", player.global_position + Vector2(40, -70))
		AudioManager.play_at(&"sac_gerilme", player.global_position + Vector2(-60, -70))
	if before < quiet_time + warn and _age >= quiet_time + warn:
		AudioManager.play_at(&"sac_kamci", player.global_position + Vector2(0, -40))
		GameFeel.shake(3.0)
		for i in 5:
			GameFeel.spawn_dust(get_parent(), to_global(Vector2(to_local(player.global_position).x - 160.0 + i * 80.0, 0)), 0.8)
	if _age >= quiet_time + warn and _age < quiet_time + warn + lash_time and not _has_hit and not is_sheltered(player.global_position):
		var hit := HitInfo.new()
		hit.attack = attack
		hit.damage = attack.damage
		if player.hurtbox.receive(hit) == Hurtbox.Result.HIT:
			_has_hit = true
	if _age > quiet_time + warn + lash_time + 0.6:
		_age = 0.0
	queue_redraw()


func _draw() -> void:
	if not _is_inside:
		return
	var warn := GameManager.warn_time(warn_time)
	var length := 0.12
	if _age > quiet_time + warn + lash_time:
		length = lerpf(1.0, 0.12, minf((_age - quiet_time - warn - lash_time) / 0.55, 1.0))
	elif _age > quiet_time + warn:
		length = 1.0
	elif _age > quiet_time:
		length = lerpf(0.12, 0.46, ease((_age - quiet_time) / warn, 0.6))
	var center := to_local(get_viewport().get_camera_2d().get_screen_center_position()).x
	for i in int(size.x / STEP):
		var x := (i + 0.5) * STEP
		if absf(x - center) > 270.0:
			continue
		var reach := size.y * length * (0.86 + 0.14 * sin(i * 2.7))
		if is_sheltered(to_global(Vector2(x, 0))): # Ateşin üstünde kıvrılıp kalır
			reach = minf(reach, size.y * 0.24)
		for lock in 3:
			var points := PackedVector2Array()
			for step in 9:
				var t := step / 8.0
				var bend := sin(t * 5.0 + i * 1.7 + lock * 2.0 + _sway * (3.0 + 9.0 * length)) * 3.0 * t
				points.append(Vector2(x + (lock - 1) * 3.6 * (1.0 - t * 0.5) + bend, -size.y + reach * t))
			draw_polyline(points, [Color("0b0a12"), Color("1d1a28"), Color("322d40")][(i + lock) % 3], 2.0 if lock == 1 else 1.0)
