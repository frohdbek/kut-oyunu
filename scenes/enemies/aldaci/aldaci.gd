class_name Aldaci
extends Enemy
## Aldaçı: Erlik'in elçisi. Yaklaştığı yerde kamın davulu kirlenir, ayin bozulur (İnan s. 94–95).
## Yanındaki alp büyü yapamaz: çevresinde kirli bir halka görünür, halkanın içinde büyü susar.
## Asasıyla iki kez vurur; kutu koparılınca halkası söner.

@export var silence_radius := 150.0
@export var aura_color := Color(0.35, 0.12, 0.2, 0.35)

var _time := 0.0


func _ready() -> void:
	super()
	add_to_group(&"spell_silencers")


func _physics_process(delta: float) -> void:
	_time += delta
	super(delta)
	queue_redraw()


## Bu noktadaki alp'in büyüsünü susturuyor mu?
func silences(at: Vector2) -> bool:
	return not is_dead() and not is_ripped and global_position.distance_to(at) <= silence_radius


func _draw() -> void:
	if is_dead() or is_ripped:
		return
	var center := Vector2(0, -20)
	var pulse := 0.5 + 0.5 * sin(_time * 2.0)
	draw_arc(center, silence_radius, _time * 0.3, _time * 0.3 + TAU, 64, Color(aura_color, aura_color.a * (0.6 + pulse * 0.4)), 2.0)
	for i in 6:
		var angle := _time * 0.3 + i * TAU / 6.0
		draw_circle(center + Vector2.RIGHT.rotated(angle) * silence_radius, 2.0, aura_color)
