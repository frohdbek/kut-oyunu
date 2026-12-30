extends AnimatedSprite2D
## Hayaletken lacivert gövdenin içinde yüzü ve gözleri seçilsin: gövdeyle aynı karenin yalnızca yüzünü kendi renginde gösterir.

const SOLID := 0.5 ## Kılıca açıkken gövde zaten kendi rengindedir

var _power := 0.0

@onready var _boss := owner as Albasti


func _process(delta: float) -> void:
	var body := _boss.visual.sprite
	var wants := _boss.shown_form == 3 and not _boss.is_dead()
	var goal := (1.0 if _boss.is_ghost else SOLID) if wants and _boss.state_machine.current.name != &"PhaseShift" or wants and _boss.is_ghost else 0.0
	_power = move_toward(_power, goal, delta * 2.5)
	visible = _power > 0.01 and not _boss.is_dead() and _boss.visual.visible
	if not visible:
		return
	sprite_frames = body.sprite_frames
	animation = body.animation
	frame = body.frame
	transform = _boss.visual.transform * body.transform
	var paint := material as ShaderMaterial
	paint.set_shader_parameter(&"face", _boss.points().face(animation, frame))
	paint.set_shader_parameter(&"power", _power * _boss.visual.visibility * (1.0 - _boss.visual.dissolve))
