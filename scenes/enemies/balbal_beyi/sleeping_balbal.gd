class_name SleepingBalbal
extends Node2D
## Uyuyan balbal: Balbal Beyi yere vurunca taştan bir Kara Gölge kalkar.
## Ruh düğümünü çözerse (SpiritSeal → open) balbal yatışır, bir daha uyanmaz.

@export var risen_scene: PackedScene ## Uyanınca doğan düşman
@export var calm_tint := Color(0.55, 0.62, 0.75)

var is_calm := false
var risen: Enemy

@onready var sprite: Sprite2D = $Sprite
@onready var seal: SpiritSeal = $Seal


func _enter_tree() -> void:
	# Düğüm kaydı her balbal için ayrı olmalı: bölümün yolu ve balbalın adı
	var seal_node := get_node_or_null(^"Seal")
	if seal_node != null and owner != null:
		seal_node.seal_id = "balbal:%s:%s" % [owner.scene_file_path, name]


## Beyin çağrısı. Yatışmış ya da zaten uyanmışsa false.
func awaken() -> bool:
	if is_calm or risen != null:
		return false
	risen = risen_scene.instantiate()
	risen.position = position
	get_parent().add_child(risen)
	risen.notice_target.call_deferred()
	sprite.hide()
	seal.hide()
	AudioManager.play_at(&"stone_crack", global_position)
	GameFeel.spawn_dust(get_parent(), global_position, 1.0)
	return true


## Ruhun çözdüğü düğüm (SpiritSeal.bound).
func open(_instant := false) -> void:
	is_calm = true
	sprite.modulate = calm_tint


func reset() -> void:
	if risen != null and is_instance_valid(risen):
		risen.queue_free()
	risen = null
	sprite.show()
	if not is_calm:
		seal.show()
