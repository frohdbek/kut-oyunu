class_name Kulakli
extends Enemy
## Yerin dibinin kulaklı devi (Ögel M1 s. 540, 544–545): gözüyle değil kulağıyla bekler.
## Dinlerken yürüyen alp'i duymaz; koşan, takla atan, vuran ya da kımız içen alp'i uzaktan duyar
## ve sesin geldiği yerde bir halka belirir (kör Tepegöz'ün ses halkası). Ruh sessizdir.
## Dibine kadar sokulan yürüyeni de sezer.

const NOISY_STATES: Array[StringName] = [
	&"Sprint", &"Roll", &"LightAttack", &"HeavyAttack", &"AirAttack", &"SpecialAttack", &"Execute", &"Heal", &"Cast",
]

@export var hearing_range := 300.0 ## Sesi duyduğu en uzak yatay mesafe
@export var touch_range := 30.0 ## Bu kadar yakına gelen sessiz alp'i de sezer
@export var noise_ring: PackedScene = preload("res://scenes/bosses/tepegoz/noise_ring.tscn")


func can_sense_target(distance: float) -> bool:
	if state_machine.current == null or state_machine.current.name != &"Idle":
		return super(distance)
	return hears_target()


## Dinlerken: sessiz alp ancak dibine gelince, sesli alp duyma menzilinde sezilir.
func hears_target() -> bool:
	if not super.can_sense_target(hearing_range):
		return false
	if super.can_sense_target(touch_range):
		return true
	if target.state_machine.current.name in NOISY_STATES:
		var ring: Node2D = noise_ring.instantiate()
		ring.position = target.global_position - get_parent().global_position
		get_parent().add_child(ring)
		return true
	return false
