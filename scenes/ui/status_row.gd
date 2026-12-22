class_name StatusRow
extends Control
## Alp'in üstündeki geçici haller: zehir, ağırlaşma, körlük, ayının koruması ve sarf eşyalarının etkileri.
## Kemerin ve silah adının altında, kendi satırında durur; öbür göstergelerle çakışmaz. Her halin simgesi, çevresinde
## azalan halkası ve kalan saniyesi vardır; adı yalnızca başladığında kısa süre yazar.

const NAME_TIME := 1.8
const BAD := Color(0.86, 0.3, 0.26)
const GOOD := Color(0.83, 0.66, 0.31)
## kimlik → [ad, simge, kötü mü]
const KINDS := {
	poison = ["Zehir", preload("res://assets/ui/frames/durum_zehir.png"), true],
	slow = ["Ağırlaştın", preload("res://assets/ui/frames/durum_agir.png"), true],
	blind = ["Göz oyuldu", preload("res://assets/ui/frames/durum_kor.png"), true],
	guard = ["Aba Töz", preload("res://assets/ui/frames/durum_ayi.png"), false],
	heal = ["Can doluyor", preload("res://assets/ui/frames/durum_can.png"), false],
	stamina = ["Soluğun açık", preload("res://assets/ui/frames/durum_soluk.png"), false],
	power = ["Güçlendin", preload("res://assets/ui/frames/durum_guc.png"), false],
}

@export var step := 26 ## Hallerin arası, px

var _player: Player
var _blind_left := 0.0
var _totals := {} ## kimlik → başladığındaki süre
var _named := &""
var _name_left := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind(player: Player) -> void:
	_player = player
	player.blinded.connect(func(duration: float) -> void: _blind_left = duration)


## Süren haller: kimlik → kalan saniye. Kötü haller önce gelir.
func active() -> Dictionary:
	var boons := _player.boons
	var left := {
		poison = _player.poison.left,
		slow = _player.slow_left(),
		blind = _blind_left,
		guard = boons.guard_left if boons.is_guarded() else 0.0,
		heal = boons.heal_left,
		stamina = boons.stamina_left,
		power = boons.power_left,
	}
	for id: String in left.keys():
		if left[id] <= 0.0:
			left.erase(id)
	return left


func _process(delta: float) -> void:
	if _player == null:
		return
	_blind_left = maxf(_blind_left - delta, 0.0)
	_name_left -= delta
	var now := active()
	for id: String in now:
		if not _totals.has(id) or now[id] > _totals[id]:
			if not _totals.has(id):
				_named = StringName(id)
				_name_left = NAME_TIME
			_totals[id] = now[id]
	for id: String in _totals.keys():
		if not now.has(id):
			_totals.erase(id)
	visible = not now.is_empty()
	queue_redraw()


func _draw() -> void:
	var font := get_theme_default_font()
	var now := active()
	var at := Vector2(8, 8)
	for id: String in now:
		var tint: Color = BAD if KINDS[id][2] else GOOD
		draw_circle(at, 8.0, Color(0.03, 0.03, 0.07, 0.8))
		draw_arc(at, 7.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(now[id] / _totals.get(id, now[id]), 0.0, 1.0), 24, tint, 1.5)
		var icon: Texture2D = KINDS[id][1]
		draw_texture(icon, (at - icon.get_size() * 0.5).round())
		SpellSlots.write(self, font, at + Vector2(9, 6), str(ceili(now[id])), Color(0.96, 0.9, 0.78))
		at.x += step
	if _name_left > 0.0 and now.has(String(_named)):
		SpellSlots.write(self, font, at + Vector2(-4, 3), KINDS[String(_named)][0], Color(0.96, 0.9, 0.78, clampf(_name_left * 3.0, 0.0, 1.0)))
