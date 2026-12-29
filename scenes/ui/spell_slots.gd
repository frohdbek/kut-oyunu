class_name SpellSlots
extends Control
## Büyü yuvaları: kemerin sağında üç küçük davul. Seçili olan büyük ve altın kenarlıdır; altında Tin bedeli yazar.
## Tin yetmeyince söner, Aldaçı susturunca üstüne çizgi iner. Davul bulunmadan görünmez; bulununca vuruş vuruş belirir.

const ROUND := preload("res://assets/ui/frames/davul_yuva.png")
const CHOSEN := preload("res://assets/ui/frames/davul_yuva_secili.png")
const NAME_TIME := 1.6 ## Seçilen büyünün adı bu kadar görünür, sn
const BEAT_GAP := 0.5 ## Açılıştaki davul vuruşlarının arası, sn
const DRUMS: Array[StringName] = [&"kam_davul", &"kam_davul_orta", &"kam_davul_kalin"]

@export var step := 25 ## Yuva merkezlerinin arası, px

var _player: Player
var _name_left := 0.0
var _shown_slot := -1
var _beats := GameManager.SPELL_SLOTS ## Açılışta çalınan vuruş: bu kadar yuva görünür
var _beat_left := 0.0
var _pop: Array[float] = [0.0, 0.0, 0.0]
var _refused := 0.0
var _is_silenced := false
var _was_poor := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	UI.device_changed.connect(queue_redraw)
	Keys.changed.connect(queue_redraw)


func bind(player: Player) -> void:
	_player = player
	player.spells_changed.connect(refresh)
	player.spell_waiting.connect(_refuse.unbind(1))
	player.spell_ready.connect(_announce)
	player.talismans_changed.connect(refresh)
	player.armor_changed.connect(refresh.unbind(1))
	visible = _is_open()
	refresh()
	_name_left = 0.0


## Alınan davul yuvaları açar: davul üç kez çalar, her vuruşta bir yuva belirir.
func refresh() -> void:
	if not visible and _is_open():
		show()
		_beats = 0
		_beat_left = 0.35
	if _shown_slot != chosen_slot():
		_shown_slot = chosen_slot()
		_name_left = NAME_TIME
	queue_redraw()


## Beklemesi süren büyüye basınca yuva kızıl çakar.
func _refuse() -> void:
	_refused = 0.3
	AudioManager.play(&"ui_move")


## Beklemesi biten yuva kısa bir an büyüyüp parlar.
func _announce(id: String) -> void:
	var slot := GameManager.spell_slots.find(id)
	if slot != -1:
		_pop[slot] = 0.6
		queue_redraw()


func is_revealing() -> bool:
	return _beats < GameManager.SPELL_SLOTS


## Seçili büyünün bedeli; büyü yoksa boş.
func cost_text() -> String:
	return str(roundi(_player.spell_cost(_player.spell))) if _player != null and _player.spell != null else ""


func chosen_slot() -> int:
	return GameManager.spell_slots.find(_player.spell.id) if _player.spell != null else GameManager.active_spell


func _is_open() -> bool:
	return GameManager.knows_drum() and not _player.owned_spells().is_empty()


func _process(delta: float) -> void:
	if not visible:
		return
	var is_dirty := _name_left > 0.0 or _refused > 0.0 or not _player.spell_waits.is_empty()
	_refused -= delta
	_name_left -= delta
	if is_revealing():
		_beat_left -= delta
		if _beat_left <= 0.0:
			_pop[_beats] = 1.0
			AudioManager.play(DRUMS[_beats])
			GameFeel.shake(1.0 + _beats)
			_beats += 1
			_beat_left = BEAT_GAP
	for slot in _pop.size():
		if _pop[slot] > 0.0:
			_pop[slot] = maxf(_pop[slot] - delta * 2.5, 0.0)
			is_dirty = true
	var silenced := get_tree().get_nodes_in_group(&"spell_silencers").any(
			func(node: Node) -> bool: return node.silences(_player.global_position))
	var poor := _player.spell != null and _player.tin.current < _player.spell_cost(_player.spell)
	if is_dirty or silenced != _is_silenced or poor != _was_poor:
		_is_silenced = silenced
		_was_poor = poor
		queue_redraw()


func _draw() -> void:
	if _player == null:
		return
	var font := get_theme_default_font()
	var chosen := chosen_slot()
	for slot in _beats:
		var item := _player.slot_spell(slot)
		var is_chosen := slot == chosen and item != null
		var center := Vector2(14 + slot * step, 14)
		var plate: Texture2D = CHOSEN if is_chosen else ROUND
		var size := Vector2(plate.get_size()) * (1.0 + (0.0 if UI.is_calm() else _pop[slot] * 0.5))
		var tone := Color.WHITE if item != null else Color(1, 1, 1, 0.5)
		draw_texture_rect(plate, Rect2((center - size * 0.5).round(), size), false, tone)
		if item == null:
			continue
		var poor := _player.tin.current < _player.spell_cost(item)
		var icon := 18.0 if is_chosen else 14.0
		draw_texture_rect(item.icon, Rect2(center - Vector2(icon, icon) * 0.5, Vector2(icon, icon)), false,
				Color(0.42, 0.42, 0.55, 0.65) if poor or _is_silenced else Color.WHITE if is_chosen else Color(0.92, 0.92, 0.96))
		var wait: float = _player.spell_waits.get(item.id, 0.0)
		if wait > 0.0:
			_draw_wait(center, plate.get_width() * 0.5 - 2.0, clampf(wait / item.cooldown, 0.0, 1.0), is_chosen and _refused > 0.0)
			write(self, font, center + Vector2(-10, 3), str(ceili(wait)), Color(0.96, 0.9, 0.78), 20.0)
		if _is_silenced:
			draw_line(center + Vector2(-9, 9), center + Vector2(9, -9), Color(0.05, 0.02, 0.06), 4.0)
			draw_line(center + Vector2(-9, 9), center + Vector2(9, -9), Color(0.78, 0.2, 0.22), 2.0)
		if is_chosen:
			write(self, font, center + Vector2(-16, 22), UI.key("spell"), Color(0.83, 0.66, 0.31))
			write(self, font, center + Vector2(-6, 22), cost_text(), Color(0.95, 0.45, 0.4) if poor else Color(0.62, 0.84, 1.0), 20.0)
			if _name_left > 0.0 and not is_revealing():
				write(self, font, Vector2(step * GameManager.SPELL_SLOTS + 6, 17), item.display_name,
						Color(0.96, 0.9, 0.78, clampf(_name_left * 3.0, 0.0, 1.0)))


## Bekleme: kalan süre kadar koyu dilim davulun yüzünü örter, saat yönünde açılır.
func _draw_wait(center: Vector2, radius: float, ratio: float, is_refused: bool) -> void:
	var points := PackedVector2Array([center])
	var pieces := maxi(ceili(24 * ratio), 1)
	for i in pieces + 1:
		points.append(center + Vector2.from_angle(-PI * 0.5 - TAU * ratio * i / pieces) * radius)
	if ratio > 0.01:
		draw_colored_polygon(points, Color(0.5, 0.06, 0.08, 0.75) if is_refused else Color(0.02, 0.02, 0.06, 0.72))


## Koyu çevreli küçük yazı; width verilirse ortalanır.
static func write(on: CanvasItem, font: Font, at: Vector2, text: String, color: Color, width := -1.0, size := 9) -> void:
	text = TranslationServer.translate(text)
	var side := HORIZONTAL_ALIGNMENT_LEFT if width < 0.0 else HORIZONTAL_ALIGNMENT_CENTER
	on.draw_string_outline(font, at, text, side, width, size, 3, Color(0.03, 0.03, 0.07, color.a))
	on.draw_string(font, at, text, side, width, size, color)
