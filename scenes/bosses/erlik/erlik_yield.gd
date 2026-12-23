extends EnemyState
## Erlik ölmez, diz çöker (MD-34): yenilince dağılmadan olduğu yerde kalır, alacağından vazgeçmez.
## Durumun adı "Dead"dir, çünkü savaş onun için bitmiştir: vurulmaz, yol kesmez, saldırmaz.

@export var kut_moment := 0.9 ## Diz çöktükten sonra Kut'un oyuncuya aktığı an, sn
@export var speak_moment := 1.8 ## Son sözü, sn; zafer yazısı belirdikten sonra

var is_settled := false ## Kayıttan geldi: Kut da söz de verilmiştir

var _time := 0.0

@onready var boss: ErlikHan = owner


func enter() -> void:
	_time = 0.0
	if not is_settled:
		GameFeel.spawn_dust(boss.get_parent(), boss.global_position, 1.6)


func physics_update(delta: float) -> void:
	boss.apply_friction(delta)
	if boss.visual.sprite.animation != &"Stunned":
		boss.visual.play(&"Stunned")
	var before := _time
	_time += delta
	if is_settled:
		return
	if before < kut_moment and _time >= kut_moment:
		GameFeel.release_kut(boss.get_parent(), boss.hurtbox.global_position, boss.stats.kut_reward)
	if before < speak_moment and _time >= speak_moment:
		is_settled = true
		boss.speak_beaten()
