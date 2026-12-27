@tool
class_name OrmanDekoru
extends Sprite2D
## Yanan ormanın duran parçaları. Tek sahne, `kind` çizimi seçer; düğümün yeri parçanın ayağıdır.

const LOOKS := { ## çizim, ayak
	&"agac1": [preload("res://assets/sprites/yg_agac1_lit.tres"), Vector2(65, 296)],
	&"agac2": [preload("res://assets/sprites/yg_agac2_lit.tres"), Vector2(65, 296)],
	&"agac3": [preload("res://assets/sprites/yg_agac3_lit.tres"), Vector2(65, 296)],
	&"yarali1": [preload("res://assets/sprites/yg_yarali1_lit.tres"), Vector2(65, 296)],
	&"yarali2": [preload("res://assets/sprites/yg_yarali2_lit.tres"), Vector2(65, 296)],
	&"asili": [preload("res://assets/sprites/yg_asili_lit.tres"), Vector2(48, 62)],
	&"kutuk": [preload("res://assets/sprites/yg_kutuk_lit.tres"), Vector2(32, 46)],
	&"tomruk": [preload("res://assets/sprites/yg_tomruk_lit.tres"), Vector2(75, 38)],
	&"siper": [preload("res://assets/sprites/yg_siper_lit.tres"), Vector2(60, 128)],
	&"aski": [preload("res://assets/sprites/yg_aski_lit.tres"), Vector2(36, 62)],
	&"aski_yanik": [preload("res://assets/sprites/yg_aski_yanik_lit.tres"), Vector2(36, 62)],
	&"kazan": [preload("res://assets/sprites/yg_kazan_lit.tres"), Vector2(22, 44)],
	&"kazan_devrik": [preload("res://assets/sprites/yg_kazan_devrik_lit.tres"), Vector2(30, 28)],
	&"eyer": [preload("res://assets/sprites/yg_eyer_lit.tres"), Vector2(28, 28)],
	&"eyer_yanik": [preload("res://assets/sprites/yg_eyer_yanik_lit.tres"), Vector2(28, 28)],
	&"sac": [preload("res://assets/sprites/yg_sac_lit.tres"), Vector2(8, 46)],
}

@export_enum("agac1", "agac2", "agac3", "yarali1", "yarali2", "asili", "kutuk", "tomruk", "siper", "aski", "aski_yanik", "kazan", "kazan_devrik", "eyer", "eyer_yanik", "sac") var kind := "agac1":
	set(value):
		kind = value
		_dress()
@export var is_flipped := false:
	set(value):
		is_flipped = value
		_dress()


func _ready() -> void:
	_dress()


func _dress() -> void:
	var look: Array = LOOKS[StringName(kind)]
	texture = look[0]
	centered = false
	flip_h = is_flipped
	offset = -look[1] if not is_flipped else Vector2(look[1].x - texture.get_width(), -look[1].y)
