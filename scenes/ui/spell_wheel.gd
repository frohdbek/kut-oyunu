class_name SpellWheel
extends Control
## Davul çemberi: büyü değiştirme tuşu basılı tutulunca açılır. Altı büyü davulun kasnağında dizilir, dünya
## ağırlaşır; yön tuşlarıyla seçilen büyü tuş bırakılınca seçili yuvaya girer. Öğrenilmemiş büyü karanlıktır.

const DRUM := preload("res://assets/ui/frames/davul_cember.png")
const SLOT := preload("res://assets/ui/frames/davul_yuva_secili.png")
const REACH := 54.0 ## Büyülerin çember yarıçapı, px
const SLOWNESS := 0.18 ## Çember açıkken dünyanın hızı

var picked: SpellData

var _player: Player
var _open_for := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()


func bind(player: Player) -> void:
	_player = player
	player.wheel_requested.connect(open)


func open() -> void:
	if visible or _player.input_locked:
		return
	_player.input_locked = true
	picked = _player.spell
	_open_for = 0.0
	GameFeel.slow_hold = SLOWNESS
	(get_parent() as HUD).subtitle_label.hide() # Büyünün açıklaması aynı yere yazılır
	show()
	modulate.a = 1.0 if UI.is_calm() else 0.0
	AudioManager.play(&"ui_open")


## chooses kapalıysa seçim değişmez (alp öldü).
func close(chooses := true) -> void:
	if not visible:
		return
	hide()
	GameFeel.slow_hold = 1.0
	_player.input_locked = false
	if chooses and picked != null and picked != _player.spell:
		_player.choose_spell(picked)
		AudioManager.play(&"ui_select")


func _exit_tree() -> void:
	if visible:
		GameFeel.slow_hold = 1.0


## Açıkken basılan tuşlar Heybe'yi, haritayı ve duraklatmayı açmaz.
func _input(event: InputEvent) -> void:
	if visible and (event is InputEventKey or event is InputEventJoypadButton):
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return
	if _player.is_dead():
		close(false)
		return
	if not Input.is_action_pressed(&"switch_spell"):
		close()
		return
	_open_for += delta
	modulate.a = 1.0 if UI.is_calm() else clampf(_open_for / 0.1, 0.0, 1.0)
	var wish := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if wish.length() > 0.5:
		_point(wish)
	queue_redraw()


## Yöne en yakın öğrenilmiş büyüyü seçer.
func _point(wish: Vector2) -> void:
	var best := picked
	var nearest := 0.35
	for i in _player.spells.size():
		var item := _player.spells[i]
		var closeness := wish.normalized().dot(direction(i))
		if item.is_owned() and closeness > nearest:
			nearest = closeness
			best = item
	if best != picked:
		picked = best
		AudioManager.play(&"ui_move")


## Büyünün çemberdeki yönü: ilki yukarıda, sıra sağa döner.
func direction(index: int) -> Vector2:
	return Vector2.from_angle(-PI * 0.5 + TAU * index / _player.spells.size())


func _draw() -> void:
	if _player == null:
		return
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.06, 0.45))
	var center := Vector2(size.x * 0.5, size.y * 0.46).round()
	draw_texture(DRUM, center - Vector2(DRUM.get_size()) * 0.5)
	for i in _player.spells.size():
		var item := _player.spells[i]
		var at := (center + direction(i) * REACH).round()
		var is_picked := item == picked
		if not item.is_owned():
			draw_circle(at, 10.0, Color(0.04, 0.03, 0.07, 0.75))
			SpellSlots.write(self, font, at + Vector2(-10, 3), "?", Color(0.5, 0.45, 0.45), 20.0)
			continue
		var plate := Vector2(SLOT.get_size()) * (1.2 if is_picked else 1.0)
		draw_texture_rect(SLOT, Rect2(at - plate * 0.5, plate), false, Color.WHITE if is_picked else Color(0.55, 0.5, 0.55))
		var icon := 24.0 if is_picked else 18.0
		draw_texture_rect(item.icon, Rect2(at - Vector2(icon, icon) * 0.5, Vector2(icon, icon)), false, Color.WHITE if is_picked else Color(0.7, 0.7, 0.78))
		var slot := GameManager.spell_slots.find(item.id)
		if slot != -1:
			SpellSlots.write(self, font, at + Vector2(7, -6), str(slot + 1), Color(0.83, 0.66, 0.31))
	if picked != null:
		SpellSlots.write(self, font, center + Vector2(-60, 0), picked.display_name, Color(0.99, 0.94, 0.84), 120.0, 11)
		SpellSlots.write(self, font, center + Vector2(-60, 11), tr("%d Tin  ·  %d sn") % [roundi(_player.spell_cost(picked)), roundi(picked.cooldown)], Color(0.62, 0.84, 1.0), 120.0)
		var about := tr(picked.description)
		var line := UI.fill(about.get_slice("\n\n", about.get_slice_count("\n\n") - 1))
		draw_multiline_string_outline(font, Vector2(size.x * 0.5 - 150, size.y - 44), line, HORIZONTAL_ALIGNMENT_CENTER, 300, 9, 3, 3, Color(0.03, 0.03, 0.07))
		draw_multiline_string(font, Vector2(size.x * 0.5 - 150, size.y - 44), line, HORIZONTAL_ALIGNMENT_CENTER, 300, 9, 3, Color(0.86, 0.83, 0.78))
