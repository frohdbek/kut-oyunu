class_name SariAlbastiStats
extends EnemyStats
## Sarı Albastı'nın bütün sayıları: data/enemies/sari_albasti.tres.

@export_group("Kararlar")
@export var think_time := Vector2(0.45, 0.95)
@export_range(0.0, 1.0) var rage_ratio := 0.5 ## Canı bunun altına inince iki kez koşar, daha az düşünür
@export var rage_think_scale := 0.65
## Kız kılığında ve teke kılığında hamle (durum adı) → ağırlık
@export var girl_close: Dictionary[StringName, float] = {&"Attack": 3.0, &"Teleport": 1.0}
@export var girl_far: Dictionary[StringName, float] = {&"Chase": 0.6, &"Teleport": 2.0}
@export var goat_close: Dictionary[StringName, float] = {&"Hoof": 2.2, &"Charge": 1.0}
@export var goat_far: Dictionary[StringName, float] = {&"Charge": 2.4, &"Hoof": 1.0}
@export var girl_moves := 3 ## Kız kılığında bu kadar hamleden sonra tekeye döner
@export var goat_moves := 4 ## Teke kılığı kendiliğinden bu kadar hamle sürer

@export_group("Teke")
@export var goat_frames: SpriteFrames
@export var goat_offset := Vector2(-80, -122)
@export_range(0.0, 1.0) var pelt_ratio := 0.45 ## Postun geçirdiği hasar payı
@export var goat_speed := 92.0
@export var charge_attack: AttackData
@export var charge_speed := 330.0
@export var charge_repeat := 1 ## Öfkeliyken duvardan dönüp bu kadar daha koşar
@export var wall_margin := 40.0
@export var wall_stun := 2.2 ## Duvara toslayınca sersemlediği süre; kılığı da düşer
@export var hoof_attack: AttackData ## Şahlanıp üstüne iniş
@export var rip_stun := 3.0 ## Ruh postu koparınca
@export var shift_time := 0.9

@export_group("Kız")
@export var teleport_fade := 0.28
@export var teleport_distance := 52.0

@export_group("Yalvarış")
@export_range(0.0, 1.0) var plea_ratio := 0.3 ## Bir kez, canı bunun altına inince diz çöküp söz verir
@export var plea_time := 2.6
@export var plea_glow := Color(1.0, 0.82, 0.4) ## Yalvarırken vurulmaz; değen kılıç bu renkte kayar
@export var plea_line := "Dokunma bana, yiğit. Bir daha kimseye yaklaşmam."
@export var pelt_hint := "Post kılıcı tutuyor. Kılığı ruh koparır, duvar da düşürür."
