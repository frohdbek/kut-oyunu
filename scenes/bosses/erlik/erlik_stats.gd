class_name ErlikStats
extends EnemyStats
## Erlik Han'ın bütün sayıları. data/enemies/erlik.tres üzerinden ayarlanır.
## Oyuncunun yanı `PlayerStats` içindedir: kut koparmanın bedeli `rip_cost`, birliğin bedeli `unity_drain`.

@export_group("Formlar")
@export_range(0.0, 1.0) var form_two_ratio := 0.66 ## Can bu orana inince ikinci form
@export_range(0.0, 1.0) var form_three_ratio := 0.33
@export var tempo := Vector3(1.0, 1.1, 1.2) ## Formlara göre hazırlık ve toparlanma hızı
@export var power := Vector3(1.0, 1.0, 1.1) ## Formlara göre hasar çarpanı
@export var rest := Vector3(1.0, 0.85, 0.75) ## Formlara göre hamleler arası bekleme, sn
@export var moves_one: Array[ErlikMove] = []
@export var moves_two: Array[ErlikMove] = []
@export var moves_three: Array[ErlikMove] = []

@export_group("Form 1: hanın zinciri")
@export var collect_time := 4.5 ## Hanın zinciri çözülünce diz çöktüğü süre, sn

@export_group("Form 2: hanın kutu")
@export var rip_kneel := 3.6 ## Kutu koparılınca diz çöktüğü süre, sn
@export var open_time := 7.0 ## Koparıldıktan sonra kılıca açık kaldığı süre (diz çökme dahil), sn
@export var servant: PackedScene
@export var servant_count := 2
@export var shift_two_time := 3.6 ## Form 2'ye geçişin süresi, sn

@export_group("Form 3: kutun bedenle birliği")
@export var shift_three_time := 6.4 ## Form 3'e geçişin süresi, sn
@export_range(0.0, 1.0) var snap_moment := 0.62 ## Gerilen kutun geri fırladığı an, geçişin oranı
@export var snap_fling := Vector2(520, 260) ## Kut geri fırlayınca alp'in savrulduğu hız, px/sn
@export var snap_fling_over := Vector2(460, 430) ## Ardı duvarsa: Erlik'in üstünden aşırı savruluş
@export var snap_room := 200.0 ## Alp'in ardında bundan az yer varsa öbür yana savrulur, px
@export var form_three_frames: SpriteFrames
@export var form_three_scale := 1.12

@export_group("Yerden çıkanlar")
@export var flame_scene: PackedScene
@export var flame_attack: AttackData
@export var wave_count := 6 ## Yere inen kılıcın iki yanında yürüyen alev
@export var wave_spacing := 32.0
@export var wave_gap := 92.0 ## İlk alevin Erlik'ten uzaklığı; içerisi güvenli
@export var wave_delay := 0.1 ## Ardışık alevlerin arası, sn
@export var hand_scene: PackedScene ## Ölülerin elleri: hedefin altından çıkar
@export var hand_attack: AttackData
@export var hand_count := 3
@export var hand_delay := 0.6
@export var inferno_spacing := 72.0 ## Ocak taşınca çıkan alev sütunlarının arası; aradan geçilir
@export var inferno_delay := 1.1 ## İkinci dalganın gecikmesi, sn

@export_group("İpucu")
@export_multiline var hint_two := "Kılıç hanın kutuna çarpıyor. Onu Erlik'ten ruhun sökebilir."
@export_multiline var hint_three := "Kılıç işlemiyor. Kutun bedeninle birken vur."
