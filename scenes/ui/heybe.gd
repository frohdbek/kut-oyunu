class_name Heybe
extends CanvasLayer
## Heybe: alp'in taşıdığı eşyalar. Oyun durmaz; açıkken oyuncu tuşlara tepki vermez.
## Silahlar iki yuvaya kuşanılır (F aralarında geçer), zırh tek yuvadır, takılar iki yuvaya takılır; hepsi ancak dururken değişir.

enum Tab { WEAPONS, ARMORS, TALISMANS, GOODS }

const TAB_NAMES: Array[String] = ["Silahlar", "Zırhlar", "Takılar", "Eşyalar"]
const SLOT_MARKS: Array[String] = ["I", "II"]
const SELECTED := Color(0.9, 0.72, 0.32)
const NORMAL := Color(0.79, 0.73, 0.62)
const FADED := Color(0.42, 0.42, 0.5)

@export var goods: Array[ItemData] = [] ## Eşyalar sekmesi; bulunanlar görünür
@export var hint_hold := 1.6 ## Uyarı yazısının kalma süresi, sn

var tab := Tab.WEAPONS
var index := 0
var items: Array[ItemData] = [] ## Açık sekmede görünen eşyalar

var _player: Player
var _hint_left := 0.0

@onready var tab_row: HBoxContainer = %TabRow
@onready var rows: VBoxContainer = %Rows
@onready var icon_rect: TextureRect = %Icon
@onready var name_label: Label = %Name
@onready var stats_label: Label = %Stats
@onready var description_label: Label = %Description
@onready var hint_label: Label = %Hint


func _ready() -> void:
	hide()


func bind(player: Player) -> void:
	_player = player
	player.died.connect(close)
	player.weapon_changed.connect(_refresh.unbind(1))
	player.armor_changed.connect(_refresh.unbind(1))
	player.talismans_changed.connect(_refresh)


func _process(delta: float) -> void:
	if not visible:
		return
	_hint_left -= delta
	if _hint_left <= 0.0:
		hint_label.text = _default_hint()


func _unhandled_input(event: InputEvent) -> void:
	if visible or not event.is_action_pressed(&"inventory"):
		return
	if get_tree().paused or ScreenFade.is_busy or _player == null or _player.is_dead():
		return
	get_viewport().set_input_as_handled()
	open()


func _input(event: InputEvent) -> void:
	if not visible or event.is_echo() and not _is_move(event):
		return
	var handled := true
	if event.is_action_pressed(&"inventory") or event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		close()
	elif event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"move_up"):
		select(index - 1)
	elif event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"move_down"):
		select(index + 1)
	elif event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"move_left"):
		show_tab(posmod(tab - 1, TAB_NAMES.size()))
	elif event.is_action_pressed(&"ui_right") or event.is_action_pressed(&"move_right"):
		show_tab(posmod(tab + 1, TAB_NAMES.size()))
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact"):
		use_selected()
	else:
		handled = false
	if handled:
		get_viewport().set_input_as_handled()


func open() -> void:
	_player.input_locked = true
	show()
	show_tab(tab)
	AudioManager.play(&"ui_select")


func close() -> void:
	if not visible:
		return
	hide()
	if _player != null:
		_player.input_locked = false


func show_tab(new_tab: int) -> void:
	if new_tab != tab:
		index = 0
		AudioManager.play(&"ui_move")
	tab = new_tab as Tab
	_refresh()


func select(new_index: int) -> void:
	if items.is_empty():
		return
	var clamped := clampi(new_index, 0, items.size() - 1)
	if clamped != index:
		index = clamped
		AudioManager.play(&"ui_move")
	_refresh()


func selected() -> ItemData:
	return items[index] if index < items.size() else null


## Seçili eşyayı kullanır: silahı kuşanılan yuvaya koyar, zırhı giyer, takıyı takar ya da çıkarır.
func use_selected() -> void:
	var item := selected()
	if item == null or item == _player.weapon or item == _player.armor:
		return
	if item is not WeaponData and item is not ArmorData and item is not TalismanData:
		return
	if not _player.can_interact():
		var kind := "Silah" if item is WeaponData else "Zırh" if item is ArmorData else "Takı"
		_show_hint("%s ancak dururken değişir" % kind)
		return
	if item is TalismanData:
		_toggle_talisman(item)
		return
	if item is WeaponData:
		_player.equip(item)
	else:
		_player.wear(item)
	AudioManager.play(&"equip")


func _toggle_talisman(talisman: TalismanData) -> void:
	if talisman in _player.worn_talismans():
		_player.take_off(talisman)
	elif not _player.put_on(talisman):
		_show_hint("İki takı yuvası dolu; önce birini çıkar")
		return
	AudioManager.play(&"equip")


func _tab_items() -> Array[ItemData]:
	var found: Array[ItemData] = []
	match tab:
		Tab.WEAPONS:
			found.assign(_player.owned_weapons())
		Tab.ARMORS:
			found.assign(_player.owned_armors())
		Tab.TALISMANS:
			found.assign(_player.owned_talismans())
		Tab.GOODS:
			found.assign(goods.filter(func(item: ItemData) -> bool: return item.is_owned()))
	return found


func _refresh() -> void:
	if not visible:
		return
	items = _tab_items()
	index = clampi(index, 0, maxi(items.size() - 1, 0))
	for i in tab_row.get_child_count():
		var label := tab_row.get_child(i) as Label
		label.add_theme_color_override(&"font_color", SELECTED if i == tab else FADED)
	for child in rows.get_children():
		child.queue_free()
	if items.is_empty():
		rows.add_child(_row("Boş", "", FADED))
	for i in items.size():
		rows.add_child(_row(items[i].display_name, _mark(items[i]), SELECTED if i == index else NORMAL))
	_show_details(selected())


func _row(text: String, mark: String, color: Color) -> Control:
	var row := HBoxContainer.new()
	var name_part := Label.new()
	name_part.text = text
	name_part.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_part.add_theme_color_override(&"font_color", color)
	var mark_part := Label.new()
	mark_part.text = mark
	mark_part.add_theme_color_override(&"font_color", color)
	row.add_child(name_part)
	row.add_child(mark_part)
	return row


## Satırın sağındaki yazı: silahın yuvası ya da eşyanın sayısı.
func _mark(item: ItemData) -> String:
	if item is WeaponData:
		var slot := GameManager.weapon_slots.find(item.id)
		if slot == -1:
			return ""
		return SLOT_MARKS[slot] + (" *" if item == _player.weapon else "")
	if item is ArmorData:
		return "*" if item == _player.armor else ""
	if item is TalismanData:
		var worn := GameManager.talisman_slots.find(item.id)
		return SLOT_MARKS[worn] if worn != -1 else ""
	return item.amount_text(_player)


func _show_details(item: ItemData) -> void:
	icon_rect.texture = item.icon if item != null else null
	name_label.text = item.display_name if item != null else ""
	description_label.text = item.description if item != null else ""
	stats_label.text = _stats(item)
	stats_label.visible = not stats_label.text.is_empty()


func _stats(item: ItemData) -> String:
	if item is TalismanData:
		return _talisman_stats(item)
	if item is ArmorData:
		var armor := item as ArmorData
		return "Savunma %d%%   %s" % [roundi(armor.defense * 100.0), ArmorData.WEIGHT_NAMES[armor.weight]]
	if item is not WeaponData:
		return ""
	var weapon := item as WeaponData
	var power := _player.hitbox.power
	var lines := "Hafif %d   Ağır %d" % [
		roundi(weapon.light_combo[0].damage * power), roundi(weapon.heavy_attack.damage * power)]
	if weapon.all_attacks().any(func(attack: AttackData) -> bool: return attack != null and attack.breaks_guard):
		lines += "   Kalkan yarar"
	return lines


func _talisman_stats(talisman: TalismanData) -> String:
	var parts: Array[String] = []
	if talisman.weapon_defense > 0.0:
		parts.append("Silaha ve oka %d%%" % roundi(talisman.weapon_defense * 100.0))
	if talisman.empty_body_defense > 0.0:
		parts.append("Ruhsuz beden %d%%" % roundi(talisman.empty_body_defense * 100.0))
	if talisman.critical_bonus > 0.0:
		parts.append("Kritik +%d%%" % roundi(talisman.critical_bonus / _player.weapon.critical_multiplier * 100.0))
	if talisman.kill_tin > 0.0:
		parts.append("Öldürünce Tin +%d" % roundi(talisman.kill_tin))
	if talisman.seals_spirit:
		parts.append("Ruh çıkamaz")
	return "   ".join(parts)


func _default_hint() -> String:
	match tab:
		Tab.WEAPONS, Tab.ARMORS:
			return "Enter: kuşan    A/D: sekme    Esc: kapat"
		Tab.TALISMANS:
			return "Enter: tak / çıkar    A/D: sekme    Esc: kapat"
	return "A/D: sekme    Esc: kapat"


func _show_hint(text: String) -> void:
	hint_label.text = text
	_hint_left = hint_hold


func _is_move(event: InputEvent) -> bool:
	for action: StringName in [&"ui_up", &"ui_down", &"move_up", &"move_down"]:
		if event.is_action(action):
			return true
	return false
