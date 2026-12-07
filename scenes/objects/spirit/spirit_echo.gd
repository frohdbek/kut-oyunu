class_name SpiritEcho
extends Node2D
## Ataların yankısı: yalnızca ruh görür, ruh yaklaşınca bir söz söyler.

@export_multiline var line := ""
@export var hear_range := 60.0
@export var fade_time := 0.4
@export_range(0.0, 1.0) var seen_alpha := 0.65

var _is_seen := false
var _has_spoken := false


func _ready() -> void:
	modulate.a = 0.0


func _physics_process(_delta: float) -> void:
	if not _is_seen or _has_spoken:
		return
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if player.spirit.global_position.distance_to(global_position + player.spirit.chest) <= hear_range:
		_has_spoken = true
		(owner as Level).hud.show_subtitle(line)


func show_spirit(active: bool) -> void:
	_is_seen = active
	_has_spoken = false
	create_tween().tween_property(self, "modulate:a", seen_alpha if active else 0.0, fade_time)
