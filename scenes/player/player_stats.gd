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
@export var wheel_hold_time := 0.24 ## Büyü değiştirme tuşu bu kadar basılı tutulunca çember açılır, sn

@export_group("Zıplama")
@export var jump_height := 56.0 ## px
@export var jump_stamina_cost := 10.0 ## Zıplamanın bedeli; atın zıplaması bedelsizdir
@export var drop_nudge := 3.0 ## Tek yönlü platformdan inerken ayağın platformun içine kayması, px
@export var time_to_apex := 0.38 ## sn
@export var time_to_fall := 0.32 ## Tepeden yere iniş süresi, sn
@export var max_fall_speed := 380.0
@export_range(0.0, 1.0) var jump_cut_multiplier := 0.45 ## Tuş erken bırakılınca kalan hız oranı
@export var coyote_time := 0.08 ## Kenardan düştükten sonra zıplama payı, sn
@export var input_buffer_time := 0.12 ## Erken basılan tuşun geçerli kaldığı süre, sn
@export var jump_stretch := 0.13 ## Zıplarken uzama oranı
@export var land_squash := 0.24 ## En hızlı inişte yassılma oranı

@export_group("Takla")
@export var roll_speed := 165.0
@export var roll_duration := 0.45
@export var roll_stamina_cost := 22.0
@export var back_roll_window := 0.24 ## Dönüşten bu kadar sonra atılan takla geri takla sayılır, sn
@export var roll_cooldown := 0.15
@export var iframe_start := 0.04 ## Takla başladıktan kaç sn sonra dokunulmazlık başlar
@export var iframe_duration := 0.25
@export var tight_iframe := 0.09 ## Çok hızlı vuruşlara (kuşların tüyü) karşı dokunulmazlığın süresi

@export_group("Yay")
@export var drawn_arrow_speed := 1.45 ## Sonuna kadar gerilen yayın okunun hız çarpanı
@export var arrow_capacity := 16 ## Yayla birlikte bulunan ok; ağaçta dolmaz, bezirgan satar

@export_group("Demirci")
@export var upgrade_damage := 0.08 ## Her silah kademesinin hasar artışı
@export var upgrade_costs: PackedInt32Array = [300, 600, 1000, 1500, 2200] ## Kademe başına Kut; her biri bir kara polad da ister

@export_group("Zırh")
## Hafif, orta, ağır zırhta takla hızının çarpanı
@export var weight_roll_speed: Array[float] = [1.0, 0.92, 0.8]
## Hafif, orta, ağır zırhta takla stamina bedelinin çarpanı
@export var weight_roll_cost: Array[float] = [1.0, 1.15, 1.4]

@export_group("Düşme")
@export var fall_safe_height := 224.0 ## Havadaki en yüksek noktadan buraya kadar düşüş yaralamaz, px (14 karo; zıplama 3,5 karo)
@export var fall_deadly_height := 480.0 ## Buradan düşen ölür, px
@export_range(0.0, 1.0) var fall_damage_min := 0.12 ## Güvenli sınırın hemen üstünde giden can, en yüksek canın oranı
@export var fall_stagger := 0.45 ## Sert inişte sendeleme, sn
@export_range(0.0, 1.0) var ride_fall_scale := 0.6 ## Atlıyken düşüşün sayılan payı: at inişi yumuşatır
@export_group("At")
@export var ride_speed := 240.0 ## Dörtnal hızı; stamina harcamaz
@export var ride_acceleration := 260.0 ## At yavaş hızlanır
@export var ride_friction := 320.0 ## Tuş bırakılınca ya da dönerken yavaşlama
@export var ride_jump_speed := 300.0
@export var ride_step := 18.0 ## At bu boya kadar basamağı (bir karo) tuşsuz, hızını yitirmeden aşar, px
@export var ride_carry_time := 0.7 ## Duvara dayanan at bu süre içinde zıplayıp aşarsa eski hızıyla sürer, sn
@export var ride_damage_min := 0.7 ## Dururken atlı vuruşun hasar çarpanı
@export var ride_damage_max := 1.6 ## Dörtnalda atlı vuruşun hasar çarpanı
@export var ride_fall_duration := 0.9 ## Atlıyken vurulan alp bu kadar sersem kalır, sn
@export var ride_fall_knockback := 190.0
@export var dismount_delay := 0.3 ## Binince inmek için beklenen süre; binen tuş indirmesin, sn

@export_group("Dövüş")
@export_range(0.0, 1.0) var wind_block_ratio := 0.25 ## Kalkanın ardındaki alp yelin bu kadarıyla sürüklenir
@export var attack_buffer_time := 0.3 ## Erken basılan saldırı tuşunun geçerli kaldığı süre, sn
@export var action_friction := 600.0 ## Saldırı ve yaralanma sırasındaki yavaşlama
@export var block_move_speed := 45.0
@export_range(0.0, 1.0) var block_regen_multiplier := 0.35 ## Blok sırasında stamina dolma oranı
@export var parry_window := 0.18 ## Blok tuşuna bastıktan sonra parry sayılan süre, sn
@export var parry_cooldown := 0.5 ## Tuşa art arda basarak parry yapılmasını engeller, sn
@export var guard_break_duration := 0.9 ## Blokta stamina bitince sersemleme, sn
@export var recoil_speed := 110.0 ## Vuruş kalkana çarpınca geri sekme hızı
@export var air_power := 1.45 ## Havadan vuruşun hasar çarpanı
@export var unity_buffer_time := 0.5 ## Birlik tuşu erken basılsa da bu kadar bekler, sn
@export var air_hit_lift := 120.0 ## Havadaki vuruş isabet edince yukarı itme hızı
@export var hurt_duration := 0.35 ## Alp'in kontrolü bu kadar gider; üç kademede de aynı
@export var launch_hop := 65.0 ## En ağır vuruşun yerden koparma hızı, px/sn
@export var hurt_protection := 0.6 ## Vurulduktan sonra yeniden vurulamama süresi, sn

@export_group("Ruh")
@export_range(0.1, 1.0) var slow_scale := 0.55 ## Üzüt değerken yürüyüş hızı çarpanı
@export var spirit_drain := 22.0 ## Ruh dışarıdayken saniyede giden Tin
@export var rip_cost := 35.0 ## Kut koparmanın Tin bedeli
@export var rip_stun := 4.0 ## Kutu koparılan düşmanın savunmasız kaldığı süre, sn
@export var execute_range := 64.0 ## Kutsuz düşmana bitirici vuruş mesafesi, px
@export var execute_height := 24.0
@export var execute_tin := 30.0 ## Bitirici vuruşun kazandırdığı Tin
@export var rip_hit_stop := 6
@export var rip_shake := 2.0
@export var blade_cost := 6.0 ## Ruh kılıcının bir vuruşunun Tin bedeli
@export var body_hit_multiplier := 1.3 ## Ruhsuz bedenin aldığı hasar çarpanı
@export var body_hit_tin := 30.0 ## Ruhsuz beden vurulunca giden Tin
@export var tin_per_hit := 7.0 ## Kılıçla vurdukça dolan Tin
@export var tin_per_relic := 35.0 ## Ata tılsımının kalıcı Tin artışı
@export var sight_color := Color(0.42, 0.56, 0.82) ## Ruh gözüyle dünyanın rengi
@export var sight_fade := 0.25

@export_group("Birlik")
@export var unity_drain := 9.0 ## Kut bedenle birken saniyede giden Tin
@export var unity_minimum := 20.0 ## Bundan az Tin varken birlik kurulmaz
@export var unity_tin_per_hit := 0.0 ## Birlikteyken vuruşun doldurduğu Tin; Tin birlik dışında toplanır

@export_group("Kımız")
@export var heal_duration := 1.1 ## İçme animasyonunun tamamı, sn
@export var heal_moment := 0.7 ## Şifanın geldiği an, sn


## Düşüşün götürdüğü can, en yüksek canın oranı. Güvenli sınırın altında 0, ölümcül sınırda 1.
func fall_damage(height: float) -> float:
	if height <= fall_safe_height:
		return 0.0
	return lerpf(fall_damage_min, 1.0, minf((height - fall_safe_height) / (fall_deadly_height - fall_safe_height), 1.0))


func jump_velocity() -> float:
	return -2.0 * jump_height / time_to_apex


func rise_gravity() -> float:
	return 2.0 * jump_height / (time_to_apex * time_to_apex)


func fall_gravity() -> float:
	return 2.0 * jump_height / (time_to_fall * time_to_fall)
