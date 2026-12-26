class_name CanKandili
extends Node2D
## Boş kandil: ruh taşıdığı canı buraya koyar. Can yanarken `bound` (saç perdesi) çekilir; ruh canı geri alabilir,
## o zaman perde yeniden uzanır. Aynı perdeyi tutan kandillerin hepsi yanmalıdır. `settles` açık olanlar yanınca bütün kandiller ve perdeler kalıcı çözülür, kayda geçer.

const FLAME := Vector2(0, -34)

@export var bound: SacPerde
@export var untie_time := 0.4
@export var settles := false
@export var set_id := "can_suyu" ## Kayıtta bütün takımın adı

var can: CanIsigi
var is_settled := false


func _ready() -> void:
	add_to_group(&"spirit_seals")
	add_to_group(&"kandiller")
	if GameManager.has_flag(_flag()) or AlbastiIzi.is_gone():
		_settle.call_deferred(true)


func flame_point() -> Vector2:
	return global_position + FLAME


func can_be_untied() -> bool:
	if is_settled:
		return false
	return (CanIsigi.carried(get_tree()) != null) == (can == null)


func untie() -> void:
	var held := CanIsigi.carried(get_tree())
	if can == null and held != null:
		if held.lamp != null:
			held.lamp.let_go()
		take_in(held)
		AudioManager.play_at(&"can_koy", global_position)
		if settles and _is_answered():
			for lamp: CanKandili in get_tree().get_nodes_in_group(&"kandiller"):
				lamp._settle(false)
			GameManager.set_flag(_flag())
			SaveManager.save_game()
	elif can != null and held == null: # Geri alınan can taşınırken eski kandilini unutmaz: ruh dönerse oraya döner
		can.is_carried = true
		can.modulate.a = 1.0
		AudioManager.play_at(&"can_al", global_position)
		if bound != null:
			bound.close()


func take_in(light: CanIsigi) -> void:
	can = light
	light.is_carried = false
	light.lamp = self
	light.modulate.a = 1.0
	if bound != null and _is_answered():
		bound.open()


## Perdesini tutan bütün kandiller yanıyor mu.
func _is_answered() -> bool:
	for lamp: CanKandili in get_tree().get_nodes_in_group(&"kandiller"):
		if lamp.bound == bound and lamp.can == null:
			return false
	return true


## Can buradan alınıp başka kandile kondu ya da suya döndü.
func let_go() -> void:
	can = null
	if bound != null:
		bound.close()


# Kapı çözülünce hiçbir perde geri gelmez.
func _settle(instant: bool) -> void:
	is_settled = true
	if bound != null:
		bound.open(instant)


func _flag() -> String:
	return "%s:%s" % [owner.scene_file_path if owner != null else "", set_id]
