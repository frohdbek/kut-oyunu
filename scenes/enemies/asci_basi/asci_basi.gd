class_name AsciBasi
extends Kazanci
## Aşçıbaşı: Tepegöz'ün başaşçısı, kazancıların ulusu. İki kazan taşır.
## İki kazanı varken uzaktakine ikisini birden boşaltır: önüne üç gölcüklük kaynar sel yayılır (`flood_attack`).
## Tek kazanla Kazancı gibi döker. Ruh kutunu her kopardığında bir kazan elinden kayar; ikisi de gidince öfkelenir:
## kepçe kombosu üç vuruşa çıkar, sonuncusu yere serer (`rage_attack`).

@export var pot_count := 2
@export var flood_attack: AttackData ## İki kazanı birden döküş
@export var flood_offsets: Array[float] = [40.0, 80.0, 120.0] ## Selin gölcükleri, px
@export var rage_attack: AttackData ## Kazansız kombonun üçüncü vuruşu

var pots := 2


func reset() -> void:
	super()
	if not is_in_group(&"enemies"):
		return # Yenilmiş
	pots = pot_count
	has_pot = true


func can_attack() -> bool:
	if not super():
		return false
	if _combo.size() == 1 and _combo[0] == pour_attack and pots >= 2 and flood_attack != null:
		_combo = [flood_attack]
	elif pots == 0 and rage_attack != null and _combo == stats.combo:
		var raging: Array[AttackData] = stats.combo.duplicate()
		raging.append(rage_attack)
		_combo = raging
	return true


func shoot(attack: AttackData) -> void:
	if attack != flood_attack:
		super(attack)
		return
	for offset: float in flood_offsets:
		var spill: BoilingSpill = attack.projectile.instantiate()
		spill.position = position + Vector2(offset * facing, 0.0)
		get_parent().add_child(spill)
		spill.launch(attack, Vector2(facing, 0))
	GameFeel.shake(3.0)


func rip_kut(duration: float) -> void:
	var had := pots
	super(duration)
	pots = maxi(had - 1, 0)
	has_pot = pots > 0
	_show_pots(pots)
