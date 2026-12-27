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
var giris_seen := false ## Giriş bölümü bir kez bitti: Yeni Oyun'da atlanabilir
var endings_seen := PackedStringArray() ## Görülen sonlar ("alp", "kam", "han"); ana menüde damgaları durur
var scenes_seen := PackedStringArray() ## Bir kez izlenen ara sahneler; yeni oyunda da bir daha çıkmaz
var intro_seen := false ## Açılış sahnesi bir kez görülünce bir daha gösterilmez

const KEY_TEXT := &"key_texts" ## Yazısında {eylem} geçen etiketlerin grubu
const WORLD_TEXT := 1 << 1 ## Dünyaya yazılan etiketlerin görünürlük katmanı: ara sahnede hepsi birden gizlenir

var _tweens: Dictionary[Control, Tween] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	get_tree().node_added.connect(_on_node_added)
	Keys.changed.connect(_refresh_keys)
	device_changed.connect(_refresh_keys)


func _input(event: InputEvent) -> void:
	var used := device
	if event is InputEventKey or event is InputEventMouseButton:
		used = Device.KEYBOARD
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		used = Device.PAD
	if used != device:
		device = used
		device_changed.emit()


## Gotik başlık yazısı bütünüyle büyük harfle okunmaz: "KARA ORMAN" → "Kara Orman". Türkçe I / İ korunur.
func title_case(text: String) -> String:
	var words := text.replace("İ", "i").replace("I", "ı").to_lower().split(" ")
	for i in words.size():
		if words[i] != "":
			var first := words[i][0]
			words[i] = ("İ" if first == "i" else "I" if first == "ı" else first.to_upper()) + words[i].substr(1)
	return " ".join(words)


## "Enter seç    Esc geri" gibi bir satır. pairs: [[ipucu adı, söz], ...]
func hint(pairs: Array) -> String:
	var parts: Array[String] = []
	for pair: Array in pairs:
		parts.append("%s  %s" % [KEYS[pair[0]][device] if pair[0] in KEYS else key(pair[0]), pair[1]])
	return "     ".join(parts)


## Oyun eyleminin, son kullanılan cihazdaki tuşu.
func key(action: String) -> String:
	return Keys.label(action, device as Keys.Device)


## Yazıdaki {eylem} yerlerine o anki cihazın tuşunu koyar.
func fill(text: String) -> String:
	return Keys.fill(text, device as Keys.Device)


## Etiketin yazısı; {eylem} geçiyorsa tuş ya da cihaz değişince kendiliğinden yenilenir.
func write(label: Label, text: String) -> void:
	label.set_meta(KEY_TEXT, text)
	if text.contains("{"):
		label.add_to_group(KEY_TEXT)
	label.text = fill(text)


func _refresh_keys() -> void:
	for label: Label in get_tree().get_nodes_in_group(KEY_TEXT):
		label.text = fill(label.get_meta(KEY_TEXT))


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
	_mark("intro_seen")


func mark_giris_seen() -> void:
	giris_seen = true
	_mark("giris_seen")


func mark_ending(id: String) -> void:
	if id not in endings_seen:
		endings_seen.append(id)
	_mark("endings_seen", endings_seen)


func mark_scene(id: String) -> void:
	if id not in scenes_seen:
		scenes_seen.append(id)
		_mark("scenes_seen", scenes_seen)


func has_scene(id: String) -> bool:
	return id in scenes_seen


func _mark(key: String, value: Variant = true) -> void:
	var file := ConfigFile.new()
	SafeConfig.read(file, settings_path) # Öbür bölümler korunur.
	file.set_value(SECTION, key, value)
	var error := SafeConfig.save(file, settings_path)
	if error != OK:
		push_error("Ayarlar yazılamadı: %s" % error_string(error))


func load_settings() -> void:
	var file := ConfigFile.new()
	var is_read := SafeConfig.read(file, settings_path) == OK
	intro_seen = is_read and bool(file.get_value(SECTION, "intro_seen", false))
	giris_seen = is_read and bool(file.get_value(SECTION, "giris_seen", false))
	scenes_seen = file.get_value(SECTION, "scenes_seen", PackedStringArray()) if is_read else PackedStringArray()
	endings_seen = file.get_value(SECTION, "endings_seen", PackedStringArray()) if is_read else PackedStringArray()


# Fareyle üstüne gelinen düğme seçilir; böylece seçili öğe hep tektir ve hep bellidir.
## Ara sahne oynuyor mu? Dünyadaki öğretici yazılar ve "E: Bak" gibi ipuçları o sırada çizilmez.
func show_world_text(shown: bool) -> void:
	get_tree().root.set_canvas_cull_mask_bit(1, shown)


func _on_node_added(node: Node) -> void:
	if node is Label and node.get_canvas_layer_node() == null:
		node.visibility_layer = WORLD_TEXT
	if node is Label and node.text.contains("{"):
		write(node, node.text)
	if node is BaseButton or node is Slider:
		var control := node as Control
		if not control.mouse_entered.is_connected(_hover.bind(control)):
			control.mouse_entered.connect(_hover.bind(control))


func _hover(control: Control) -> void:
	if control.is_visible_in_tree() and control.focus_mode != Control.FOCUS_NONE and not control.has_focus():
		control.grab_focus()
