class_name DomuzStats
extends EnemyStats
## Azılı domuzun sayıları.

@export var charge_attack: AttackData
@export var whip_attack: AttackData
@export var gore_attack: AttackData
@export var wave_attack: AttackData
@export_group("Hamleler")
@export var charge_speed := 285.0
@export var charge_past := 150.0 ## Alp'i bu kadar geçince durur, px
@export var charge_from := 300.0 ## Bundan uzaktan koşmaz, önce ekrana girer
@export var edge_margin := 56.0
@export var wave_speed := 200.0
@export var wave_reach := 330.0
@export var whip_reach := 104.0 ## Dibinde oyalanana dönüp savurur
@export var whip_patience := 1.15 ## Bu kadar oyalanınca, sn
@export var rest_time := 0.75 ## İki hamle arası, sn
@export var remount_grace := 1.0 ## Ata yeniden binen alp'e tanınan süre, sn
@export var stand_off := 190.0 ## Yaya kalan alp'ten bu kadar uzak durur
@export_range(0.0, 1.0) var rage_at := 0.5
@export var rage_tempo := 1.12
