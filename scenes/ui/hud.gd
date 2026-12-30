class_name HUD
extends CanvasLayer

@export var pixels_per_point := 1.2 ## Barlar özellik arttıkça uzar
@export var max_bar_width := 300.0
@export var poison_color := Color(0.36, 0.6, 0.2) ## Zehirliyken can barının rengi
@export var unity_color := Color(0.72, 0.94, 1.0)
@export var title_fade := 0.8
@export var title_hold := 1.8
@export var subtitle_hold := 4.0

static var _in_scene: HUD ## Ara sahneyi son açan arayüz

var _title_tween: Tween
var _subtitle_tween: Tween
var _waiting := PackedStringArray() ## Art arda alınan eşyaların sırasını bekleyen sözleri
var _blind_tween: Tween
var _blindfold: TextureRect

@onready var health_bar: StatBar = $HealthBar
@onready var stamina_bar: StatBar = $StaminaBar
@onready var tin_bar: StatBar = $TinBar
@onready var flask_label: Label = $FlaskLabel
@onready var belt: Belt = $Belt
@onready var status_row: StatusRow = $StatusRow
@onready var _tin_color := tin_bar.fill_color
@onready var _health_color := health_bar.fill_color
@onready var weapon_label: Label = $WeaponLabel
@onready var spell_slots: SpellSlots = $SpellSlots
@onready var spell_wheel: SpellWheel = $SpellWheel
@onready var kut_label: Label = $KutLabel
@onready var coin_label: Label = $CoinLabel
@onready var title_label: Label = $TitleLabel
@onready var subtitle_label: Label = $SubtitleLabel
@onready var boss_panel: Control = $BossPanel
@onready var boss_name: Label = $BossPanel/Name
@onready var boss_bar: StatBar = $BossPanel/Bar


func bind(player: Player) -> void:
	player.health.changed.connect(_show_bar.bind(health_bar))
	player.stamina.changed.connect(_show_bar.bind(stamina_bar))
	player.tin.changed.connect(_show_bar.bind(tin_bar))
	GameManager.kut_changed.connect(_show_kut)
	_show_kut(GameManager.kut)
	player.flask.changed.connect(_show_flask)
	_show_flask(player.flask.charges)
	player.poison.changed.connect(_show_poison)
	player.quick_used.connect(belt.flash)
	player.unity_changed.connect(_show_unity)
	player.weapon_changed.connect(_show_weapon.bind(player).unbind(1))
	player.arrows_changed.connect(_show_weapon.bind(player).unbind(1))
	GameManager.goods_changed.connect(_show_weapon.bind(player))
	UI.language_changed.connect(_show_weapon.bind(player))
	_show_weapon(player)
	GameManager.goods_changed.connect(_show_coins)
	_show_coins()
	player.blinded.connect(_blind)
	spell_slots.bind(player)
	status_row.bind(player)
	spell_wheel.bind(player)
	_show_bar(player.health.current, player.health.max_health, health_bar)
	_show_bar(player.stamina.current, player.stamina.max_stamina, stamina_bar)
	_show_bar(player.tin.current, player.tin.max_tin, tin_bar)


## Kuzgun gözü oyunca ekranın kenarı kararır, sonra açılır.
func _blind(duration: float) -> void:
	if _blindfold == null:
		var gradient := Gradient.new()
		gradient.set_color(0, Color(0, 0, 0, 0))
		gradient.set_color(1, Color(0.01, 0.0, 0.02, 0.97))
		gradient.set_offset(0, 0.25)
		var texture := GradientTexture2D.new()
		texture.gradient = gradient
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(0.5, 0.0)
		_blindfold = TextureRect.new()
		_blindfold.texture = texture
		_blindfold.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_blindfold.set_anchors_preset(Control.PRESET_FULL_RECT)
		_blindfold.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_blindfold.modulate.a = 0.0
		add_child(_blindfold)
		move_child(_blindfold, 0)
	if _blind_tween != null:
		_blind_tween.kill()
	_blind_tween = create_tween()
	_blind_tween.tween_property(_blindfold, "modulate:a", 1.0, 0.15)
	_blind_tween.tween_interval(duration)
	_blind_tween.tween_property(_blindfold, "modulate:a", 0.0, 0.8)


func is_blind() -> bool:
	return _blindfold != null and _blindfold.modulate.a > 0.5


## Bölgeye girince ekran ortasında beliren bölge adı.
func show_title(text: String) -> void:
	_title_tween = _fade_text(title_label, UI.title_case(text), title_hold, _title_tween)


## Ekranın altında beliren söz (Asena).
func hide_title() -> void:
	if _title_tween != null:
		_title_tween.kill()
	title_label.hide()


func show_subtitle(text: String, hold := subtitle_hold) -> void:
	_waiting.clear()
	_write_subtitle(text, hold)


func clear_subtitle() -> void:
	_waiting.clear()
	if _subtitle_tween != null:
		_subtitle_tween.kill()
	subtitle_label.hide()


## Yerden alınan eşyanın sözü: ekranda okunan bir söz varsa onu silmez, ardından yazılır.
func queue_subtitle(text: String) -> void:
	if subtitle_label.visible:
		_waiting.append(text)
	else:
		show_subtitle(text)


func _write_subtitle(text: String, hold := subtitle_hold) -> void:
	# Boss'un can barı açıkken söz onun üstüne çıkar.
	var rise := 12.0 if boss_panel.visible else 0.0
	subtitle_label.offset_top = -46.0 - rise
	subtitle_label.offset_bottom = -14.0 - rise
	_subtitle_tween = _fade_text(subtitle_label, text, UI.read_time(text, hold), _subtitle_tween)
	_subtitle_tween.tween_callback(_next_subtitle)


func _next_subtitle() -> void:
	if _waiting.is_empty():
		return
	var text := _waiting[0]
	_waiting.remove_at(0)
	_write_subtitle(text)


func show_boss(display_name: String, health: HealthComponent) -> void:
	boss_name.text = display_name
	if not health.changed.is_connected(boss_bar.set_value):
		health.changed.connect(boss_bar.set_value)
	boss_bar.set_value(health.current, health.max_health)
	_waiting.clear()
	subtitle_label.hide() # Aynı yerdedir; boss'un adını örtmesin.
	boss_panel.show()


## Boss girişi ve form sahnesi: barlar, kutular ve sayılar çekilir, yalnızca ad kalır.
## Dünyadaki yazılar da gizlenir. Sahne bitmeden bölüm değişirse yazılar geri gelir; yeni bölüm kendi sahnesini açmışsa ona karışmaz.
func set_cinematic(active: bool) -> void:
	visible = not active
	if active:
		_in_scene = self
		_waiting.clear()
	UI.show_world_text(not active)


func _exit_tree() -> void:
	if _in_scene == self:
		_in_scene = null
		UI.show_world_text(true)


func hide_boss() -> void:
	boss_bar.set_tint(Color.WHITE)
	boss_panel.hide()


func _fade_text(label: Label, text: String, hold: float, running: Tween) -> Tween:
	if running != null:
		running.kill()
	UI.write(label, text)
	label.modulate.a = 0.0
	label.show()
	var tween := create_tween()
	tween.tween_property(label, "modulate:a", 1.0, title_fade)
	tween.tween_interval(hold)
	tween.tween_property(label, "modulate:a", 0.0, title_fade)
	tween.tween_callback(label.hide)
	return tween


func _show_kut(amount: int) -> void:
	kut_label.text = str(amount)


func _show_flask(charges: int) -> void:
	flask_label.text = str(charges)


## Zehir: can barı yeşile döner, kalan süreyi StatusRow gösterir.
func _show_poison(seconds: float) -> void:
	var active := seconds > 0.0
	health_bar.fill_color = poison_color if active else _health_color
	health_bar.queue_redraw()


## Kut bedenle birken Tin barı parlar: azaldıkça birlik biter.
func _show_unity(active: bool) -> void:
	tin_bar.fill_color = unity_color if active else _tin_color
	tin_bar.set_tint(Color(1.5, 1.9, 2.4) if active else Color.WHITE)


## Tamgalı yarmak: hiç bulunmamışken görünmez.
func _show_coins() -> void:
	var count := GameManager.goods_count(GameManager.COIN)
	coin_label.visible = count > 0
	coin_label.text = str(count)


## Tek silah varken adını göstermeye gerek yok.
func _show_weapon(player: Player) -> void:
	weapon_label.visible = player.owned_weapons().size() > 1 or player.borrowed != null or player.slung != null
	weapon_label.text = tr(player.weapon.display_name)
	if player.weapon.light_combo[0].projectile != null:
		weapon_label.text += tr("   Ok %d") % player.arrows


func _show_bar(current: float, maximum: float, bar: StatBar) -> void:
	bar.size.x = minf(roundf(maximum * pixels_per_point), max_bar_width)
	bar.set_value(current, maximum)


## Boss öfkelenince (faz 2) barın koçboynuzları kızıla döner.
func set_boss_rage(active: bool) -> void:
	boss_bar.set_tint(Color(1.0, 0.45, 0.4) if active else Color.WHITE)
