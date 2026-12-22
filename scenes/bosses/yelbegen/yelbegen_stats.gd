class_name YelbegenStats
extends EnemyStats
## Yelbegen'in tüm sayıları. data/enemies/yelbegen.tres üzerinden ayarlanır.

@export_group("Deri ve soluk")
@export_range(0.0, 1.0) var hide_ratio := 0.35 ## Soluğu yerindeyken kılıcın geçen oranı
@export_range(0.0, 1.0) var phase_two_hide_ratio := 0.5 ## 2. formda yaralı deri daha çok geçirir
@export var breathless_time := 4.2 ## Soluğu koparılınca diz çöktüğü süre, sn
@export var breathless_bonus := 1.4 ## Ay yutarken koparılırsa eklenen süre, sn
@export var breath_return_time := 8.0 ## Doğrulduktan sonra soluğun yeniden koparılabildiği ana kadar, sn
@export var breath_hop_time := 2.2 ## Soluk bir başta bu kadar durur, sn
@export var phase_two_hop_time := 1.5

@export_group("Kararlar")
@export var think_time := Vector2(0.55, 1.05) ## Hamleler arası en az / en çok bekleme, sn
@export var phase_two_think_time := Vector2(0.4, 0.9)
## Hamle (durum adı) → ağırlık. "Chase" yürümeye devam demektir.
@export var close_moves: Dictionary[StringName, float] = {&"Attack": 3.0, &"Pound": 1.6}
@export var far_moves: Dictionary[StringName, float] = {&"Chase": 1.2, &"Pound": 0.8, &"Charge": 1.4}

@export_group("Topuz")
@export var pound_attack: AttackData
@export_range(0.0, 1.0) var second_pound_ratio := 0.78 ## 1. formda can bu payın altına inince topuz üst üste iki kez iner
@export var wave_scene: PackedScene
@export var wave_offset := 76.0 ## Topuzun indiği yer, px

@export_group("Koşu")
@export var charge_attack: AttackData
@export var charge_speed := 260.0
@export var charge_time := 2.6 ## Duvara varmasa da en geç bu sürede durur, sn
@export var wall_margin := 46.0

@export_group("Faz 2")
@export_range(0.0, 1.0) var phase_two_ratio := 0.5
@export var phase_shift_time := 4.2 ## Ara sahne: diz çöker, büyür, kükrer, ağaçlar devrilir
@export var tree_reach := 60.0 ## Arenanın bu kadar dışına dek ağaçlar devrilir, px
@export var phase_two_tempo := 1.15 ## Faz 2'de hazırlık ve toparlanma bu kadar hızlıdır
@export var phase_two_power := 1.1 ## Faz 2'de bütün vuruşların hasar çarpanı
@export var phase_one_combos: Array[Array] = [] ## 1. formun sırayla seçilen vuruş dizileri
@export var phase_two_combos: Array[Array] = [] ## Isırığın yerine sırayla seçilen birleşik vuruşlar (AttackData dizileri)
@export var bleed_every := 0.35 ## Açık yaralardan kan damlar, sn
@export var wounded_frames: SpriteFrames ## Üç başı sarkan çizim
@export var health_scale := 1.5 ## Faz 2'de en büyük can bu kadar katlanır, can tam dolar
@export var size_scale := 1.2 ## Faz 2'de dev bu kadar büyür
## Topuz ve koşunun yerine geçen hamleler (OT-20). Ay karnındayken "MoonBreath" her zaman sıradadır.
@export var phase_two_close: Dictionary[StringName, float] = {&"Attack": 2.0, &"Strike": 1.3, &"Crush": 1.1, &"HeadThrow": 1.4}
@export var phase_two_far: Dictionary[StringName, float] = {&"Chase": 0.9, &"Strike": 1.7, &"Crush": 1.0, &"HeadThrow": 1.5}
@export var crush_attack: AttackData ## Yer yaran: kalkan tutmaz, yalnızca tam zamanında takla (`AttackData.roll_window`)
@export var strike_scene: PackedScene
@export var strike_count := 4 ## Boyun yağmurunda inen baş
@export var strike_raise := 0.45
@export var strike_warn := 0.85 ## İşaretler belirdikten ilk baş inene kadar, sn
@export var strike_gap := 0.2 ## Başlar bu aralıkla iner
@export var strike_spacing := 64.0 ## İşaretlerin arası, px; aralarında durulabilir
@export var strike_stuck := 2.0 ## Son baş yere saplı kalır, kılıca açıktır, sn
@export var moon_rest := 1.4 ## Ayı kustuktan sonra soluk soluğa kaldığı süre, sn
@export var head_raise := 0.9 ## Baş savurmanın hazırlığı, sn
@export var head_rest := 1.7
@export var head_stun := 2.8 ## Kendi başı çarpınca diz çöktüğü süre, sn
@export var moon_scene: PackedScene
@export var moon_delay := 2.5 ## Yuttuktan bu kadar sonra ayı kusabilir, sn
@export var head_scene: PackedScene ## Kopan baş
@export var head_drops := PackedFloat32Array([-190.0, 120.0, 230.0]) ## Başların düştüğü yerler, deve göre, px
@export var devour_time := 3.4 ## Ayı yutması; kesilmezse ay karnında kalır, vuruşu ağırlaşır, sn
@export var devour_cooldown := 22.0
@export var dark_time := 13.0 ## Ay bu kadar karnında kalır, sn (arena kararmaz)
@export var dark_power := 1.25 ## Ay karnındayken vuruş çarpanı
