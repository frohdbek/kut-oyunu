class_name Heybe
extends CanvasLayer
## Heybe: alp'in taşıdığı eşyalar. Oyun durmaz; açıkken oyuncu tuşlara tepki vermez.
## Silahlar iki yuvaya kuşanılır (F aralarında geçer), zırh tek yuvadır, takılar iki yuvaya takılır; hepsi ancak dururken değişir.
## Solda sekmenin eşyaları (simge, ad, yuva işareti), sağda seçilenin büyük simgesi, durumu, sayıları ve hikâyesi.

enum Tab { WEAPONS, ARMORS, TALISMANS, GOODS, SPELLS }

const TAB_NAMES: Array[String] = ["Silahlar", "Zırhlar", "Takılar", "Eşyalar", "Kam"]
const SLOT_MARKS: Array[String] = ["I", "II", "III"]
const EQUIPPED := preload("res://assets/ui/frames/equipped.png")
const ROW_HEIGHT := 26

@export var goods: Array[ItemData] = [] ## Eşyalar sekmesi; bulunanlar görünür
@export var hint_hold := 1.6 ## Uyarı yazısının kalma süresi, sn

var tab := Tab.WEAPONS
var index := 0
var items: Array[ItemData] = [] ## Açık sekmede görünen eşyalar

var _player: Player
var _hint_left := 0.0

@onready var panel: Control = $Center
@onready var tab_row: HBoxContainer = %TabRow
@onready var rows: VBoxContainer = %Rows
@onready var icon_rect: TextureRect = %Icon
@onready var name_label: Label = %Name
@onready var status_label: Label = %Status
@onready var stats_label: Label = %Stats
@onready var description_label: Label = %Description
@onready var hint_label: Label = %Hint
@onready var scroll: ScrollContainer = %Scroll
@onready var belt_row: Control = %BeltRow


func _ready() -> void:
	hide()
	for i in tab_row.get_child_count():
		(tab_row.get_child(i) as Button).pressed.connect(show_tab.bind(i))
	UI.device_changed.connect(func() -> void: hint_label.text = _default_hint())
	UI.language_changed.connect(_refresh)


func bind(player: Player) -> void:
	_player = player
	player.died.connect(close)
	player.weapon_changed.connect(_refresh.unbind(1))
	player.armor_changed.connect(_refresh.unbind(1))
	player.talismans_changed.connect(_refresh)
	player.spells_changed.connect(_refresh)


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
		AudioManager.play(&"ui_back")
		close()
	elif tab == Tab.GOODS and _belt_key(event) != -1:
		put_in_belt(_belt_key(event))
	elif event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"move_up"):
		select(index - 1)
	elif event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"move_down"):
		select(index + 1)
	elif event.is_action_pressed(&"ui_tab_prev") or event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"move_left"):
		show_tab(posmod(tab - 1, TAB_NAMES.size()))
	elif event.is_action_pressed(&"ui_tab_next") or event.is_action_pressed(&"ui_right") or event.is_action_pressed(&"move_right"):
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
	UI.pop_in(panel)
	AudioManager.play(&"ui_open")


func close() -> void:
	if not visible:
		return
	hide()
	if _player != null:
		_player.input_locked = false
		_player.prepare_look(null)


func show_tab(new_tab: int) -> void:
	if new_tab != tab:
		index = 0
		AudioManager.play(&"ui_tab")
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
	if item is ConsumableData:
		_consume(item)
		return
	if item is not WeaponData and item is not ArmorData and item is not TalismanData and item is not SpellData:
		return
	if not _player.can_interact():
		var kind := "Silah" if item is WeaponData else "Zırh" if item is ArmorData else "Büyü" if item is SpellData else "Takı"
		_show_hint(tr("%s ancak dururken değişir") % tr(kind))
		return
	if item is TalismanData:
		_toggle_talisman(item)
		return
	if item is SpellData:
		_toggle_spell(item)
		return
	if item is WeaponData:
		_player.equip(item)
	else:
		_player.wear(item)
	AudioManager.play(&"equip")


## Sarf eşyası yalnızca dururken kullanılır; biterse satırı düşer.
func _consume(item: ConsumableData) -> void:
	if not _player.can_interact():
		_show_hint("Ancak dururken kullanılır")
		return
	if item.use(_player):
		_show_hint(tr("%s kullanıldı") % tr(item.display_name))
		_refresh()


## 1-4 seçili eşyayı o yuvaya koyar ya da çıkarır; K (gamepad Y) ilk boş yuvayı kullanır.
func _belt_key(event: InputEvent) -> int:
	for slot in Player.QUICK.size():
		if event.is_action_pressed(Player.QUICK[slot]):
			return slot
	return GameManager.QUICK_SLOTS if event.is_action_pressed(&"heavy_attack") else -1


func put_in_belt(slot: int) -> void:
	var item := selected() as ConsumableData
	if item == null or not item.usable:
		_show_hint("Kemere yalnızca kullanılan eşya girer")
		return
	if slot == GameManager.QUICK_SLOTS:
		slot = GameManager.quick_slots.find(item.id)
		if slot == -1:
			slot = GameManager.quick_slots.find("")
		if slot == -1:
			_show_hint("Kemer dolu; 1-4 ile yuvayı seç ya da birini çıkar")
			return
	GameManager.toggle_quick(slot, item.id)
	AudioManager.play(&"equip")


func _toggle_talisman(talisman: TalismanData) -> void:
	if talisman in _player.worn_talismans():
		_player.take_off(talisman)
	elif not _player.put_on(talisman):
		_show_hint("İki takı yuvası dolu; önce birini çıkar")
		return
	AudioManager.play(&"equip")


func _toggle_spell(spell: SpellData) -> void:
	if spell.id in GameManager.spell_slots:
		_player.take_spell(spell)
	elif not _player.put_spell(spell):
		_show_hint("Üç büyü yuvası dolu; önce birini çıkar")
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
			found.assign(goods.filter(func(item: ItemData) -> bool: return item.is_owned())\
					.map(func(item: ItemData) -> ItemData: return (item as GoodsData).shown() if item is GoodsData else item))
		Tab.SPELLS:
			found.assign(_player.owned_spells())
	return found


func _refresh() -> void:
	if not visible:
		return
	items = _tab_items()
	index = clampi(index, 0, maxi(items.size() - 1, 0))
	for i in tab_row.get_child_count():
		(tab_row.get_child(i) as Button).set_pressed_no_signal(i == tab)
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	if items.is_empty():
		var empty := Label.new()
		empty.text = "Heybenin bu gözü boş."
		empty.theme_type_variation = &"FadedLabel"
		empty.add_theme_font_size_override(&"font_size", 9)
		rows.add_child(empty)
	for i in items.size():
		rows.add_child(_row(items[i], i == index))
	belt_row.visible = tab == Tab.GOODS
	_keep_in_view.call_deferred()
	_show_details(selected())
	if _player != null and visible:
		_player.prepare_look(selected())


## Uzun listede seçili satır görünür kalır.
func _keep_in_view() -> void:
	if index < rows.get_child_count():
		scroll.ensure_control_visible(rows.get_child(index))


## Bir eşya satırı: seçiliyse altın toka çerçevesinde; kuşanılansa sağında toka rozeti ve yuvası.
func _row(item: ItemData, is_selected: bool) -> Control:
	var row := Button.new()
	row.focus_mode = Control.FOCUS_NONE
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.toggle_mode = true
	row.set_pressed_no_signal(is_selected)
	row.icon = item.icon
	row.text = item.display_name
	row.alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.add_theme_font_size_override(&"font_size", 10)
	row.custom_minimum_size.y = ROW_HEIGHT
	row.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	for side: StringName in [&"normal", &"hover", &"disabled"]:
		row.add_theme_stylebox_override(side, StyleBoxEmpty.new())
	row.add_theme_constant_override(&"h_separation", 4)
	var mark := _mark(item)
	if not mark.is_empty() or _is_worn(item):
		var tag := HBoxContainer.new()
		tag.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
		tag.offset_left = -44.0
		tag.offset_right = -5.0
		tag.offset_top = -6.0
		tag.offset_bottom = 6.0
		tag.alignment = BoxContainer.ALIGNMENT_END
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.add_theme_constant_override(&"separation", 2)
		if _is_worn(item):
			var badge := TextureRect.new()
			badge.texture = EQUIPPED
			badge.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			tag.add_child(badge)
		if not mark.is_empty():
			var label := Label.new()
			label.text = mark.trim_suffix(" *")
			label.theme_type_variation = &"HeaderLabel" if _is_worn(item) else &"StatLabel"
			label.add_theme_font_size_override(&"font_size", 9)
			tag.add_child(label)
		row.add_child(tag)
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
	if item is SpellData:
		var at := GameManager.spell_slots.find(item.id)
		return SLOT_MARKS[at] if at != -1 else ""
	if item is TalismanData:
		var worn := GameManager.talisman_slots.find(item.id)
		return SLOT_MARKS[worn] if worn != -1 else ""
	return item.amount_text(_player)


## Kuşanılan: eldeki silah, giyilen zırh, takılı takı.
func _is_worn(item: ItemData) -> bool:
	if item is WeaponData:
		return item == _player.weapon
	if item is ArmorData:
		return item == _player.armor
	if item is TalismanData:
		return GameManager.talisman_slots.has(item.id)
	if item is SpellData:
		return GameManager.spell_slots.has(item.id)
	return false


func _show_details(item: ItemData) -> void:
	icon_rect.texture = item.icon if item != null else null
	name_label.text = item.display_name if item != null else ""
	description_label.text = UI.fill(item.description) if item != null else ""
	status_label.text = _status(item)
	stats_label.text = _stats(item)
	stats_label.visible = not stats_label.text.is_empty()


func _status(item: ItemData) -> String:
	if item == null:
		return ""
	if item is WeaponData:
		var slot := GameManager.weapon_slots.find(item.id)
		if item == _player.weapon:
			return tr("Elde  ·  %s. yuva") % SLOT_MARKS[slot]
		return tr("%s. yuvada") % SLOT_MARKS[slot] if slot != -1 else "Heybede"
	if item is ArmorData:
		return "Giyili" if item == _player.armor else "Heybede"
	if item is SpellData:
		var at := GameManager.spell_slots.find(item.id)
		if not GameManager.knows_drum():
			return "Öğrenildi  ·  davulun yok"
		return tr("Takılı  ·  %s. yuva") % SLOT_MARKS[at] if at != -1 else "Öğrenildi"
	if item is TalismanData:
		var worn := GameManager.talisman_slots.find(item.id)
		return tr("Takılı  ·  %s. yuva") % SLOT_MARKS[worn] if worn != -1 else "Heybede"
	var amount := item.amount_text(_player)
	return tr("Sayı: %s") % amount if not amount.is_empty() else ""


func _stats(item: ItemData) -> String:
	if item is TalismanData:
		return _talisman_stats(item)
	if item is ArmorData:
		var armor := item as ArmorData
		var worn := tr("Savunma %d%%\n%s") % [roundi(armor.defense * 100.0), tr(ArmorData.WEIGHT_NAMES[armor.weight])]
		if armor.spell_cost_cut > 0.0:
			worn += tr("\nBüyü bedeli -%d%%") % roundi(armor.spell_cost_cut * 100.0)
		if armor.spirit_drain_cut > 0.0:
			worn += tr("\nRuh Tin'i %d%% yavaş harcar") % roundi(armor.spirit_drain_cut * 100.0)
		return worn
	if item is ConsumableData:
		return _consumable_stats(item)
	if item is SpellData:
		return tr("Tin %d     Bekleme %d sn") % [roundi(_player.spell_cost(item)), roundi(item.cooldown)]
	if item is not WeaponData:
		return ""
	var weapon := item as WeaponData
	var level := GameManager.weapon_level(weapon.id)
	var power := _player.hitbox.power / _player.weapon_power() * (1.0 + level * _player.stats.upgrade_damage)
	var lines := (tr("Kademe +%d\n") % level if level > 0 else "") + tr("Hafif %d   Ağır %d") % [
		roundi(weapon.light_combo[0].damage * power), roundi(weapon.heavy_attack.damage * power)]
	if weapon.light_combo[0].projectile != null:
		lines += tr("\nOk %d, bezirgan satar") % _player.arrows
	if weapon.all_attacks().any(func(attack: AttackData) -> bool: return attack != null and attack.breaks_guard):
		lines += tr("\nKalkan yarar")
	return lines


func _consumable_stats(item: ConsumableData) -> String:
	var parts: Array[String] = []
	if item.heal > 0.0:
		parts.append(tr("Can +%d") % roundi(item.heal))
	if item.heal_over > 0.0:
		parts.append(tr("Can +%d, %d sn") % [roundi(item.heal_over), roundi(item.heal_time)])
	if item.tin > 0.0:
		parts.append(tr("Tin +%d") % roundi(item.tin))
	if item.stamina > 0.0:
		parts.append(tr("Dayanıklılık +%d") % roundi(item.stamina))
	if item.stamina_boost > 1.0:
		parts.append(tr("Dayanıklılık dolumu +%d%%, %d sn") % [roundi((item.stamina_boost - 1.0) * 100.0), roundi(item.boost_time)])
	if item.power_boost > 1.0:
		parts.append(tr("Hasar +%d%%, %d sn") % [roundi((item.power_boost - 1.0) * 100.0), roundi(item.boost_time)])
	return "\n".join(parts)


func _talisman_stats(talisman: TalismanData) -> String:
	var parts: Array[String] = []
	if talisman.weapon_defense > 0.0:
		parts.append(tr("Silaha ve oka %d%%") % roundi(talisman.weapon_defense * 100.0))
	if talisman.empty_body_defense > 0.0:
		parts.append(tr("Ruhsuz beden %d%%") % roundi(talisman.empty_body_defense * 100.0))
	if talisman.critical_bonus > 0.0:
		parts.append(tr("Kritik +%d%%") % roundi(talisman.critical_bonus / _player.weapon.critical_multiplier * 100.0))
	if talisman.kill_tin > 0.0:
		parts.append(tr("Öldürünce Tin +%d") % roundi(talisman.kill_tin))
	if talisman.stealth > 0.0:
		parts.append(tr("Fark edilme -%d%%") % roundi(talisman.stealth * 100.0))
	if talisman.tether_bonus > 0.0:
		parts.append(tr("Ruh ipi +%d%%") % roundi(talisman.tether_bonus * 100.0))
	if talisman.knot_hold_bonus > 0.0:
		parts.append(tr("Düğüm süresi +%d%%") % roundi(talisman.knot_hold_bonus * 100.0))
	if talisman.spirit_drain_cut > 0.0:
		parts.append(tr("Ruh Tin'i %d%% yavaş harcar") % roundi(talisman.spirit_drain_cut * 100.0))
	if talisman.spirit_foe_defense > 0.0:
		parts.append(tr("Ruhani yaratıklara %d%%") % roundi(talisman.spirit_foe_defense * 100.0))
	if talisman.poison_resist > 0.0:
		parts.append(tr("Zehre %d%%") % roundi(talisman.poison_resist * 100.0))
	if talisman.spell_cost_cut > 0.0:
		parts.append(tr("Büyü bedeli -%d%%") % roundi(talisman.spell_cost_cut * 100.0))
	if talisman.seals_spirit:
		parts.append(tr("Ruh çıkamaz"))
	return "\n".join(parts)


func _default_hint() -> String:
	match tab:
		Tab.WEAPONS, Tab.ARMORS:
			return UI.hint([["accept", "kuşan"], ["tab", "sekme"], ["back", "kapat"]])
		Tab.TALISMANS, Tab.SPELLS:
			return UI.hint([["accept", "tak / çıkar"], ["tab", "sekme"], ["back", "kapat"]])
	if selected() is ConsumableData and (selected() as ConsumableData).usable:
		return UI.hint([["accept", "kullan"], ["belt", "kemere koy / çıkar"], ["tab", "sekme"], ["back", "kapat"]])
	return UI.hint([["tab", "sekme"], ["back", "kapat"]])


func _show_hint(text: String) -> void:
	hint_label.text = text
	_hint_left = hint_hold


func _is_move(event: InputEvent) -> bool:
	for action: StringName in [&"ui_up", &"ui_down", &"move_up", &"move_down"]:
		if event.is_action(action):
			return true
	return false
