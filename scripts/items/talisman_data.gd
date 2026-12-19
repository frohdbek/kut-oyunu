class_name TalismanData
extends ItemData
## Takı: iki takı yuvasından birine takılır, birkaç sayıyı değiştirir. Ancak dururken takılır ve çıkarılır.

@export_range(0.0, 1.0) var weapon_defense := 0.0 ## Silah ve ok vuruşlarından (bloklanabilen ya da fırlatılan) düşülen oran
@export_range(0.0, 1.0) var empty_body_defense := 0.0 ## Ruh dışarıdayken bedenin aldığı hasardan düşülen oran
@export var critical_bonus := 0.0 ## Kritik ve bitirici vuruş çarpanına eklenir
@export var kill_tin := 0.0 ## Düşman öldürünce dolan Tin
@export var seals_spirit := false ## Ruh bedenden çıkamaz
@export var ride_guard := 0 ## Atlıyken kaç vuruşta düşülmez; dinlenince dolar
@export var tether_bonus := 0.0 ## Ruh ipine eklenen oran
@export var knot_hold_bonus := 0.0 ## Süreli düğümlerin tutma süresine eklenen oran
@export_range(0.0, 1.0) var spirit_drain_cut := 0.0 ## Ruh dışarıdayken Tin'in daha yavaş gitmesi, oran
@export_range(0.0, 1.0) var spell_cost_cut := 0.0 ## Büyülerin Tin bedelinden düşülen oran
@export_range(0.0, 1.0) var poison_resist := 0.0 ## Zehrin götürdüğü candan ve süresinden düşülen oran; 1 zehri hiç tutturmaz
@export_range(0.0, 1.0) var stealth := 0.0 ## Düşmanların fark etme uzaklığından düşülen oran (bosslar hariç)
@export_range(0.0, 1.0) var spirit_foe_defense := 0.0 ## Ruhani yaratıkların vuruşundan düşülen oran


func save_flag() -> String:
	return GameManager.TALISMAN + id


## Bulunan takı boş yuva varsa oraya takılır.
func grant(player: Player) -> void:
	super(player)
	player.put_on(self)
