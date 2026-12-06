class_name KutPile
extends Area2D
## Ölüm yerinde kalan Kut. Dokununca geri alınır.

signal collected

@export var pulse_speed := 3.0

var _time := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# Diriliş karesinde fizik motoru oyuncuyu hâlâ ölüm yerinde görür; hemen toplanmasın.
	monitoring = false
	for i in 2:
		await get_tree().physics_frame
	monitoring = true


func _process(delta: float) -> void:
	_time += delta
	modulate.a = 0.75 + 0.25 * sin(_time * pulse_speed)


func _on_body_entered(body: Node2D) -> void:
	if body is Player and not body.is_dead():
		collected.emit()
		queue_free()
