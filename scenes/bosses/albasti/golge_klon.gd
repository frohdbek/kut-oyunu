class_name GolgeKlon
extends Enemy
## Albastı'nın gölge klonu: bir kez saldırıp dağılan hayalet. Üzüt gibi kılıç ve ok içinden geçer:
## geçen silah klonu dalgalandırır, hiç yaralamaz. Yalnızca ruh kutunu koparırsa ya da büyü değerse dağılır.
## Bedendeyken yarı saydam görünür, ruh çıkınca tam.

@export var ghost_alpha := 0.55 ## Bedendeyken saydamlık
@export var ripple_time := 0.35 ## Silah geçince dalgalanma süresi, sn

var lit_height := 33.0 ## ArenaDarkness: ateşin aydınlattığı yeri, ayaktan yukarı
var _ripple: Tween
var _ready_done := false


func _ready() -> void:
	super()
	add_to_group(&"enemies")
	add_to_group(&"spirit_sight")
	visual.modulate.a = ghost_alpha
	_ready_done = true


## Klon yeniden doğmaz: bölüm sıfırlanırsa söner.
func reset() -> void:
	if _ready_done:
		queue_free()
		return
	super()


func can_be_ripped() -> bool:
	return not is_dead()


## Ruh kutunu koparınca dağılır.
func rip_kut(_duration: float) -> void:
	die()


func show_spirit(active: bool) -> void:
	if is_dead():
		return
	create_tween().tween_property(visual, "modulate:a", 1.0 if active else ghost_alpha, 0.3)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_dead():
		return Hurtbox.Result.IGNORED
	if hit.attack.is_spell:
		visual.flash()
		die()
		return Hurtbox.Result.HIT
	_pass_through(hit.direction)
	return Hurtbox.Result.IGNORED


## Silah içinden geçer: klon saydamlaşıp yana dalgalanır.
func _pass_through(direction: int) -> void:
	if _ripple != null and _ripple.is_running():
		return
	AudioManager.play_at(&"spirit_leave", global_position)
	var rest_alpha := visual.modulate.a
	_ripple = create_tween()
	_ripple.tween_property(visual, "modulate:a", 0.15, ripple_time * 0.3)
	_ripple.parallel().tween_property(visual, "position:x", direction * 4.0, ripple_time * 0.3)
	_ripple.tween_property(visual, "modulate:a", rest_alpha, ripple_time * 0.7)
	_ripple.parallel().tween_property(visual, "position:x", 0.0, ripple_time * 0.7)
