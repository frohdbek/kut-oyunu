class_name StaminaComponent
extends Node
## Dayanıklılık. Harcandıktan kısa süre sonra kendiliğinden dolar.

signal changed(current: float, maximum: float)

@export var max_stamina := 100.0
@export var regen_rate := 45.0 ## Saniyede dolan miktar
@export var regen_delay := 0.5 ## Harcamadan sonra dolmaya başlama gecikmesi, sn

var current := 0.0
var regen_multiplier := 1.0
var boost := 1.0 ## Süreli dolma çarpanı (sarf eşyaları)

var _delay_left := 0.0


func _ready() -> void:
	reset()


func _physics_process(delta: float) -> void:
	if _delay_left > 0.0:
		_delay_left -= delta
	elif current < max_stamina:
		current = minf(current + regen_rate * regen_multiplier * boost * delta, max_stamina)
		changed.emit(current, max_stamina)


func reset() -> void:
	current = max_stamina
	regen_multiplier = 1.0
	_delay_left = 0.0
	changed.emit(current, max_stamina)


## Souls kuralı: biraz stamina varsa eylem yapılabilir, eksik kalan kısım affedilir.
func try_spend(amount: float) -> bool:
	if is_empty():
		return false
	drain(amount)
	return true


func drain(amount: float) -> void:
	current = maxf(current - amount, 0.0)
	_delay_left = regen_delay
	changed.emit(current, max_stamina)


## Anında dolar ve dolma gecikmesini siler (sarf eşyası).
func gain(amount: float) -> void:
	current = minf(current + amount, max_stamina)
	_delay_left = 0.0
	changed.emit(current, max_stamina)


func is_empty() -> bool:
	return current <= 0.0
