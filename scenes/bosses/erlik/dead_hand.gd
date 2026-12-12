extends RootSpike
## Ölülerin eli: Erlik çağırınca hedefin bastığı yerden uzanır. Uşak ettiği canlar yakalar (İnan s. 39).

const BONE := Color(0.79, 0.73, 0.62)
const DARK := Color(0.16, 0.12, 0.14)


func _draw() -> void:
	if _age < warn_time:
		var crack := 4.0 + 8.0 * _age / warn_time
		draw_line(Vector2(-crack, 0), Vector2(crack, 0), Color(0.55, 0.75, 1.0, 0.9), 1.0)
		draw_arc(Vector2.ZERO, crack, PI, TAU, 10, Color(0.55, 0.75, 1.0, 0.35), 1.0)
		return
	var grow := clampf((_age - warn_time) / 0.08, 0.0, 1.0) * clampf((lifetime - _age) / 0.15, 0.0, 1.0)
	var wrist := Vector2(0, -height * 0.62 * grow)
	var grip := clampf((_age - warn_time) / 0.25, 0.0, 1.0)
	for outline: Array in [[4.0, DARK], [2.0, BONE]]:
		draw_line(Vector2(-1.5, 0), wrist, outline[1], outline[0])
		draw_line(Vector2(2.0, 0), wrist + Vector2(1.5, 0), outline[1], outline[0] * 0.8)
		for i in 5:
			var spread := lerpf(-1.1, 1.1, i / 4.0) * (1.0 - grip * 0.35)
			var joint := wrist + Vector2(sin(spread), -cos(spread)) * 7.0 * grow
			var tip := joint + Vector2(sin(spread - signf(spread) * 1.2 * grip), -cos(spread)) * 6.0 * grow
			draw_line(wrist, joint, outline[1], outline[0])
			draw_line(joint, tip, outline[1], outline[0] * 0.8)
