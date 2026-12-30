class_name Kindling
extends Node2D
## Yakılıp söndürülebilen ateş (mangal, ocak): hale ve ışık (`FlickerLight`), alev çizimi ve kıvılcımlar birlikte.
## Sönükken alev çizilmez, çanak kararır; ışık ve kıvılcım yoktur. Boss arenaları savaşla yakar (Erlik'in otağı).

@export var lit_at_start := true
@export var kindle_time := 0.5 ## Alevin büyüme süresi, sn
@export var unlit_tint := Color(0.25, 0.22, 0.24)

var is_lit := false

@onready var glow: FlickerLight = $Glow
@onready var sprite: CanvasItem = $Sprite
@onready var embers: CanvasItem = get_node_or_null(^"Embers")


func _ready() -> void:
	set_lit(lit_at_start, true)


func set_lit(lit: bool, instant := false) -> void:
	is_lit = lit
	var time := 0.0 if instant or UI.is_calm() else kindle_time
	var tween := create_tween().set_parallel()
	tween.tween_property(glow, "lit", 1.0 if lit else 0.0, time)
	tween.tween_property(sprite, "modulate", Color.WHITE if lit else unlit_tint, time)
	tween.tween_property(sprite, "material:shader_parameter/snuff", 0.0 if lit else 1.0, time)
	if embers != null:
		embers.visible = lit
	if lit and not instant:
		AudioManager.play_at(&"kam_alaz", global_position)
