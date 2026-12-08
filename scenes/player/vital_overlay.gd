class_name VitalOverlay
extends CanvasLayer
## Can azalınca ekran kenarı kalp atışıyla kararır ve kalp duyulur; yaralanınca bir an kızarır.

@export_range(0.0, 1.0) var low_ratio := 0.3 ## Can bu oranın altındayken kalp atar
@export var beat_gap := Vector2(0.8, 1.25) ## Atışlar arası, sn: ölüme yakın ve eşiğin hemen altında
@export_range(0.0, 1.0) var low_amount := 0.4
@export_range(0.0, 1.0) var beat_amount := 0.22
@export_range(0.0, 1.0) var hurt_amount := 0.75
@export var hurt_fade := 2.4 ## Yaralanma kızarıklığının saniyede sönen miktarı

var amount := 0.0 ## Kenar karartısının şu anki oranı

var _last_health := 0.0
var _hurt := 0.0
var _beat := 0.0
var _beat_left := 0.0
var _rest := 0.0

@onready var health: HealthComponent = $"../Health"
@onready var veil: ColorRect = $Veil


func _ready() -> void:
	_last_health = health.current
	health.changed.connect(_on_health_changed)
	veil.hide()


func _process(delta: float) -> void:
	var ratio := health.current / health.max_health
	var is_low := ratio > 0.0 and ratio <= low_ratio
	_beat_left -= delta
	if is_low and _beat_left <= 0.0:
		_beat_left = lerpf(beat_gap.x, beat_gap.y, ratio / low_ratio)
		_beat = 1.0
		AudioManager.play(&"heartbeat")
	_beat *= exp(-5.0 * delta)
	_hurt = move_toward(_hurt, 0.0, hurt_fade * delta)
	_rest = move_toward(_rest, low_amount * (1.0 - ratio * 0.5 / low_ratio) if is_low else 0.0, delta)
	amount = clampf(_rest + _beat * beat_amount * float(is_low) + _hurt, 0.0, 1.0)
	veil.visible = amount > 0.005
	if veil.visible:
		(veil.material as ShaderMaterial).set_shader_parameter(&"amount", amount)


func _on_health_changed(current: float, maximum: float) -> void:
	if current < _last_health and maximum > 0.0:
		_hurt = maxf(_hurt, clampf((_last_health - current) / maximum * 2.0, 0.25, 1.0) * hurt_amount)
	_last_health = current
