class_name AlbastiIzi
extends Node2D
## Albastı'nın yaklaştığı, görülmeden sezilir (OT-139): alp alana girince ses `route` boyunca duvarın ardından geçer,
## tavandan toz dökülür, geçtiği yerdeki ateşler kısılır. Bölüm açıldıkça bir kez. Albastı ölünce susar.

const FLAG := "res://scenes/levels/oba/yagmalanmis_oba.tscn:albasti" ## BossArena._flag() ile aynı

@export var zone := Rect2(-40, -90, 80, 100) ## Alp buraya basınca başlar, yerel
@export var route: PackedVector2Array ## Sesin geçtiği yol, yerel; tavan boyunca
@export var time := 2.4 ## Geçiş süresi, sn
@export var sound := &"tirnak_surt" ## Yol boyunca yinelenir
@export var sound_every := 0.8
@export var end_sound := &"" ## Yolun sonunda bir kez
@export var dim_reach := 110.0 ## Ateşler bu kadar yakındayken kısılır, px
@export var dust := true
@export_range(0.0, 1.0) var shadow := 0.0 ## Doluysa duvardan gölgesi de geçer (OT-182): bu, en koyu hâli
@export var shadow_length := 1.3 ## Yolun sonunda gölgenin boyu, bedenin katı
@export var line := "" ## Doluysa altyazı

var _progress := -1.0
var _sound_left := 0.0
var _dust_left := 0.0
var _shadow: DuvarGolgesi
var _dimmed: Dictionary[FlickerLight, float] = {}


static func is_gone() -> bool:
	return GameManager.has_flag(FLAG)


func _physics_process(delta: float) -> void:
	if _progress < 0.0:
		_relight(delta)
		if is_gone():
			set_physics_process(not _dimmed.is_empty())
			return
		var player := get_tree().get_first_node_in_group(&"player") as Player
		if player != null and _dimmed.is_empty() and zone.has_point(to_local(player.global_position)):
			_begin()
		return
	_progress += delta / time
	_cast_shadow(minf(_progress, 1.0))
	var at := to_global(_along(minf(_progress, 1.0)))
	_sound_left -= delta
	if _sound_left <= 0.0 and sound != &"":
		_sound_left = sound_every
		AudioManager.play_at(sound, at)
	_dust_left -= delta
	if dust and _dust_left <= 0.0:
		_dust_left = 0.16
		GameFeel.puff(get_parent(), at, 1 if randf() > 0.5 else -1, 3, 0.7)
	for light in _fires():
		if light.global_position.distance_to(at) < dim_reach:
			if not _dimmed.has(light):
				_dimmed[light] = light.lit
			light.lit = move_toward(light.lit, 0.12, delta * 5.0)
	if _progress >= 1.0:
		if end_sound != &"":
			AudioManager.play_at(end_sound, at)
		_progress = -1.0
		zone = Rect2() # Bir kez


func _begin() -> void:
	_progress = 0.0
	GameFeel.shake(1.2)
	if shadow > 0.0:
		_shadow = DuvarGolgesi.new()
		_shadow.wall = 0.95
		add_child(_shadow)
		_shadow.play(&"Chase_move")
	if not line.is_empty():
		(owner as Level).hud.show_subtitle(line)


## Gölge yol boyunca yürür, ortada en koyudur; yolun sonunda uzayıp erir.
func _cast_shadow(t: float) -> void:
	if _shadow == null:
		return
	var at := _along(t)
	_shadow.look = -1 if route[route.size() - 1].x < route[0].x else 1
	_shadow.position = Vector2(at.x, 0.0)
	_shadow.length = lerpf(0.75, shadow_length, t)
	_shadow.strength = shadow * smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(0.78, 1.0, t))
	if t >= 1.0:
		_shadow.queue_free()
		_shadow = null


## Ateşler ağır ağır eski hâline döner.
func _relight(delta: float) -> void:
	for light: FlickerLight in _dimmed.keys():
		if not is_instance_valid(light):
			_dimmed.erase(light)
			continue
		light.lit = move_toward(light.lit, _dimmed[light], delta * 0.7)
		if is_equal_approx(light.lit, _dimmed[light]):
			_dimmed.erase(light)


func _fires() -> Array[FlickerLight]:
	var found: Array[FlickerLight] = []
	found.assign(get_tree().get_nodes_in_group(&"shadow_fires"))
	return found


func _along(t: float) -> Vector2:
	if route.is_empty():
		return Vector2.ZERO
	var at := t * (route.size() - 1)
	var i := mini(int(at), route.size() - 2)
	return route[0] if route.size() == 1 else route[i].lerp(route[i + 1], at - i)
