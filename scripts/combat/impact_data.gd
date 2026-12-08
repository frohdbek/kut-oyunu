class_name ImpactData
extends Resource
## Bir darbe türünün hissi: duruş, sarsıntı, iz, kan, ışık, titreşim. Dosyaları data/impacts/ içinde.
## Saldırının kendi sayılarına (AttackData.hit_stop_frames, shake) eklenir.

@export_group("Zaman")
@export_range(0, 20) var extra_stop := 0 ## Saldırının hit-stop'una eklenen kare
@export var slow_time := 0.0 ## Duruştan sonraki ağır çekim, sn
@export_range(0.1, 1.0) var slow_rate := 0.4 ## Ağır çekimin başındaki hız; sona doğru 1'e döner

@export_group("Kamera")
@export var shake_scale := 1.0
@export var kick_scale := 1.0 ## Ekranın darbe yönüne itilmesi
@export_range(0.0, 0.2) var zoom := 0.0 ## Bir an yaklaşma oranı

@export_group("İz")
@export var reach := 14.0 ## Uzun kolun boyu, px
@export var width := 3.0
@export_range(0.0, 1.0) var cross_arm := 0.0 ## Çapraz kolun uzun kola oranı
@export var rays := 0
@export_range(0.0, 2.0) var ring := 0.0 ## Halkanın uzun kola oranı
@export var duration := 0.16
@export var tint := Color(0, 0, 0, 0) ## Saydam değilse hedefin kan rengi yerine

@export_group("Sıçrayanlar")
@export var drops := 8 ## Kan veya gölge özü; yere düşüp iz bırakır
@export var sparks := 0 ## Demir kıvılcımı

@export_group("Işık")
@export var light_energy := 0.6
@export var light_scale := 0.7
@export var flash_time := 0.1 ## Hedefin silüet parlaması, sn

@export_group("Ses ve titreşim")
@export var stinger_sound := &"" ## Saldırının vuruş sesine eklenen ses
@export var duck_db := 0.0 ## Müzik ve ortam bu kadar kısılır
@export var rumble := Vector2.ZERO ## Gamepad: ince ve kalın motor, 0–1
@export var rumble_time := 0.12
