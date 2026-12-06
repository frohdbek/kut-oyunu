class_name PlaceholderVisual
extends CharacterVisual
## Sprite'ı henüz çizilmemiş karakterler: dikdörtgen gövde, dönen silah, varsa kalkan.
## Sprite gelince düğüm SpriteVisual ile değiştirilir.

@export_range(-180, 180, 1, "radians_as_degrees") var rest_angle := deg_to_rad(125)
@export_range(-180, 180, 1, "radians_as_degrees") var windup_angle := deg_to_rad(-60)
@export_range(-180, 180, 1, "radians_as_degrees") var swing_angle := deg_to_rad(110)

@onready var weapon: Node2D = $Weapon
@onready var shield: CanvasItem = get_node_or_null(^"Shield")


func play(animation: StringName) -> void:
	super(animation)
	if shield != null:
		shield.visible = animation not in [&"Hurt", &"Stunned", &"Dead"]


func show_attack(hitbox: Hitbox) -> void:
	super(hitbox)
	var progress := hitbox.progress()
	match hitbox.phase:
		Hitbox.Phase.WINDUP:
			weapon.rotation = lerpf(rest_angle, windup_angle, ease(progress, 0.4))
		Hitbox.Phase.ACTIVE:
			weapon.rotation = lerpf(windup_angle, swing_angle, progress)
		Hitbox.Phase.RECOVERY:
			weapon.rotation = lerpf(swing_angle, rest_angle, progress)
		_:
			weapon.rotation = rest_angle
