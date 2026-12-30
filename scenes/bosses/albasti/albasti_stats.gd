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
@export var slam_height := 100.0
@export var slam_rise_speed := 330.0
@export var slam_track_speed := 330.0 ## Havada hedefin üstüne kayma hızı
@export var slam_track_time := 0.65 ## Hedefe yetişemezse en geç bu sürede asılı kalır, sn
@export var slam_hover_time := 0.4 ## Havada asılı kalma; kaçış için uyarı süresi, sn
@export var slam_drop_speed := 520.0

@export_group("Işınlanma")
@export var teleport_fade := 0.25
@export var teleport_distance := 66.0 ## Hedefin arkasında belirme mesafesi
@export var wall_margin := 32.0

@export_group("Form 2")
@export_range(0.0, 1.0) var phase_two_ratio := 0.66
@export var phase_two_close_moves: Dictionary[StringName, float] = {&"Attack": 2.5, &"Slam": 1.2, &"Teleport": 0.6, &"Lash": 1.2}
@export var phase_two_far_moves: Dictionary[StringName, float] = {&"Chase": 0.4, &"Slam": 1.4, &"Teleport": 1.2, &"Lash": 1.8}
@export var phase_two_slams := 2 ## Yere çakılma üst üste bu kadar yapılır
@export var phase_two_combo: Array[AttackData] = []
@export var phase_shift_times := Vector2(4.2, 5.0) ## Dönüşüm sahneleri: 1 → 2, 2 → 3; sn
@export var clone_scene: PackedScene
@export var clone_count := 2
@export var clone_distance := 130.0
@export var clone_cooldown := 14.0
@export var summon_time := 0.8

@export_group("Saç kamçısı")
@export var lash_attack: AttackData ## Saçını yere vurur; `hair_scene` kazıkları hedefe doğru sırayla çıkar
@export var hair_attack: AttackData
@export var hair_scene: PackedScene
@export var hair_count := 8
@export var hair_spacing := 30.0
@export var hair_delay := 0.07 ## Ardışık kazıkların arası, sn
@export var slam_hair := 2 ## Form 2 ve 3'te çakılmanın iki yanından çıkan kazık

@export_group("Form 3: hayalet")
@export_range(0.0, 1.0) var phase_three_ratio := 0.33
@export var phase_three_think_time := Vector2(0.5, 0.9)
@export var phase_three_close_moves: Dictionary[StringName, float] = {&"Attack": 1.5, &"Dash": 2.0, &"Slam": 1.0, &"Lash": 0.8}
@export var phase_three_far_moves: Dictionary[StringName, float] = {&"Chase": 0.5, &"Dash": 2.2, &"Slam": 0.8, &"Lash": 1.0, &"Teleport": 0.6}
@export_range(0.0, 1.0) var phase_three_darkness := 0.45
@export var dash_attack: AttackData ## Hayalet atılışı: arenayı boydan boya süzülür
@export var dash_count := 2
@export var solid_stun := 2.4 ## Kutu koparılınca diz çöktüğü süre, sn
@export_range(0.0, 1.0) var solid_limit := 0.13 ## Ya da canının bu kadarını yitirince süre dolmadan hayalete döner
@export var solid_time := 5.5 ## Kutu koparılınca ete kemiğe büründüğü süre; bitince yine hayalet olur, sn
@export var fade_time := 0.9 ## Yeniden hayalete dönüşü, sn
@export var ghost_color := Color(0.85, 1.3, 1.9, 0.56) ## Hayaletin boyası; ruh çıkınca saydamlığı gider
@export_multiline var ghost_hint := "Kılıç içinden geçiyor. Kutunu ruh koparırsa ete kemiğe bürünür."
