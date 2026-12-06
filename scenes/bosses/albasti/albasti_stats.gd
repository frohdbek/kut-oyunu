class_name AlbastiStats
extends EnemyStats
## Albastı'nın tüm sayıları. data/enemies/albasti.tres üzerinden ayarlanır.

@export_group("Kararlar")
@export var think_time := Vector2(0.5, 1.1) ## Hamleler arası en az / en çok bekleme, sn
@export var phase_two_think_time := Vector2(0.3, 0.7)
## Hamle (durum adı) → ağırlık. "Chase" yürümeye devam demektir.
@export var close_moves: Dictionary[StringName, float] = {&"Attack": 3.0, &"Slam": 1.0, &"Teleport": 0.6}
@export var far_moves: Dictionary[StringName, float] = {&"Chase": 1.0, &"Slam": 1.4, &"Teleport": 1.4}

@export_group("Yere çakılma")
@export var slam_attack: AttackData
@export var slam_height := 84.0
@export var slam_rise_speed := 330.0
@export var slam_track_speed := 330.0 ## Havada hedefin üstüne kayma hızı
@export var slam_track_time := 0.65 ## Hedefe yetişemezse en geç bu sürede asılı kalır, sn
@export var slam_hover_time := 0.4 ## Havada asılı kalma; kaçış için uyarı süresi, sn
@export var slam_drop_speed := 520.0

@export_group("Işınlanma")
@export var teleport_fade := 0.25
@export var teleport_distance := 54.0 ## Hedefin arkasında belirme mesafesi
@export var wall_margin := 24.0

@export_group("Faz 2")
@export_range(0.0, 1.0) var phase_two_ratio := 0.5
@export var phase_two_combo: Array[AttackData] = []
@export var phase_shift_time := 2.2
@export var clone_scene: PackedScene
@export var clone_count := 2
@export var clone_distance := 130.0
@export var clone_cooldown := 14.0
@export var summon_time := 0.8
