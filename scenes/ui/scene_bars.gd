class_name SceneBars
extends CanvasLayer
## Ara sahnelerin ortak çerçevesi (OT-159): üstte ince, altta geniş kara şerit. Bütün sözler ve adlar alttaki şeridin
## içinde, hep aynı yerde okunur; otun, zeminin ya da alp'in üstüne binmez. Boss girişleri (`BossIntro`) aynı ölçüyü kullanır.

const SCREEN := Vector2(480, 270)
const TOP := 28.0
const BOTTOM := 42.0
const READ_SPEED := 16.0 ## Saniyede okunan harf

var line := _make_label(&"SpeechLabel")
var title := _make_label(&"TitleLabel")

var _top := ColorRect.new()
var _bottom := ColorRect.new()
var _tweens: Dictionary[Label, Tween] = {}


func _init() -> void:
	layer = 3
	for bar: ColorRect in [_top, _bottom]:
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bar)
	_top.size = Vector2(SCREEN.x, TOP)
	_bottom.size = Vector2(SCREEN.x, BOTTOM)
	_top.position.y = -TOP
	_bottom.position.y = SCREEN.y
	add_child(line)
	add_child(title)


func open(instant := false) -> void:
	_slide(1.0, 0.0 if instant or UI.is_calm() else 0.7)


## Şeritler çekilir ve düğüm silinir.
func close() -> void:
	for label: Label in [line, title]:
		if _tweens.has(label):
			_tweens[label].kill()
		label.modulate.a = 0.0
	await _slide(0.0, 0.0 if UI.is_calm() else 0.5).finished
	queue_free()


## Söz belirir, okunacak kadar kalır, söner. `stay` verilmezse sözün boyuna göre.
func say(text: String, stay := 0.0) -> void:
	line.text = text
	_show(line, stay if stay > 0.0 else maxf(2.4, tr(text).length() / READ_SPEED))


func say_title(text: String, stay: float) -> void:
	title.text = UI.title_case(text)
	_show(title, stay)


func _show(label: Label, stay: float) -> void:
	if _tweens.has(label):
		_tweens[label].kill()
	var fade := 0.0 if UI.is_calm() else 0.5
	var tween := create_tween()
	tween.tween_property(label, "modulate:a", 1.0, fade)
	tween.tween_interval(stay)
	tween.tween_property(label, "modulate:a", 0.0, fade)
	_tweens[label] = tween


func _slide(share: float, seconds: float) -> Tween:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_top, "position:y", -TOP * (1.0 - share), seconds)
	tween.tween_property(_bottom, "position:y", SCREEN.y - BOTTOM * share, seconds)
	return tween


static func _make_label(kind: StringName) -> Label:
	var label := Label.new()
	label.theme_type_variation = kind
	label.modulate.a = 0.0
	place(label)
	return label


## Etiketi alt şeridin ortasına oturtur.
static func place(label: Label) -> void:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector2(0, SCREEN.y - BOTTOM)
	label.size = Vector2(SCREEN.x, BOTTOM)


## Şeritler kalkıkken (oyun sürerken) söylenen söz aynı yerde, keçe şeridin içinde okunur.
static func back_with_strip(label: Label, bar: ColorRect) -> void:
	place(label)
	var strip := PanelContainer.new()
	strip.theme_type_variation = &"StripPanel"
	strip.show_behind_parent = true
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.position = Vector2(28, 7)
	strip.size = Vector2(SCREEN.x - 56.0, BOTTOM - 14.0)
	label.add_child(strip)
	label.draw.connect(func() -> void: strip.self_modulate.a = 1.0 - bar.scale.y)
	label.get_tree().process_frame.connect(label.queue_redraw)
