class_name KokTikaci
extends StaticBody2D
## Kuyunun ağzını tutan kökler (OT-135). Kılıç işlemez; kam davulunun her vuruşu bir kat çözer, üçüncüsünde kökler
## toprağa çekilir, kalıcı açılır (`kok:<bölüm>:<id>`). Kapalıyken üstünden yürünür, atla geçilir.
## Davulu getirmeden bu yola zaten inmiş eski kayıtlarda açık başlar. Düğümün yeri ağzın orta üstüdür.

const FLAG := "kok:"
const BEATS := 3
const DRUM := preload("res://data/spells/davul.tres")
const ASK_REACH := Vector2(150, 70) ## Bu kadar yakında ne yapılacağı adım adım gösterilir, px
const CHUNK := WorldMap.CHUNK

@export var plug_id := ""
@export var region_id := "" ## Haritadaki bölge; `below` alanı gezilmişse kayıt bu değişiklikten eskidir
@export var below := Rect2(48, 32, 200, 40) ## Kuyunun açtığı yol, karo
@export var note: Node2D ## Kapalıyken başında okunan söz
@export var tree: SacredTree ## Yanındaki ağaç; Asena kökleri anlatan ilk sözlerini kökler açılınca bırakır
@export var tree_lines := 2
@export var reach := 70.0 ## Davulun erişimine eklenen pay: ağzın kenarında duran da yetişir, px
@export var fall_distance := 120.0
@export var draw_in := 74.0 ## Çözülen kökün toprağa çekildiği yol, px

var is_open := false

var _loosened := 0
var _shiver := 0.0

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var left: AnimatedSprite2D = $Left
@onready var right: AnimatedSprite2D = $Right
@onready var knot: AnimatedSprite2D = $Knot


func _ready() -> void:
	add_to_group(&"drum_things")
	add_to_group(&"item_asks")
	if GameManager.has_flag(_flag()) or _was_below():
		_finish()


func _physics_process(delta: float) -> void:
	if is_open or _shiver <= 0.0 or GameFeel.is_frozen():
		return
	_shiver = maxf(_shiver - delta, 0.0)
	for part: AnimatedSprite2D in [left, right, knot]:
		if part.visible:
			part.position.x = roundf(sin(_shiver * 60.0) * _shiver * 5.0)


## Davulun bir vuruşu yakında çaldı (SpellData.cast).
func drum() -> void:
	if is_open:
		return
	_loosened += 1
	_shiver = 0.5
	AudioManager.play_at(&"plank_crack", global_position)
	for side: int in [-1, 1]:
		GameFeel.spawn_dust(get_parent(), global_position + Vector2(side * 44, 2), 0.8 + _loosened * 0.4)
	if _loosened == BEATS - 1:
		AudioManager.play_at(&"log_fall", global_position)
		_drop(knot)
	elif _loosened >= BEATS:
		open()


func ask(player: Player) -> ItemAsk:
	var away := (player.global_position - global_position).abs()
	if is_open or away.x > ASK_REACH.x or away.y > ASK_REACH.y:
		return null
	return ItemAsk.of(DRUM, "{spell} basılı tut: davul üç kez vursun", "Kökleri yalnız kam davulu açar. Davul doğuda: sağa git, taş dizisinin sonuna", "Kökler davulu duyar.")


func open() -> void:
	is_open = true
	GameManager.set_flag(_flag())
	SaveManager.save_game()
	AudioManager.play_at(&"root_grow", global_position)
	GameFeel.shake(5.0)
	GameFeel.spawn_dust(get_parent(), global_position, 2.0)
	shape.set_deferred("disabled", true)
	for part: AnimatedSprite2D in [left, right]:
		var side := -1.0 if part == left else 1.0
		var tween := _tween()
		tween.tween_property(part, "position:x", side * draw_in, 0.9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		tween.parallel().tween_property(part, "modulate:a", 0.0, 0.25).set_delay(0.7)
		tween.tween_callback(part.hide)
	_forget()


## Kökler açıldı: onları anlatan sözler kalkar.
func _forget() -> void:
	if note != null:
		note.queue_free()
	if tree != null:
		tree.guide_lines = tree.guide_lines.slice(tree_lines)
		if tree.is_node_ready():
			tree.asena.lines = tree.guide_lines


func _drop(part: AnimatedSprite2D) -> void:
	var tween := _tween().set_parallel()
	tween.tween_property(part, "position:y", fall_distance, 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(part, "rotation", 0.5, 0.6)
	tween.tween_property(part, "modulate:a", 0.0, 0.25).set_delay(0.35)


func _finish() -> void:
	is_open = true
	shape.set_deferred("disabled", true)
	for part: AnimatedSprite2D in [left, right, knot]:
		part.hide()
	_forget()


func _was_below() -> bool:
	for chunk: int in GameManager.seen.get(region_id, {}):
		if below.has_point(Vector2(chunk % WorldMap.ROW, chunk / WorldMap.ROW) * CHUNK):
			return true
	return owner != null and GameManager.has_flag(owner.scene_file_path + ":sari_albasti")


func _tween() -> Tween:
	return create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)


func _flag() -> String:
	return "%s%s:%s" % [FLAG, owner.scene_file_path if owner != null else "", plug_id]
