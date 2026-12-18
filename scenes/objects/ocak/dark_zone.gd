class_name DarkZone
extends Node2D
## Karanlık geçit: içindeki alp'in çevresi kararır. İçindeki her sönük ocak (`ColdHearth`) yandıkça karanlık çekilir.

@export var size := Vector2(640, 160) ## Sol üst köşesi düğümün yeridir
@export var dark := Color(0.13, 0.09, 0.11)
@export var fade_time := 0.8

var is_inside := false

var _lit_share := -1.0


func _physics_process(_delta: float) -> void:
	var level := owner as Level
	if level == null:
		return
	var inside := Rect2(global_position, size).has_point(level.player.global_position)
	var share := lit_share() if inside else 0.0
	if inside == is_inside and is_equal_approx(share, _lit_share):
		return
	is_inside = inside
	_lit_share = share
	level.player.set_ambient(dark.lerp(level.deep_ambient, share) if inside else level.deep_ambient, fade_time)


## İçindeki ocakların yanan payı.
func lit_share() -> float:
	var all := 0
	var lit := 0
	for hearth: ColdHearth in get_tree().get_nodes_in_group(&"cold_hearths"):
		if Rect2(global_position, size).has_point(hearth.global_position):
			all += 1
			lit += int(hearth.is_lit)
	return lit / float(all) if all > 0 else 0.0
