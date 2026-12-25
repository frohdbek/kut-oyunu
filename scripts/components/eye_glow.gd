class_name EyeGlow
extends AnimatedSprite2D
## Işıktan etkilenmeyen parlayan katman (`<ad>_glow`): karanlıkta da yanan göz, köz, şimşek. `Visual` içinde
## `Sprite`'ın yanına konur ve onun karesini izler.

@onready var _visual: SpriteVisual = get_parent()
@onready var _sprite: AnimatedSprite2D = get_node(^"../Sprite")


func _process(_delta: float) -> void:
	if sprite_frames.has_animation(_sprite.animation):
		animation = _sprite.animation
		frame = _sprite.frame
	scale = _sprite.scale
	skew = _sprite.skew
	modulate.a = 1.0 - _visual.dissolve
