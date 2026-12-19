extends Node
## Arayüzün ortak işleri: son kullanılan giriş cihazı ve tuş ipuçları, panellerin açılış kıpırtısı,
## fareyle üstüne gelinen düğmenin seçilmesi ve açılış sahnesinin görülüp görülmediği.

signal device_changed

enum Device { KEYBOARD, PAD }

const SECTION := "progress"

## İpucu adı → [klavye, gamepad]. Menülerin altındaki satırlar bunlarla yazılır.
const KEYS := {
	accept = ["Enter", "A"],
	back = ["Esc", "B"],
	tab = ["Q / E", "LB / RB"],
	move = ["W / S", "Yön"],
	adjust = ["A / D", "Yön"],
	side = ["A / D", "Yön"],
	belt = ["1 - 4", "Y"],
}

@export var open_time := 0.16 ## Panelin belirme süresi, sn
@export var open_slide := 6.0 ## Belirirken aşağıdan kaydığı yol, px

var device := Device.KEYBOARD
var settings_path := "user://settings.cfg"
var intro_seen := false ## Açılış sahnesi bir kez görülünce bir daha gösterilmez

var _tweens: Dictionary[Control, Tween] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	get_tree().node_added.connect(_on_node_added)


func _input(event: InputEvent) -> void:
	var used := device
	if event is InputEventKey or event is InputEventMouseButton:
		used = Device.KEYBOARD
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		used = Device.PAD
	if used != device:
		device = used
		device_changed.emit()


## "Enter seç    Esc geri" gibi bir satır. pairs: [[ipucu adı, söz], ...]
func hint(pairs: Array) -> String:
	var parts: Array[String] = []
	for pair: Array in pairs:
		parts.append("%s  %s" % [KEYS[pair[0]][device], pair[1]])
	return "     ".join(parts)


## Paneli kısa bir kayma ve belirmeyle açar. Efekt düzeyi Düşük'teyse anında görünür.
## Konumu kapsayıcının yönetmediği bir düğüm verilmeli (CanvasLayer'ın doğrudan çocuğu gibi).
func pop_in(control: Control) -> void:
	if _tweens.has(control) and _tweens[control].is_valid():
		_tweens[control].kill()
	if not control.has_meta(&"ui_rest_y"):
		control.set_meta(&"ui_rest_y", control.position.y)
	var rest: float = control.get_meta(&"ui_rest_y")
	if is_calm():
		control.modulate.a = 1.0
		control.position.y = rest
		return
	control.modulate.a = 0.0
	control.position.y = rest + open_slide
	var tween := create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(control, "modulate:a", 1.0, open_time)
	tween.tween_property(control, "position:y", rest, open_time)
	_tweens[control] = tween


## Düşük efekt düzeyinde arayüz kıpırdamaz.
func is_calm() -> bool:
	return GraphicsSettings.effects == GraphicsSettings.Effects.LOW


func mark_intro_seen() -> void:
	intro_seen = true
	var file := ConfigFile.new()
	file.load(settings_path) # Öbür bölümler korunur.
	file.set_value(SECTION, "intro_seen", true)
	var error := file.save(settings_path)
	if error != OK:
		push_error("Ayarlar yazılamadı: %s" % error_string(error))


func load_settings() -> void:
	var file := ConfigFile.new()
	intro_seen = file.load(settings_path) == OK and bool(file.get_value(SECTION, "intro_seen", false))


# Fareyle üstüne gelinen düğme seçilir; böylece seçili öğe hep tektir ve hep bellidir.
func _on_node_added(node: Node) -> void:
	if node is BaseButton or node is Slider:
		var control := node as Control
		if not control.mouse_entered.is_connected(_hover.bind(control)):
			control.mouse_entered.connect(_hover.bind(control))


func _hover(control: Control) -> void:
	if control.is_visible_in_tree() and control.focus_mode != Control.FOCUS_NONE and not control.has_focus():
		control.grab_focus()
