class_name PlayerStats
extends Resource
## Oyuncunun hareket değerleri. data/player_stats.tres üzerinden ayarlanır.

@export_group("Yürüme")
@export var move_speed := 100.0 ## px/sn
@export var ground_acceleration := 900.0
@export var ground_friction := 1100.0
@export var air_acceleration := 600.0

@export_group("Koşma")
@export var sprint_speed := 155.0
@export var sprint_stamina_per_second := 18.0
@export var sprint_hold_time := 0.2 ## Takla tuşu bundan uzun tutulursa koşma sayılır, sn

@export_group("Zıplama")
@export var jump_height := 56.0 ## px
@export var time_to_apex := 0.38 ## sn
@export var time_to_fall := 0.32 ## Tepeden yere iniş süresi, sn
@export var max_fall_speed := 380.0
@export_range(0.0, 1.0) var jump_cut_multiplier := 0.45 ## Tuş erken bırakılınca kalan hız oranı
@export var coyote_time := 0.08 ## Kenardan düştükten sonra zıplama payı, sn
@export var input_buffer_time := 0.12 ## Erken basılan tuşun geçerli kaldığı süre, sn

@export_group("Takla")
@export var roll_speed := 165.0
@export var roll_duration := 0.45
@export var roll_stamina_cost := 22.0
@export var roll_cooldown := 0.15
@export var iframe_start := 0.04 ## Takla başladıktan kaç sn sonra dokunulmazlık başlar
@export var iframe_duration := 0.25

@export_group("Dövüş")
@export var attack_buffer_time := 0.3 ## Erken basılan saldırı tuşunun geçerli kaldığı süre, sn
@export var action_friction := 600.0 ## Saldırı ve yaralanma sırasındaki yavaşlama
@export var block_move_speed := 45.0
@export_range(0.0, 1.0) var block_regen_multiplier := 0.35 ## Blok sırasında stamina dolma oranı
@export var parry_window := 0.18 ## Blok tuşuna bastıktan sonra parry sayılan süre, sn
@export var parry_cooldown := 0.5 ## Tuşa art arda basarak parry yapılmasını engeller, sn
@export var guard_break_duration := 0.9 ## Blokta stamina bitince sersemleme, sn
@export var recoil_speed := 110.0 ## Vuruş kalkana çarpınca geri sekme hızı
@export var hurt_duration := 0.35
@export var hurt_protection := 0.6 ## Vurulduktan sonra yeniden vurulamama süresi, sn

@export_group("Kımız")
@export var heal_duration := 1.1 ## İçme animasyonunun tamamı, sn
@export var heal_moment := 0.7 ## Şifanın geldiği an, sn


func jump_velocity() -> float:
	return -2.0 * jump_height / time_to_apex


func rise_gravity() -> float:
	return 2.0 * jump_height / (time_to_apex * time_to_apex)


func fall_gravity() -> float:
	return 2.0 * jump_height / (time_to_fall * time_to_fall)
