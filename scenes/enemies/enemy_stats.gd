class_name EnemyStats
extends Resource

@export var display_name := ""
@export var max_health := 80.0
@export var kut_reward := 40
@export var poise := 35.0 ## Bu kadar duruş hasarı birikince sersemler
@export var poise_reset_time := 2.5 ## Vurulmadan geçen bu süre sonunda duruş yenilenir, sn

@export_group("Hareket")
@export var move_speed := 38.0
@export var friction := 500.0
@export var gravity := 900.0
@export var max_fall_speed := 380.0

@export_group("Algı")
@export var detection_range := 110.0
@export var lose_range := 200.0
@export var vertical_range := 44.0

@export_group("Saldırı")
@export var attack_range := 36.0
@export var attack_cooldown := 0.7
@export var combo: Array[AttackData] = []

@export_group("Tepki")
@export var hurt_duration := 0.4
@export var stun_duration := 1.6 ## Parry sonrası sersemleme, sn
@export var death_duration := 0.6
