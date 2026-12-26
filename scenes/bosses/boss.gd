class_name Boss
extends Enemy
## Bossların ortak tabanı. Savaşı BossArena başlatır ve bitirir.

var arena: BossArena
var is_intangible := false ## Işınlanma ve faz geçişi sırasında vurulamaz


## Savaşın kaçıncı formundayız? Müzik yuvaları buna göre değişir (BossMusic).
func form() -> int:
	return 1


func form_count() -> int:
	return 1


func wake() -> void:
	AudioManager.play_at(stats.alert_sound, global_position)
	state_machine.transition_to(&"Chase")


## Arenada savaş başlamadan boss yerinden kıpırdamaz: ne yaklaşanı fark eder ne vurulur ne kutu koparılır.
func is_waiting() -> bool:
	return arena != null and not arena.is_fighting


func notice_target() -> void:
	if not is_waiting():
		super()


## Yenilince dağılmayıp arenada kalan boss (Erlik). Kayıtta yenilmişse arena onu silmez, `rest_beaten` çağırır.
func stays_beaten() -> bool:
	return false


func rest_beaten() -> void:
	pass


func reset() -> void:
	if arena != null and arena.is_defeated():
		return
	is_intangible = false
	super()


## Hamle adı → ağırlık listesinden rastgele seçer; barred listede olsa da seçilmez.
func pick_move(moves: Dictionary[StringName, float], barred := &"") -> StringName:
	var options := moves.duplicate()
	options.erase(barred)
	var total := 0.0
	for weight: float in options.values():
		total += weight
	var roll := randf() * total
	for move: StringName in options:
		roll -= options[move]
		if roll <= 0.0:
			return move
	return &"Chase"


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_intangible or is_waiting():
		return Hurtbox.Result.IGNORED
	return super(hit)
