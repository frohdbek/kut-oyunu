class_name StepGuide
extends CanvasLayer
## Eşya isteyen yerde sıradaki adımı tek tek gösterir (OT-173): Heybe'yi aç, sekmeye geç, eşyayı seç, tak, kapat, kullan.
## Adım alp'in o anki durumundan bulunur, sırası bozulmaz. İlk bulunan silah, zırh, takı ve büyüde de bir kez öğretir.

const TAUGHT := "ders:"
const EVERY := 0.1 ## Adım bu aralıkla yeniden bulunur, sn
const LACK_TIME := 7.0 ## Eksik eşyanın sözü bir yaklaşmada bu kadar görünür, sn
const TEACH_DELAY := 2.6 ## Eşyanın kendi sözü okunsun diye, sn
const TOP := 62.0
const TOP_IN_BAG := 3.0 ## Heybe açıkken kutu onun üstünde durur

var note := "" ## Bölümün kendi dersi (ObaDersleri): eşya adımı yokken aynı kutuda yazılır

var _level: Level
var _player: Player
var _heybe: Heybe
var _lesson: ItemData ## Yeni bulunan, daha kuşanılmamış eşya
var _lesson_wait := 0.0
var _was_open := false
var _lack_left := LACK_TIME
var _left := 0.0
var _shown := ""

var _box := PanelContainer.new()
var _icon := TextureRect.new()
var _label := Label.new()


func setup(level: Level) -> void:
	_level = level
	_player = level.player
	_heybe = level.heybe
	layer = _heybe.layer + 1


func _ready() -> void:
	_box.theme_type_variation = &"StripPanel"
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.modulate.a = 0.0
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 6)
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_label.add_theme_font_size_override(&"font_size", 11)
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(_icon)
	row.add_child(_label)
	_box.add_child(row)
	add_child(_box)
	_box.add_to_group(UI.TIPS)


## Yeni bulunan eşya: türünün ilkiyse kuşanana kadar adımları göster.
func teach(item: ItemData) -> void:
	var kind := _kind(item)
	if kind.is_empty() or GameManager.has_flag(TAUGHT + kind) or _is_ready(item) or item is SpellData and not GameManager.knows_drum():
		return
	_lesson = item
	_lesson_wait = TEACH_DELAY
	_was_open = false


func _process(delta: float) -> void:
	_lesson_wait -= delta
	_left -= delta
	if _left > 0.0:
		return
	_left = EVERY
	_follow_lesson()
	_show(_find_step())


func _follow_lesson() -> void:
	if _lesson == null:
		return
	var closed := _was_open and not _heybe.visible
	_was_open = _heybe.visible
	if _is_ready(_lesson) and not _heybe.visible or closed:
		GameManager.set_flag(TAUGHT + _kind(_lesson)) # Kuşandı ya da bakıp bıraktı
		_lesson = null


## [simge, söz]; gösterilecek bir şey yoksa boş dizi.
func _find_step() -> Array:
	if _player.is_dead() or not _level.hud.visible or _player.input_locked and not _heybe.visible or get_tree().paused or _level.hud.title_label.visible and not _heybe.visible:
		return []
	var ask := _nearest()
	if ask == null:
		_lack_left = LACK_TIME
		return [_lesson, _equip_step(_lesson)] if _lesson != null and _lesson_wait <= 0.0 else [null, note] if not note.is_empty() and not _heybe.visible else []
	if ask.item != null and not ask.lack.is_empty() and not ask.item.is_owned() or ask.item is SpellData and not GameManager.knows_drum():
		_lack_left -= EVERY
		return [ask.item, ask.lack] if _lack_left > 0.0 and not _heybe.visible else []
	if ask.item == null or ask.item is GoodsData:
		return [ask.item, ask.use] if not _heybe.visible else []
	var fits: bool = ask.fits.call() if ask.fits.is_valid() else _is_ready(ask.item)
	var step := "{interact}: önce attan in" if _player.horse != null else _equip_step(ask.item) if not fits or _heybe.visible else ""
	if step.is_empty() and ask.item is SpellData:
		step = _spell_step(ask.item)
	if not _heybe.visible and not fits and _player.horse == null:
		step = (tr(ask.why) + " " + tr(step)).strip_edges()
	return [ask.item, step if not step.is_empty() else ask.use]


func _nearest() -> ItemAsk:
	for asker: Node in get_tree().get_nodes_in_group(&"item_asks"):
		var ask: ItemAsk = asker.ask(_player)
		if ask != null:
			return ask
	return null


func _equip_step(item: ItemData) -> String:
	if not _heybe.visible:
		return "" if _is_ready(item) else "{inventory}: Heybe'yi aç"
	if _is_ready(item):
		return tr("%s: Heybe'yi kapat") % UI.menu_key("back")
	var tab := _tab(item)
	if _heybe.tab != tab:
		return tr("%s: %s sekmesine geç") % [UI.menu_key("tab"), tr(Heybe.TAB_NAMES[tab])]
	if _heybe.selected() != item:
		var is_full := item is SpellData and not GameManager.spell_slots.has("") or item is TalismanData and not GameManager.talisman_slots.has("")
		if is_full and _heybe.selected() != null and _is_ready(_heybe.selected()):
			return tr("Yuvalar dolu. %s: bunu çıkar, yer açılsın") % UI.menu_key("accept")
		return tr("%s: %s satırına gel") % [UI.menu_key("move"), tr(item.display_name)]
	return "%s: %s" % [UI.menu_key("accept"), tr("giy" if item is ArmorData else "kuşan" if item is WeaponData else "yuvaya tak")]


## Yuvadaki büyü elde değilse öne getirilir; Tin ve bekleme de söylenir.
func _spell_step(item: SpellData) -> String:
	if _player.spell != item:
		return tr("{switch_spell}: %s öne gelene kadar bas") % tr(item.display_name)
	if _player.state_machine.current.name != &"Cast" and _player.tin.current < _player.spell_cost(item) * maxi(item.beats, 1):
		return "Tin yetmiyor. Bekle, kendiliğinden dolar"
	return ""


func _is_ready(item: ItemData) -> bool:
	if item is WeaponData:
		return item.id in GameManager.weapon_slots
	if item is ArmorData:
		return _player.armor == item
	if item is TalismanData:
		return item.id in GameManager.talisman_slots
	return item is SpellData and item.id in GameManager.spell_slots


func _kind(item: ItemData) -> String:
	return "silah" if item is WeaponData else "zirh" if item is ArmorData else "taki" if item is TalismanData else "buyu" if item is SpellData else ""


func _tab(item: ItemData) -> Heybe.Tab:
	return Heybe.Tab.WEAPONS if item is WeaponData else Heybe.Tab.ARMORS if item is ArmorData else Heybe.Tab.TALISMANS if item is TalismanData else Heybe.Tab.SPELLS


func _show(step: Array) -> void:
	var text := UI.fill(step[1]) if not step.is_empty() else ""
	var top := TOP_IN_BAG if _heybe.visible else TOP
	if text != _shown:
		_shown = text
		if not text.is_empty():
			_icon.texture = (step[0] as ItemData).icon if step[0] != null else null
			_icon.visible = _icon.texture != null
			_label.text = text
			_box.reset_size()
			AudioManager.play(&"ui_move")
		create_tween().tween_property(_box, "modulate:a", 0.0 if text.is_empty() else 1.0, 0.0 if UI.is_calm() else 0.18)
	_box.position = Vector2(roundf((480.0 - _box.size.x) * 0.5), top)
