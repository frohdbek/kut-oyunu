class_name SacredTree
extends Interactable
## Dilek ağacı: dinlenme ve kayıt noktası. Dinlenmenin sonuçlarını bölüm (Level) uygular.

signal rest_requested(tree: SacredTree)

@export var tree_id := "" ## Bölüm içinde benzersiz olmalı; kayıtta kullanılır
@export var dormant_tint := Color(0.6, 0.6, 0.7)

@onready var visual: Node2D = $Visual


func _ready() -> void:
	super()
	interacted.connect(func() -> void: rest_requested.emit(self))
	set_active(false)


## Son dinlenilen ağaç parlak görünür.
func set_active(active: bool) -> void:
	visual.modulate = Color.WHITE if active else dormant_tint
