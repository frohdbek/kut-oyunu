class_name AttackData
extends Resource
## Tek bir saldırının tüm sayıları. Oyuncu, düşman ve bosslar aynı yapıyı kullanır.

enum Force { LIGHT, HEAVY, LAUNCH } ## Sarsar, uzun sarsar, yere serer

## Uyarı: altın savuşturulur, buz mavisi yalnızca kalkanla tutulur, kızıldan yalnızca takla kurtarır (OT-203).
enum Warning { PARRY, BLOCK, ROLL }

@export_group("Zamanlama")
@export var windup := 0.15 ## Hazırlık (telegraph), sn
@export var active := 0.08 ## Vuruşun geçerli olduğu süre, sn
@export var recovery := 0.25 ## Toparlanma, sn

@export_group("Etki")
@export var damage := 20.0
@export var poise_damage := 20.0 ## Düşmanın duruşunu kırma gücü
@export var knockback := 70.0
@export var force := Force.LIGHT ## Duruşu kırılan düşmanın tepkisi; vuruş izi ve parçacıklar da buna göre büyür
@export var stamina_cost := 16.0 ## Yalnızca oyuncu harcar
@export var block_stamina_cost := 25.0 ## Bloklayanın kaybettiği stamina
@export var can_be_parried := true
@export var can_be_blocked := true ## Tuzaklarda kapalı: kalkan değil takla kurtarır
@export var outruns_roll := false ## Takla yalnızca ilk anında kurtarır (`PlayerStats.tight_iframe`); kalkan durdurur
@export var roll_window := 0.0 ## 0 değilse o ilk anın süresi budur, sn
@export var poison := 0.0 ## İsabet edince `poison_time` boyunca götürdüğü toplam can (yalnızca alp'i zehirler)
@export var poison_time := 6.0
@export var is_spell := false ## Kam büyüsünün vuruşu; kılıcın geçtiği üzüt yalnızca buna dağılır
@export var is_spirit := false ## Ruhani bir yaratığın vuruşu (Albastı, klonlar); Kızıl Şerit buna karşı korur
@export var spares_footing := false ## Yerdeki alp'i savurur ama bastığı dalın ucundan düşürmez
@export var breaks_guard := false ## Kalkanı yarar: hasar vermez ama kalkanlı düşman sersemler
@export var radial := false ## Yönü saldırandan değil hedefin konumundan alır (yere çakılma gibi)
@export var lunge_speed := 50.0 ## Vuruş sırasında ileri atılma hızı
@export var leap_speed := 0.0 ## 0 değilse vuruş anında bu hızla yukarı sıçrar (düşmanlar)
@export var plunge_speed := 0.0 ## 0 değilse havadaki vuruş bu hızla aşağı dalar, yere değince biter (oyuncu)
@export var projectile: PackedScene ## Atanırsa yakın vuruş yerine bunu fırlatır (düşmanlar)

@export_group("Alan")
@export var size := Vector2(34, 32)
@export var offset := Vector2(24, -24) ## Sağa bakarken, ayak noktasına göre merkez

@export_group("Görünüm")
@export var animation := "" ## SpriteVisual için animasyon ön eki: <ad>_windup, _active, _recovery
@export var slash_arc := true ## Vuruş sırasında hilal çizilsin mi? Isırma ve dürtmede kapalı
@export var slash_reverse := false ## Hilal aşağıdan yukarı çizilsin
@export var slash_angles := Vector2(-95, 70) ## Hilalin üst ve alt ucu, derece: 0 ileri, -90 yukarı, 90 aşağı
@export var slash_thrust := false ## Hilal yerine düz dürtüş izi
@export var glint_offset := Vector2.ZERO ## Vuruştan hemen önce parlayan nokta (silahın ucu, göz); sıfırsa parlamaz

@export_group("Ses")
@export var windup_sound := &"" ## Hazırlıkta; görmeden de kaçılabilsin diye
@export var swing_sound := &"" ## Vuruş anında, ıskalasa da
@export var hit_sound := &"hit" ## Hedefe değince

@export_group("Vuruş hissi")
@export_range(0, 10) var hit_stop_frames := 3
@export var shake := 2.0
@export var impact_shake := 0.0 ## 0 değilse silah yere iner: toz kalkar, ekran bu kadar sarsılır


func leaves_trail() -> bool:
	return (slash_arc or slash_thrust) and projectile == null


func warning() -> Warning:
	if not can_be_blocked:
		return Warning.ROLL
	return Warning.PARRY if can_be_parried else Warning.BLOCK
