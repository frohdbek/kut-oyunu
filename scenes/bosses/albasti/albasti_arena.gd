class_name AlbastiArena
extends BossArena
## Albastı'nın gelişi (OT-182): ninni, dipten kapıya doğru sırayla sönen ateşler, son ateşin duvarda uzattığı gölge ve
## inen saç, kesilen ninni, sessizlikte bir soluk, karanlıkta iki göz; sonra ateşler birden parlar ve kendisi oradadır.
## Kendisi savaşa kadar görünmez. Uzun hâli bir kez oynar, basılı tutunca geçilir; sonraki denemelerde ateşler bir an kısılır.

const SEEN := "albasti:gelis" ## UI.has_scene
const ALL_TIME := 13.0 ## Sahnenin en uzun süresi, sn

@export var out_every := 0.75 ## Ateşlerin sönme aralığı, sn
@export var shadow_x := 222.0 ## Gölgenin duvardaki yeri, yerel px
@export var hush := 1.5 ## Ninni kesildikten sonraki sessizlik, sn

var _shadow := DuvarGolgesi.new()
var _hair := HairCurtain.new()
var _wall := DuvarGolgesi.wall_light() ## Son ateş harlayınca aydınlanan duvar
var _eyes := Eyes.new()
var _voice := AudioStreamPlayer2D.new()

@onready var fires: Array[Node] = $Braziers.get_children()


func _ready() -> void:
	super()
	_shadow.position = Vector2(shadow_x, 0)
	_wall.z_index = -4
	_wall.position = Vector2(190, -104)
	_wall.scale = Vector2(4.6, 3.4)
	_wall.modulate.a = 0.0
	add_child(_wall)
	add_child(_shadow)
	add_child(_hair)
	add_child(_eyes)
	_voice.stream = load("res://assets/audio/sfx/ninni.wav")
	_voice.bus = &"World"
	_voice.max_distance = 1400.0
	_voice.volume_db = -4.0
	_voice.position = Vector2(620, -60)
	add_child(_voice)
	silent_prelude = not UI.has_scene(SEEN)
	if not is_defeated() and not GameManager.skip_boss_intros:
		boss.hide()


func reset() -> void:
	super()
	_clear()


func _begin(body: Player) -> void:
	if GameManager.skip_boss_intros:
		await super(body)
		return
	if GameManager.has_flag(intro_flag()) or UI.has_scene(SEEN):
		_dip()
	await super(body)


func prelude(player: Player) -> void:
	if UI.has_scene(SEEN):
		return
	player.shelter(ALL_TIME)
	boss.set_physics_process(false)
	intro = _new_intro()
	add_child(intro)
	var scene := intro
	scene.holds = true
	scene.focus = Vector2(236, -78)
	scene.play(self, player, null, "", "", true, ALL_TIME)
	var skip := SceneSkip.attach(self)
	_voice.play()
	await skip.wait(2.0)
	for i in range(fires.size() - 1, 0, -1): # Dipten kapıya
		_put_out(fires[i])
		await skip.wait(out_every)
	scene.look_to(to_global(Vector2(176, -84)), 2.2)
	create_tween().tween_property(_wall, "modulate:a", 0.62, 1.6).set_trans(Tween.TRANS_SINE) # Son ateş harlar
	create_tween().tween_property(_glow(fires[0]), "lit", 1.7, 1.6)
	_shadow.play(&"Idle")
	_shadow.look = -1
	_shadow.length = 0.55
	_shadow.grow(0.9, 1.3, 2.8)
	_hair.fall(0.7, 3.2)
	await skip.wait(1.5)
	create_tween().tween_property(_voice, "pitch_scale", 0.72, 1.4) # Ninni ağırlaşır
	await skip.wait(1.5)
	_voice.stop()
	if not skip.is_skipped:
		AudioManager.play_at(&"ninni_kesik", player.global_position)
	await skip.wait(hush)
	if not skip.is_skipped:
		AudioManager.play_at(&"al_soluk", player.global_position + Vector2(-30, -30))
	_shadow.grow(0.96, 1.6, 0.9)
	await skip.wait(1.0)
	_put_out(fires[0]) # Son ateş: gölge karanlığa karışır
	_wall.modulate.a = 0.0
	_shadow.grow(0.0, 1.8, 0.25)
	await skip.wait(0.9)
	_eyes.position = Vector2(shadow_x - 14.0, -116)
	_eyes.open()
	await skip.wait(0.5)
	boss.show()
	boss.visual.dissolve = 1.0
	if not skip.is_skipped:
		AudioManager.play_at(&"al_gulus", boss.global_position + Vector2(0, -60))
	await skip.wait(1.1)
	_clear()
	_appear(0.55)
	for fire in fires:
		_glow(fire).lit = 1.0
		(fire.get_node(^"Sprite") as CanvasItem).self_modulate = Color.WHITE
		(fire.get_node(^"Embers") as CanvasItem).show()
	if not skip.is_skipped:
		GameFeel.shake(3.0)
		AudioManager.play_at(&"albasti_vanish", boss.global_position)
	skip.done()
	UI.mark_scene(SEEN)


## Kısa hâli: ateşler kısılır, gölge duvardan geçer, kendisi belirir.
func _dip() -> void:
	for fire in fires:
		var glow := _glow(fire)
		glow.lit = 0.2
		create_tween().tween_property(glow, "lit", 1.0, 0.9)
	_appear(0.5)


func _appear(time: float) -> void:
	boss.show()
	boss.visual.dissolve = 1.0
	create_tween().tween_property(boss.visual, "dissolve", 0.0, time)


func _put_out(fire: Node2D) -> void:
	AudioManager.play_at(&"klon_vanish", fire.global_position)
	GameFeel.puff(self, fire.global_position + Vector2(0, -44), 1, 5, 0.8)
	create_tween().tween_property(_glow(fire), "lit", 0.0, 0.0 if UI.is_calm() else 0.3)
	(fire.get_node(^"Sprite") as CanvasItem).self_modulate = Color(0.13, 0.1, 0.17)
	(fire.get_node(^"Embers") as CanvasItem).hide()


func _glow(fire: Node2D) -> FlickerLight:
	return fire.get_node(^"Glow")


func _clear() -> void:
	_voice.stop()
	_voice.pitch_scale = 1.0
	_shadow.strength = 0.0
	_wall.modulate.a = 0.0
	_eyes.close()
	_hair.fall(0.0, 0.35)
	if not is_fighting and not is_defeated() and not GameManager.skip_boss_intros:
		boss.hide()


## Karanlıkta açılan iki göz.
class Eyes extends Node2D:
	var _lid := 0.0

	func _init() -> void:
		z_index = 9
		light_mask = 0
		hide()

	func open() -> void:
		show()
		create_tween().tween_method(_set_lid, 0.0, 1.0, 0.35)

	func close() -> void:
		hide()

	func _set_lid(value: float) -> void:
		_lid = value
		queue_redraw()

	func _draw() -> void:
		for side: int in [-1, 1]:
			var at := Vector2(side * 7.0, side * -1.0)
			draw_circle(at, 6.0, Color(1.6, 0.2, 0.12, 0.16 * _lid))
			draw_colored_polygon(PackedVector2Array([at + Vector2(-4, 0), at + Vector2(0, -2.2 * _lid - 0.1), at + Vector2(4, 0), at + Vector2(0, 1.8 * _lid + 0.1)]), Color(2.2, 0.5, 0.3))


## Tavandan inen saç: seyrek teller, gölge büyüdükçe uzar.
class HairCurtain extends Node2D:
	const TOP := -256.0
	var reach := 0.0
	var _time := 0.0

	func _init() -> void:
		z_index = -3

	func fall(to: float, time: float) -> void:
		create_tween().tween_property(self, "reach", to, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	func _process(delta: float) -> void:
		_time += delta
		if reach > 0.0 or visible:
			visible = reach > 0.0
			queue_redraw()

	func _draw() -> void:
		for i in 46:
			var x := 6.0 + i * 10.4 + fposmod(i * 7.3, 5.0)
			var length := (70.0 + fposmod(i * 47.7, 150.0)) * reach
			var points := PackedVector2Array()
			for step in 8:
				var t := step / 7.0
				points.append(Vector2(x + sin(_time * 1.1 + i * 0.9 + t * 3.4) * 5.0 * t, TOP + length * t))
			draw_polyline(points, [Color("0b0a12"), Color("191623"), Color("2b2639")][i % 3], 2.0 if i % 4 == 0 else 1.0)
