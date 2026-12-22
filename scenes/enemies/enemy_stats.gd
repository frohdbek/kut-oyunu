class_name EnemyStats
extends Resource

@export var display_name := ""
@export var max_health := 80.0
@export var kut_reward := 40
@export var poise := 35.0 ## Bu kadar duruş hasarı birikince sersemler
@export var poise_reset_time := 2.5 ## Vurulmadan geçen bu süre sonunda duruş yenilenir, sn
@export var blocks_body := true ## Bedeni yol keser: alp yürüyerek içinden geçemez. Ruhani ve uçan yaratıklarda kapalı
@export var guards_front := false ## Önden gelen vuruşları kalkanla karşılar

@export var blood_color := Color(0.72, 0.1, 0.12) ## Vurulunca sıçrayan
## Eşya → düşme olasılığı (0–1). Sahip olunan eşya düşmez; düşen eşya dinlenene kadar yerde kalır
@export var drops: Dictionary[ItemData, float] = {}

@export_group("Hareket")
@export var move_speed := 38.0
@export var turn_delay := 0.0 ## Arkasına geçen hedefe dönmeden önceki gecikme, sn
@export var friction := 500.0
@export var gravity := 900.0
@export var max_fall_speed := 380.0

@export_group("Algı")
@export var detection_range := 110.0
@export var lose_range := 200.0
@export var vertical_range := 44.0
@export var pack_radius := 0.0 ## Hedefi görünce bu mesafedeki aynı türü uyandırır

@export_group("Saldırı")
@export var attack_range := 36.0
@export var attack_cooldown := 0.7
@export var cooldown_variance := 0.0 ## Beklemeye eklenen en çok rastgele süre, sn
@export var needs_line_of_sight := false
@export var combo: Array[AttackData] = []

@export_group("Geri çekilme")
@export var retreat_after_attack := false
@export var retreat_range := 0.0 ## Hedef bundan yakınsa kaçar; 0 ise kaçmaz
@export var retreat_speed := 85.0
@export var retreat_time := 0.8
@export var retreat_cooldown := 2.0 ## Art arda kaçmayı engeller, sn

@export_group("Ses")
@export var alert_sound := &"" ## Oyuncuyu fark edince; boss'ta savaş başlarken
@export var death_sound := &""

@export_group("Tepki")
@export var hurt_duration := 0.4
@export var heavy_stagger := 1.4 ## Ağır vuruşla sarsılınca hurt_duration çarpanı
@export var launch_speed := 170.0 ## Yere serilirken yukarı savrulma hızı
@export var stun_duration := 2.2 ## Parry sonrası sersemleme, sn
@export var guard_break_stun := 1.1 ## Kalkanı yarılınca sersemleme, sn
@export var can_be_ripped := true ## Oyuncunun ruhu kutunu koparabilir mi?
@export var is_spirit := false ## Ruhani yaratık (Albastı, klonlar): Alazlama onu daha çok yakar
@export var death_duration := 0.75 ## Düşüp dağılması, sn
