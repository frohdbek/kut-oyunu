class_name SceneSkip
extends CanvasLayer
## Ara sahneyi geçme (OT-163): etkileşim, zıplama ya da onay tuşu basılı tutulunca ekran kısa süre kararır, sahne kalanını
## o karanlıkta bitirir. Sahne beklemelerini `wait()` ile yapar: geçilince bütün beklemeler hemen döner, sahne kendi
## son hâlini kurar ve `done()` der. Sahneye basılı girilen tuş sayılmaz. İpucu ancak bir tuşa basılınca görünür.

signal skipped

const KEYS: Array[StringName] = [&"interact", &"jump", &"ui_accept"]
const HOLD := 0.9 ## Basılı tutma süresi, sn
const HINT_TIME := 2.4 ## İpucunun ekranda kalışı
const FADE := 0.25

var is_skipped := false

var _held := 0.0
var _hint_left := 0.0
var _is_armed := false
var _is_closing := false
var _black := ColorRect.new()
var _hint := Label.new()
var _ring := Control.new()


## Sahneyi oynatan düğüme takılır.
static func attach(host: Node) -> SceneSkip:
	var skip := SceneSkip.new()
	host.add_child(skip)
	return skip


func _init() -> void:
	layer = 40
	_black.color = Color(0.01, 0.01, 0.02, 0.0)
	_black.size = SceneBars.SCREEN
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_black)
	_hint.theme_type_variation = &"HintLabel"
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint.position = Vector2(300, 3)
	_hint.size = Vector2(150, 22)
	_hint.modulate.a = 0.0
	add_child(_hint)
	_ring.position = Vector2(464, 14)
	_ring.draw.connect(_draw_ring)
	_hint.add_child(_ring)
	_ring.position -= _hint.position


func _ready() -> void:
	UI.write(_hint, "{interact} basılı tut: Geç")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and not event is InputEventMouseMotion:
		_hint_left = HINT_TIME


func _process(delta: float) -> void:
	if is_skipped or _is_closing:
		return
	var is_down := KEYS.any(func(key: StringName) -> bool: return Input.is_action_pressed(key))
	if not is_down:
		_is_armed = true
	_held = _held + delta if is_down and _is_armed else maxf(_held - delta * 3.0, 0.0)
	_hint_left = HINT_TIME if is_down and _is_armed else _hint_left - delta
	_hint.modulate.a = move_toward(_hint.modulate.a, 1.0 if _hint_left > 0.0 else 0.0, delta * 5.0)
	_ring.queue_redraw()
	if _held >= HOLD:
		cut()


## Sahnenin beklemesi; sahne geçildiyse hemen döner.
func wait(seconds: float) -> void:
	var left := seconds
	while left > 0.0 and not is_skipped and is_inside_tree():
		await get_tree().process_frame
		if is_inside_tree() and not get_tree().paused:
			left -= get_process_delta_time()


## Sahne son hâlini kurdu: karanlık açılır, düğüm silinir.
func done() -> void:
	if _is_closing:
		return
	_is_closing = true
	_hint.hide()
	if _black.color.a > 0.0:
		var open := create_tween()
		open.tween_interval(0.12)
		open.tween_property(_black, "color:a", 0.0, FADE)
		await open.finished
	queue_free()


## Ekran kararır, sahne kalanını karanlıkta bitirir.
func cut() -> void:
	_is_closing = true
	_hint.hide()
	AudioManager.play(&"ui_back")
	var fade := create_tween()
	fade.tween_property(_black, "color:a", 1.0, 0.0 if UI.is_calm() else FADE)
	await fade.finished
	_is_closing = false
	is_skipped = true
	skipped.emit()


func _draw_ring() -> void:
	_ring.draw_arc(Vector2.ZERO, 5.0, 0.0, TAU, 20, Color(1, 1, 1, 0.22), 1.5)
	if _held > 0.0:
		_ring.draw_arc(Vector2.ZERO, 5.0, -PI * 0.5, -PI * 0.5 + TAU * minf(_held / HOLD, 1.0), 20, Color(1.0, 0.8, 0.4), 2.0)
