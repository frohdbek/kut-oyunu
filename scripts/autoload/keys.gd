extends Node
## Tuş atamaları: her eylemin klavye (ya da fare) ve gamepad tuşu ayrı ayrı değişir, `user://settings.cfg` içinde
## [keys] ve [pad] bölümlerinde saklanır. Yazılarda tuş adı yerine {eylem} yazılır: `Keys.fill("{interact}: Al")`.
## Menü tuşları (Enter, Esc, yönler, Q / E sekme) sabittir; böylece menüden hiçbir zaman çıkılamaz hâle gelinmez.

signal changed

enum Device { KEYBOARD, PAD }

const SECTIONS: Array[String] = ["keys", "pad"]
## Ayarlar'da sırayla görünen, yeniden atanabilen eylemler.
const ACTIONS := {
	move_left = "Sola yürü",
	move_right = "Sağa yürü",
	move_up = "Yukarı bak, uç",
	move_down = "Aşağı bak, in",
	jump = "Zıpla",
	roll = "Takla (tut: koş)",
	light_attack = "Hafif saldırı",
	heavy_attack = "Ağır saldırı",
	block = "Blok, savuşturma",
	heal = "Kımız iç",
	spirit = "Ruhunu ayır",
	unity = "Kut birliği",
	interact = "Etkileşim",
	switch_weapon = "Silah değiştir",
	spell = "Büyü yap",
	switch_spell = "Büyü değiştir",
	quick_1 = "Kemer 1",
	quick_2 = "Kemer 2",
	quick_3 = "Kemer 3",
	quick_4 = "Kemer 4",
	call_horse = "Atı çağır",
	inventory = "Heybe",
	map = "Harita",
	pause = "Duraklat",
}
## Kemerin yuvaları gamepad'de atanmadıkça blok tuşu basılıyken yön tuşlarıyladır.
const CHORDS := {quick_1 = "Yukarı ok", quick_2 = "Sağ ok", quick_3 = "Aşağı ok", quick_4 = "Sol ok"}
const PAD_NAMES := {
	0: "A", 1: "B", 2: "X", 3: "Y", 4: "Select", 6: "Start", 7: "Sol çubuğa bas", 8: "Sağ çubuğa bas",
	9: "LB", 10: "RB", 11: "Yukarı ok", 12: "Aşağı ok", 13: "Sol ok", 14: "Sağ ok",
}
const AXIS_NAMES := {
	"0-": "Sol çubuk sola", "0+": "Sol çubuk sağa", "1-": "Sol çubuk yukarı", "1+": "Sol çubuk aşağı",
	"2-": "Sağ çubuk sola", "2+": "Sağ çubuk sağa", "3-": "Sağ çubuk yukarı", "3+": "Sağ çubuk aşağı",
	"4+": "LT", "5+": "RT",
}
const KEY_NAMES := {
	KEY_SPACE: "Space", KEY_SHIFT: "Shift", KEY_CTRL: "Ctrl", KEY_ALT: "Alt", KEY_ESCAPE: "Esc", KEY_TAB: "Tab",
	KEY_ENTER: "Enter", KEY_LEFT: "Sol ok", KEY_RIGHT: "Sağ ok", KEY_UP: "Yukarı ok", KEY_DOWN: "Aşağı ok",
}
const MOUSE_NAMES := {1: "Sol tık", 2: "Sağ tık", 3: "Orta tık", 8: "Fare 4", 9: "Fare 5"}

var settings_path := "user://settings.cfg"

var _defaults := {} ## eylem → projedeki olaylar


func _ready() -> void:
	for action: String in ACTIONS:
		_defaults[action] = InputMap.action_get_events(action)
	load_settings()


func load_settings() -> void:
	var file := ConfigFile.new()
	var found := SafeConfig.read(file, settings_path) == OK
	for action: String in ACTIONS:
		for device in Device.values():
			var code := str(file.get_value(SECTIONS[device], action, "")) if found else ""
			var event := _decode(code)
			_put(action, device, _default_events(action, device) if event == null else [event])
	changed.emit()


## Tuşu atar. Tuş başka eylemdeyse o eylem bunun eski tuşunu alır; hiçbir eylem tuşsuz kalmaz.
func bind(action: String, device: Device, event: InputEvent) -> void:
	var wanted := _decode(_encode(event))
	if wanted == null or device_of(wanted) != device:
		return
	var old := events_of(action, device)
	for other: String in ACTIONS:
		if other != action and events_of(other, device).any(func(e: InputEvent) -> bool: return _encode(e) == _encode(wanted)):
			_put(other, device, old)
	_put(action, device, [wanted])
	_save()
	changed.emit()


func reset() -> void:
	for action: String in ACTIONS:
		for device in Device.values():
			_put(action, device, _default_events(action, device))
	_save()
	changed.emit()


func device_of(event: InputEvent) -> Device:
	return Device.PAD if event is InputEventJoypadButton or event is InputEventJoypadMotion else Device.KEYBOARD


func events_of(action: String, device: Device) -> Array[InputEvent]:
	return InputMap.action_get_events(action).filter(func(e: InputEvent) -> bool: return device_of(e) == device)


## Eylemin tuşunun adı. Kemerin gamepad karşılığı atanmamışsa blokla birlikte yazılır.
func label(action: String, device: Device = Device.KEYBOARD) -> String:
	var events := events_of(action, device)
	if events.is_empty():
		return "%s + %s" % [label("block", device), tr(CHORDS[action])] if device == Device.PAD and action in CHORDS else "-"
	return _name(events[0])


## Yazıdaki {eylem} yerlerine tuş adını koyar.
func fill(text: String, device: Device = Device.KEYBOARD) -> String:
	if not text.contains("{"):
		return text
	var names := {}
	for action: String in ACTIONS:
		if text.contains("{%s}" % action):
			names[action] = label(action, device)
	return text.format(names)


## Atanabilir bir tuş basışı mı? Çubuk ve tetik ancak iyice itilince sayılır.
func is_bindable(event: InputEvent, device: Device) -> bool:
	if device_of(event) != device or event.is_echo():
		return false
	if event is InputEventJoypadMotion:
		return absf(event.axis_value) > 0.6
	return event.is_pressed() and _decode(_encode(event)) != null


func _default_events(action: String, device: Device) -> Array:
	return _defaults[action].filter(func(e: InputEvent) -> bool: return device_of(e) == device)


func _put(action: String, device: Device, events: Array) -> void:
	for event in events_of(action, device):
		InputMap.action_erase_event(action, event)
	for event: InputEvent in events:
		InputMap.action_add_event(action, event)


func _name(event: InputEvent) -> String:
	if event is InputEventJoypadButton:
		return tr(PAD_NAMES[event.button_index]) if event.button_index in PAD_NAMES else tr("Tuş %d") % event.button_index
	if event is InputEventJoypadMotion:
		return tr(AXIS_NAMES.get(_encode(event).substr(1), "Eksen"))
	if event is InputEventMouseButton:
		return tr(MOUSE_NAMES[event.button_index]) if event.button_index in MOUSE_NAMES else tr("Fare %d") % event.button_index
	var code: Key = event.physical_keycode
	if code in KEY_NAMES:
		return tr(KEY_NAMES[code])
	var shown := DisplayServer.keyboard_get_keycode_from_physical(code) if DisplayServer.get_name() != "headless" else code
	return OS.get_keycode_string(shown if shown != KEY_NONE else code)


## k: klavye (fiziksel tuş), m: fare, b: gamepad tuşu, a: çubuk ya da tetik ("a0-")
func _encode(event: InputEvent) -> String:
	if event is InputEventKey:
		return "k%d" % (event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode)
	if event is InputEventMouseButton:
		return "m%d" % event.button_index
	if event is InputEventJoypadButton:
		return "b%d" % event.button_index
	if event is InputEventJoypadMotion:
		return "a%d%s" % [event.axis, "+" if event.axis_value > 0.0 else "-"]
	return ""


func _decode(code: String) -> InputEvent:
	if code.length() < 2:
		return null
	var number := code.substr(1).to_int()
	match code[0]:
		"k":
			var key := InputEventKey.new()
			key.physical_keycode = number as Key
			key.device = -1
			return key if number > 0 else null
		"m":
			var click := InputEventMouseButton.new()
			click.button_index = number as MouseButton
			click.device = -1
			return click if number in MOUSE_NAMES else null
		"b":
			var button := InputEventJoypadButton.new()
			button.button_index = number as JoyButton
			button.device = -1
			return button
		"a":
			var motion := InputEventJoypadMotion.new()
			motion.axis = code[1].to_int() as JoyAxis
			motion.axis_value = -1.0 if code.ends_with("-") else 1.0
			motion.device = -1
			return motion
	return null


## Yalnızca varsayılandan farklı atamalar yazılır; öbür ayarlar korunur.
func _save() -> void:
	var file := ConfigFile.new()
	SafeConfig.read(file, settings_path)
	for device in Device.values():
		if file.has_section(SECTIONS[device]):
			file.erase_section(SECTIONS[device])
		for action: String in ACTIONS:
			var now := events_of(action, device).map(_encode)
			if now != _default_events(action, device).map(_encode) and not now.is_empty():
				file.set_value(SECTIONS[device], action, now[0])
	var error := SafeConfig.save(file, settings_path)
	if error != OK:
		push_error("Tuşlar yazılamadı: %s" % error_string(error))
