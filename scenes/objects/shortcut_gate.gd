class_name ShortcutGate
extends StaticBody2D
## Yalnızca bir taraftan açılan kısayol kapısı. Açılınca kayıtta açık kalır.

@export var gate_id := "" ## Bölüm içinde benzersiz olmalı; kayıtta kullanılır
@export_enum("Sol:-1", "Kolla:0", "Sağ:1") var opens_from := 1 ## Oyuncu hangi taraftaysa açabilir; 0 ise yalnızca kol (open) açar
@export var open_height := 60.0 ## Kapının yukarı kalkma mesafesi, px
@export var open_time := 0.9
@export var open_text := "{interact}: Kapıyı aç"
@export var locked_text := "Bu taraftan açılmıyor"
@export var lever_text := "Bir kolla kalkıyor olmalı"
@export var topple := 0.0 ## Derece; 0 değilse kapı kalkmaz, bu yöne devrilip kenardan düşer (devrik ağaç gibi engeller)
@export var open_sound := &"gate"
@export_multiline var locked_lines: PackedStringArray ## Kapalı yandan E ile bakınca sırayla altyazıda beliren sözler

@export var old_flag := "" ## Engel başka bölümden taşındıysa oradaki kayıt adı: eski kayıtta açılmışsa açık kalır

var _next_line := 0

var is_open := false

@onready var visual: Node2D = $Visual
@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	interactable.interacted.connect(_on_interacted)
	if GameManager.has_flag(_flag()) or (not old_flag.is_empty() and GameManager.has_flag(old_flag)):
		_show_open()
		_set_open()


func _process(_delta: float) -> void:
	if interactable.player != null:
		UI.write(interactable.prompt, lever_text if opens_from == 0 else (open_text if _is_on_opening_side() else locked_text))


func _on_interacted() -> void:
	if is_open:
		return
	if not _is_on_opening_side():
		if not locked_lines.is_empty() and owner is Level:
			owner.hud.show_subtitle(locked_lines[_next_line])
			_next_line = (_next_line + 1) % locked_lines.size()
			AudioManager.play(&"ui_move")
		return
	open()


## Kapıyı kaldırır ve kayda geçirir; kol da bunu çağırır (Lever.bound).
func open(instant := false) -> void:
	if is_open:
		return
	interactable.enabled = false
	if instant:
		_show_open()
		_set_open()
		return
	GameManager.set_flag(_flag())
	SaveManager.save_game()
	GameFeel.shake(2.0)
	AudioManager.play_at(open_sound, global_position)
	var tween := create_tween()
	if topple != 0.0:
		# Devrilir: önce ağır ağır yatar, sonra kenardan düşüp kaybolur
		tween.tween_property(visual, "rotation_degrees", topple, open_time).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.tween_callback(_set_open)
		tween.tween_callback(func() -> void: GameFeel.shake(3.0); AudioManager.play_at(&"body_fall", global_position))
		tween.tween_property(visual, "position:y", open_height, 0.5).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(visual, "modulate:a", 0.0, 0.5)
		return
	tween.tween_property(visual, "position:y", -open_height, open_time)
	tween.tween_callback(_set_open)


func _show_open() -> void:
	if topple != 0.0:
		visual.hide()
	else:
		visual.position.y = -open_height


func _set_open() -> void:
	is_open = true
	interactable.enabled = false
	shape.set_deferred("disabled", true)


func _is_on_opening_side() -> bool:
	return opens_from != 0 and (interactable.player.global_position.x - global_position.x) * opens_from > 0.0


func _flag() -> String:
	return "%s:%s" % [owner.scene_file_path, gate_id]
