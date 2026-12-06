class_name SacredTree
extends Interactable
## Dilek ağacı: dinlenme ve kayıt noktası. Dinlenmenin sonuçlarını bölüm (Level) uygular.

signal rest_requested(tree: SacredTree)

@export var tree_id := "" ## Bölüm içinde benzersiz olmalı; kayıtta kullanılır
@export var dormant_tint := Color(0.6, 0.6, 0.7)
@export var guide_lines: PackedStringArray ## Asena'nın bu ağaçta söyledikleri

@onready var visual: Node2D = $Visual
@onready var light: Node2D = $Light
@onready var asena: Asena = $Asena


func _ready() -> void:
	super()
	asena.lines = guide_lines
	interacted.connect(func() -> void: rest_requested.emit(self))
	set_active(false)


## Son dinlenilen ağaç parlak görünür ve ışık saçar.
func set_active(active: bool) -> void:
	visual.modulate = Color.WHITE if active else dormant_tint
	light.visible = active
