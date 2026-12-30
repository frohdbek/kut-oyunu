class_name AlbastiVisual
extends SpriteVisual
## Uyarı parıltısı her formun kendi çiziminde, vuran elinde, saçında ya da gözünde çakar.

var fade := 0.0 ## Ölümde sönen renk
var melt := 0.0 ## Ölümde yere akan beden


func _update_paint() -> void:
	super()
	_paint.set_shader_parameter(&"fade", fade)
	_paint.set_shader_parameter(&"melt", melt)


func warn(attack: AttackData) -> void:
	super(attack)
	var points := (owner as Albasti).points()
	if points == null or attack.glint_offset == Vector2.ZERO:
		return
	var id := sprite.animation
	var last := sprite.sprite_frames.get_frame_count(id) - 1
	glint.position = points.glint(id, last if String(id).ends_with("_windup") else sprite.frame)
