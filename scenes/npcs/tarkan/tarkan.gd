class_name TarkanUsta
extends Node2D
## Demirci Tarkan Usta: Tepegöz'den kaçmış yaşlı demirci. E ile örs menüsü açılır; Kut ve bir kara polad
## karşılığı sahip olunan silahı bir kademe güçlendirir (+1 … +5).

const POLAD := "kara_polad"

@export_multiline var lines: PackedStringArray = []

var _line := 0

@onready var look: Interactable = $Look
@onready var menu: SmithMenu = $SmithMenu


func _ready() -> void:
	UI.write(look.prompt, "{interact}: Örse yaklaş")
	look.interacted.connect(_on_look)


## Sıradaki kademenin Kut bedeli; en üst kademedeyse -1.
func cost_of(weapon: WeaponData, player: Player) -> int:
	var level := GameManager.weapon_level(weapon.id)
	var costs := player.stats.upgrade_costs
	return costs[level] if level < costs.size() else -1


func upgrade(weapon: WeaponData, player: Player) -> bool:
	var cost := cost_of(weapon, player)
	if cost < 0 or GameManager.kut < cost or GameManager.goods_count(POLAD) <= 0:
		return false
	GameManager.add_kut(-cost)
	GameManager.take_goods(POLAD)
	GameManager.upgrade_weapon(weapon.id)
	SaveManager.save_game()
	return true


func _on_look() -> void:
	if not lines.is_empty():
		var level := owner as Level
		if level != null:
			level.hud.show_subtitle(lines[_line % lines.size()])
		_line += 1
	menu.open(self, look.player)
