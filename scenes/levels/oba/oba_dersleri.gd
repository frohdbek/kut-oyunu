class_name ObaDersleri
extends Node
## Girişten sonraki ilk dersler: yarmak, Kut, güçlenmek ve düşen Kut'u geri almak. Her biri yeri gelince bir kez,
## eşya rehberinin kutusunda yazılır. Bir kez güçlenmiş alp (eski kayıt) bunları bilir.

const DONE := "ders:oba:"
const LINES := {
	yarmak = "{light_attack}: Küpü kır",
	yarmak_ne = "Tamgalı yarmak: boyunun gömdüğü para. Bezirgan bununla mal satar",
	kut = "Kut: ölenden sana geçen can payı. Sağ üstte birikir",
	guclen = "Kut'un yetiyor. Ağaca dön, {interact}: Dinlen ve güçlen",
	kut_geri = "Ölünce Kut düştüğün yerde kalır. Yeniden ölmeden git, al",
}

@export var jar_reach := 100.0
@export var read_time := 6.0 ## Tuş istemeyen sözün ekranda kalışı, sn

var _flash := &""
var _left := 0.0

@onready var level: Level = owner
@onready var jar: Breakable = level.get_node(^"DersKupu")


func _process(delta: float) -> void:
	_left -= delta
	level.guide.note = LINES.get(_find(), "")


func _ready() -> void:
	await level.ready
	level.kut_taken.connect(func() -> void: GameManager.set_flag(DONE + "kut_geri"))


func _is_done(id: StringName) -> bool:
	return GameManager.has_flag(DONE + id)


func _has_grown() -> bool:
	return GameManager.levels.values().any(func(count: int) -> bool: return count > 0)


func _tell(id: StringName) -> void:
	GameManager.set_flag(DONE + id)
	_flash = id
	_left = read_time


func _find() -> StringName:
	if jar.is_broken and not _is_done(&"yarmak_ne") and level.player.global_position.distance_to(jar.global_position) < 200.0:
		_tell(&"yarmak_ne")
	if _left > 0.0:
		return _flash
	if _has_grown():
		return &""
	if GameManager.dropped_amount > 0 and GameManager.dropped_level == level.scene_file_path:
		return &"kut_geri" if not _is_done(&"kut_geri") else &""
	if GameManager.kut > 0 and not _is_done(&"kut"):
		_tell(&"kut")
	elif GameManager.kut >= GameManager.level_up_cost() and not level.player.is_dead():
		return &"guclen" if not level.rest_menu.visible else &""
	elif not jar.is_broken and not _is_done(&"yarmak_ne") and absf(level.player.global_position.x - jar.global_position.x) < jar_reach and absf(level.player.global_position.y - jar.global_position.y) < 60.0:
		return &"yarmak"
	return _flash if _left > 0.0 else &""
