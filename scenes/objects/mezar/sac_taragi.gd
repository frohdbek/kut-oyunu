class_name SacTaragi
extends Lever
## Albastı'nın saçını tavana bağlayan kemik tarak. Saç buradan tavan boyunca `bound` perdeye uzanır; tarak çekilince
## tel tel geri kaçar ve perde çekilir. Albastı ölünce kendiliğinden çözüktür.

@export var strand: PackedVector2Array ## Saçın yolu: taraktan perdeye, yerel
@export var flee_time := 1.1 ## Saçın yol boyunca kaçışı, sn

var _fled := 0.0 ## 0 gergin, 1 bütünüyle gitmiş
var _time := 0.0


func _ready() -> void:
	super()
	UI.write(look.prompt, "{interact}: Tarağı çek")
	if AlbastiIzi.is_gone() and not is_pulled:
		_set_pulled(true)


func pull() -> void:
	if is_pulled:
		return
	GameManager.set_flag(_flag())
	SaveManager.save_game()
	is_pulled = true
	look.enabled = false
	sprite.play(&"Pulled")
	AudioManager.play_at(&"tirnak_surt", global_position)
	GameFeel.shake(1.5)
	var run := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	run.tween_property(self, "_fled", 1.0, flee_time).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	run.tween_callback(func() -> void: AudioManager.play(&"al_soluk"))
	if bound != null:
		run.tween_callback(bound.open)


func _set_pulled(instant: bool) -> void:
	super(instant)
	_fled = 1.0


func _process(delta: float) -> void:
	_time += delta
	if _fled < 1.0:
		queue_redraw()


func _draw() -> void:
	if _fled >= 1.0 or strand.size() < 2:
		return
	var total := 0.0
	for i in strand.size() - 1:
		total += strand[i].distance_to(strand[i + 1])
	for lock in 7:
		var points := PackedVector2Array()
		var gone := total * _fled
		var walked := 0.0
		for i in strand.size() - 1:
			var length := strand[i].distance_to(strand[i + 1])
			var side := (strand[i + 1] - strand[i]).orthogonal().normalized()
			for step in int(length / 8.0) + 1:
				var along := walked + step * 8.0
				if along < gone:
					continue
				var bow := sin(along * 0.045 + lock * 1.3 + _time * 1.1) * 2.6 + (lock - 3) * 1.7 * (0.55 + 0.45 * sin(along * 0.02))
				points.append(strand[i] + (strand[i + 1] - strand[i]) * (step * 8.0 / length) + side * bow)
			walked += length
		if points.size() > 1:
			draw_polyline(points, [Color("0b0a12"), Color("1d1a28"), Color("322d40"), Color("4d465c")][lock % 4], 2.0 if lock % 3 == 0 else 1.0)


func can_be_untied() -> bool:
	return false # Demirden değil kemikten: elle çekilir
