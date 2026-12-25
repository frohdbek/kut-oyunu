class_name KorDerisi
extends EyeGlow
## Domuzun derisinin altındaki korlar: dövüşte belli belirsizdir. Domuz öldükten sonra, hava kararınca açığa çıkar
## ve sönmez.

@export var faint := 0.22
@export var bright := Color(4.4, 3.0, 1.9)
@export var beat := 0.32 ## Ölü bedende sönüp parlamanın hızı, 1/sn

var reveal := 0.0 ## 0 derinin altında, 1 karanlıkta

var _time := 0.0

@onready var halo: Sprite2D = $Halo


func _process(delta: float) -> void:
	super(delta)
	_time += delta
	var breath := 1.0 if UI.is_calm() else 0.86 + 0.14 * sin(_time * TAU * beat)
	var strength := lerpf(faint, breath, reveal)
	modulate.a = 1.0
	self_modulate = Color.WHITE.lerp(bright, reveal) # Hale kendi rengini korur
	self_modulate.a = strength
	halo.modulate.a = 0.2 * reveal * breath


func show_up(duration: float) -> void:
	create_tween().tween_property(self, "reveal", 1.0, duration).set_trans(Tween.TRANS_SINE)
