class_name Aldaci
extends Enemy
## Aldaçı: Erlik'in elçisi. Yaklaştığı yerde kamın davulu kirlenir, ayin bozulur (İnan s. 94–95).
## Yanındaki alp büyü yapamaz: çevresinde kirli bir halka görünür, halkanın içinde büyü susar.
## Elinde silah yoktur, araya mesafe koyar: parmağıyla gösterdiğine ağır ağır süzülen bir ölü yüzü yollar (`KaraUlak`).
## Dibine girene örtüsünü açar: savurur, gözünü karartır, ayağını ağırlaştırır. Kutu koparılınca halkası söner.

@export var silence_radius := 150.0
@export var aura_color := Color(0.35, 0.12, 0.2, 0.35)
@export var shroud_attack: AttackData ## Örtüsünü açması
@export var shroud_range := 58.0
@export var shroud_cooldown := 3.4
@export var fear_blind := 1.4 ## Örtünün içini gören alp'in gözü bu kadar kararır, sn
@export var fear_slow := 1.6

var _time := 0.0
var _shroud_left := 0.0
var _combo: Array[AttackData] = []


func _ready() -> void:
	super()
	add_to_group(&"spell_silencers")
	hitbox.hit_resolved.connect(_on_hit_resolved)


func _physics_process(delta: float) -> void:
	_time += delta
	if not GameFeel.is_frozen():
		_shroud_left -= delta
	super(delta)
	queue_redraw()


func reset() -> void:
	super()
	_shroud_left = 0.0


## Bu noktadaki alp'in büyüsünü susturuyor mu?
func silences(at: Vector2) -> bool:
	return not is_dead() and not is_ripped and global_position.distance_to(at) <= silence_radius


func current_combo() -> Array[AttackData]:
	return _combo if not _combo.is_empty() else stats.combo


## Yakındakine örtüsünü açar, uzaktakini gösterir.
func can_attack() -> bool:
	if not super():
		return false
	var is_near := gap() <= shroud_range
	if is_near and _shroud_left > 0.0:
		return false
	_combo = stats.combo
	if is_near:
		_combo = [shroud_attack]
		_shroud_left = shroud_cooldown
	return true


func gap() -> float:
	return absf(target.global_position.x - global_position.x) if target != null else INF


func _on_hit_resolved(result: Hurtbox.Result) -> void:
	if hitbox.attack != shroud_attack or result != Hurtbox.Result.HIT:
		return
	target.blind(fear_blind)
	target.slow(fear_slow)


func _draw() -> void:
	if is_dead() or is_ripped:
		return
	var center := Vector2(0, -20)
	var pulse := 0.5 + 0.5 * sin(_time * 2.0)
	draw_arc(center, silence_radius, _time * 0.3, _time * 0.3 + TAU, 64, Color(aura_color, aura_color.a * (0.6 + pulse * 0.4)), 2.0)
	for i in 6:
		var angle := _time * 0.3 + i * TAU / 6.0
		draw_circle(center + Vector2.RIGHT.rotated(angle) * silence_radius, 2.0, aura_color)
