class_name TepegozStats
extends EnemyStats
## Tepegöz'ün tüm sayıları. data/enemies/tepegoz.tres üzerinden ayarlanır.

@export_group("Yüzük ve göz")
@export_range(0.0, 1.0) var skin_ratio := 0.0 ## Yüzük yerindeyken bedene vuran kılıcın geçen oranı
@export var eye_ratio := 1.0 ## Göze vuruşun hasar çarpanı
@export var eye_points: SpritePoints ## Gözün her karedeki yeri (tools/sprites/tepegoz_eye.gd üretir)
@export var ring_cut_time := 6.0 ## Ruh yüzüğü koparınca derinin açık kaldığı süre, sn
@export var ring_drop_stun := 2.6 ## Avucundayken yüzüğü koparılan devin sersemliği, sn
@export var dazzle_stun := 2.2 ## Duvardaki kılıcın bağı çözülünce ışığından sersemlemesi, sn
@export var ring_return_time := 5.0 ## Deri kapandıktan sonra yüzük yeniden koparılabilene kadar, sn
@export var double_hit_guard := 0.12 ## Bir savuruş hem göze hem bedene değerse ikincisi sayılmaz, sn

@export_group("Göz ruhu görür")
@export var sight_range := 110.0 ## Önündeki ruhu bu uzaklıktan görür, px
@export var snatch_reach := 135.0 ## Kaparken elinin gözden yetiştiği uzaklık; kaçan ruh kurtulur, px
@export var snatch_tin := 45.0 ## Yakalanan ruhtan emilen Tin
@export var snatch_cooldown := 4.0
@export var snatch_windup := 0.5
@export var snatch_time := 0.9 ## Kapmanın tamamı, sn

@export_group("Kararlar")
@export var think_time := Vector2(0.6, 1.2) ## Hamleler arası en az / en çok bekleme, sn
@export var phase_two_think_time := Vector2(0.4, 0.8)
## Saldırı adı → ağırlık. Ad, aşağıdaki saldırılardan biridir; "Chase" yürümeye devam demektir.
@export var close_moves: Dictionary[StringName, float] = {&"swipe": 2.4, &"slam": 1.6, &"grab": 1.4, &"leap": 0.6}
@export var far_moves: Dictionary[StringName, float] = {&"Chase": 0.6, &"throw": 1.2, &"leap": 1.6, &"grab": 0.6}
@export var blind_far_moves: Dictionary[StringName, float] = {&"Chase": 1.0, &"leap": 1.8} ## Kör devin uzaktaki sese hamleleri
@export var swipe_attack: AttackData
@export var back_attack: AttackData ## Savurmanın dönüşü
@export var slam_attack: AttackData
@export var stomp_attack: AttackData ## Bacaklarının arasına gireni çiğner
@export var leap_attack: AttackData ## Sıçrayıp üstüne iniş
@export var grab_attack: AttackData
@export var throw_attack: AttackData

@export var underfoot := 46.0 ## Bu kadar yakındaki bacaklarının arasındadır, px
@export var underfoot_think := 0.25 ## Altına gireni çiğnemeden önce geçen süre, sn

@export_group("Sıçrayış")
@export var leap_time := 0.75 ## Havada kalma, sn
@export var leap_quake := Vector2(12.0, 0.9) ## İnince yerin sallanışı: boyu (px) ve süresi (sn)
@export var leap_height := 34.0 ## Alçak: havadayken de başı ve gözü ekranda kalır

@export_group("Yeme")
@export var bite_damage := 11.0
@export var bite_every := 1.0
@export var bites := 3
@export var toss_speed := 260.0

@export_group("Kör etme")
@export_range(0.0, 1.0) var phase_two_ratio := 0.5 ## Göz bu kadar yaralanınca dev sendeler
@export var reel_time := 1.6 ## Gözünü tutup gölcüğe yürümesi, sn
@export var reel_speed := 150.0
@export var wash_time := 6.5 ## Gölcükte gözünü yıkar; şiş bu sırada kullanılır, sn
@export var phase_shift_time := 2.6
@export var phase_two_tempo := 1.2 ## Kör devin hamleleri bu kadar hızlıdır
@export var phase_two_power := 1.2
@export var blind_frames: SpriteFrames ## Gözü dağlanmış çizim

@export_group("Faz 2: ses")
@export var hearing_memory := 3.2 ## Duyduğu yeri bu kadar aklında tutar, sn
@export var noise_interval := 0.3 ## Aynı gürültünün yeniden duyulma aralığı, sn
@export var blind_speed := 92.0 ## Sese koşar
@export_range(0.0, 1.0) var spent_ratio := 0.18 ## Can buraya inince diz çöker, ancak kılıçla ölür
@export var behead_damage := 9999.0
