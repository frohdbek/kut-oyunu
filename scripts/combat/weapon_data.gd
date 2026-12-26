class_name WeaponData
extends ItemData

@export_file("*.tres") var sheet := "" ## Bu silahı taşıyan alp çizimi; yolu durur, çizimi gerekince `AlpSheets` yükler
@export var slash_color := Color(0.66, 0.78, 0.96, 0.7) ## Havadaki izin rengi
@export_range(0.05, 0.9) var slash_thickness := 0.28
@export var light_combo: Array[AttackData] = []
@export var heavy_attack: AttackData
@export var air_attack: AttackData
@export var sprint_attack: AttackData ## Koşarken hafif saldırı
@export var roll_attack: AttackData ## Takladan çıkarken hafif saldırı
@export var ride_attack: AttackData ## Atlıyken hafif saldırı; hasarı atın hızıyla artar
@export var execute_attack: AttackData ## Kutu koparılmış düşmana
@export var critical_multiplier := 2.5 ## Parry sonrası sersemlemiş düşmana hasar çarpanı
@export var charge_time := 0.7 ## Ağır saldırının tam şarj süresi, sn
@export var hold_stamina := 0.0 ## Doluysa ağır saldırı tuş bırakılana kadar gerili kalır ve saniyede bunca stamina yer (yay)
@export var charge_multiplier := 1.6 ## Tam şarjda hasar çarpanı


## Çizimin kendisi; bellekte değilse o anda yüklenir (araçlar ve testler için).
var frames: SpriteFrames:
	get:
		return load(sheet)


func all_attacks() -> Array[AttackData]:
	var attacks := light_combo.duplicate()
	attacks.append_array([heavy_attack, air_attack, sprint_attack, roll_attack, ride_attack, execute_attack])
	return attacks


func save_flag() -> String:
	return GameManager.WEAPON + id


## Bulunan silah boş yuva varsa oraya girer; eldeki silah değişmez.
func grant(player: Player) -> void:
	super(player)
	player.stow_weapon(self)
