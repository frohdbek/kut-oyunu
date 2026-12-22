class_name Belt
extends Control
## Kemer: dört hızlı kullanım yuvası. HUD'da ve Heybe'nin Eşyalar sekmesinde çizilir.
## Yuvada eşyanın simgesi, sayısı ve tuşu durur; biten eşya yerini korur, soluk görünür.

const SLOT := preload("res://assets/ui/frames/slot.png")
const PAD_KEYS: Array[String] = ["↑", "→", "↓", "←"]

@export var step := 21 ## Yuvaların arası, px
@export var icon_size := 16.0
@export var flash_time := 0.35

var _flash: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _flash_color := Color.WHITE


func _ready() -> void:
	custom_minimum_size = Vector2(step * GameManager.QUICK_SLOTS, SLOT.get_height())
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	GameManager.goods_changed.connect(queue_redraw)
	UI.device_changed.connect(queue_redraw)
	Keys.changed.connect(queue_redraw)


## Kullanılan yuva altın, kullanılamayan kızıl çakar.
func flash(slot: int, is_used: bool) -> void:
	_flash_color = Color(1.0, 0.85, 0.45) if is_used else Color(0.95, 0.25, 0.2)
	_flash[slot] = flash_time
	queue_redraw()


func _process(delta: float) -> void:
	for slot in _flash.size():
		if _flash[slot] > 0.0:
			_flash[slot] -= delta
			queue_redraw()


func _draw() -> void:
	var font := get_theme_default_font()
	for slot in GameManager.QUICK_SLOTS:
		var at := Vector2(slot * step, 0.0)
		var item := ConsumableData.find(GameManager.quick_slots[slot])
		var count := item.count() if item != null else 0
		draw_texture(SLOT, at, Color.WHITE if item != null else Color(1, 1, 1, 0.55))
		if item != null:
			var pad := (Vector2(SLOT.get_size()) - Vector2(icon_size, icon_size)) * 0.5
			draw_texture_rect(item.icon, Rect2(at + pad, Vector2(icon_size, icon_size)), false,
					Color.WHITE if count > 0 else Color(0.4, 0.4, 0.5, 0.5))
			_write(font, at + Vector2(0.0, 19.0), str(count), HORIZONTAL_ALIGNMENT_RIGHT, Color(0.96, 0.9, 0.78))
		var key := _key(slot)
		_write(font, at + Vector2(2.0, 7.0), key, HORIZONTAL_ALIGNMENT_LEFT, Color(0.83, 0.66, 0.31))
		if _flash[slot] > 0.0:
			draw_rect(Rect2(at + Vector2.ONE, Vector2(SLOT.get_size()) - Vector2(2, 2)),
					Color(_flash_color, 0.6 * _flash[slot] / flash_time))


## Gamepad'de kemerin kendi tuşu atanmamışsa blokla basılan yön tuşunun oku.
func _key(slot: int) -> String:
	var action := "quick_%d" % (slot + 1)
	if UI.device == UI.Device.PAD and Keys.events_of(action, Keys.Device.PAD).is_empty():
		return PAD_KEYS[slot]
	return UI.key(action).left(4)


func _write(font: Font, at: Vector2, text: String, side: HorizontalAlignment, color: Color) -> void:
	var width := SLOT.get_width() - 1.0 if side == HORIZONTAL_ALIGNMENT_RIGHT else -1.0
	draw_string_outline(font, at, text, side, width, 7, 3, Color(0.03, 0.03, 0.07))
	draw_string(font, at, text, side, width, 7, color)
