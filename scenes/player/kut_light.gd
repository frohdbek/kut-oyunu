class_name KutLight
extends FlickerLight
## Günsüz yerde (Tamu) alp'in kutu çevresini aydınlatır: göğsünde durur, ruh çıkınca onunla gider.
## Ruhu bedene mühürleyen takı (Peri Yüzüğü) takılıyken söner. Bölüm açar (`Level.kut_light`).
## Düşük efektte hale ve titreme yoktur, gerçek ışık kalır: yolu görmek ayara bağlı olmamalı.

@export var heeds_seal := true ## Kapalıysa mühürlü ruhta da yanar (Kara Kuş'un tutulması: alp seçilmeli)
@export var fade_time := 0.7 ## Yanma ve sönme süresi, sn
@export var unity_glow := 1.25 ## Kut bedenle birken ışığın çarpanı
@export var follow := 9.0 ## Ruhun ya da bedenin ardından gelme hızı, 1/sn

var _flicker := flicker

@onready var player: Player = get_parent()


func _ready() -> void:
	super()
	_add_light(LIT_FROM, -1, energy * back_energy) # Arka duvar çok koyudur, ayrıca aydınlanır
	top_level = true
	_flicker = flicker
	lit = 1.0 if shines() else 0.0
	global_position = _home()
	GraphicsSettings.changed.connect(_apply_effects)
	_apply_effects()


func _process(delta: float) -> void:
	lit = move_toward(lit, (unity_glow if player.is_united else 1.0) if shines() else 0.0, delta / fade_time)
	var home := _home()
	# Diriliş ve yolculuk gibi sıçramalarda ardında sürüklenmez
	var far := global_position.distance_to(home) > 260.0
	global_position = home if far else global_position.lerp(home, 1.0 - exp(-follow * delta))
	super(delta)


func shines() -> bool:
	return not player.is_dead() and (not heeds_seal or player.is_united or not player.worn_talismans().any(
			func(talisman: TalismanData) -> bool: return talisman.seals_spirit))


func _home() -> Vector2:
	return player.spirit.global_position if player.spirit.visible else player.spirit.home()


func _apply_effects() -> void:
	var low: bool = GraphicsSettings.effects == GraphicsSettings.Effects.LOW
	self_modulate.a = 0.0 if low else 1.0
	flicker = 0.0 if low else _flicker
