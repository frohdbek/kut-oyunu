class_name WeaponData
extends Resource

@export var display_name := ""
@export var light_combo: Array[AttackData] = []
@export var heavy_attack: AttackData
@export var charge_time := 0.7 ## Ağır saldırının tam şarj süresi, sn
@export var charge_multiplier := 1.6 ## Tam şarjda hasar çarpanı
