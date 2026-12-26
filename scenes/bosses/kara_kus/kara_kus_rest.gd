extends EnemyState
## Kara Kuş ölmez, yatışır: düğümler çözülünce yuvasına çöker, alp'in geçişini izler. Adı "Dead"dir çünkü savaş
## onun için bitmiştir: vurulmaz, yol kesmez (Erlik'inki gibi, erlik_yield.gd).

@export var kut_moment := 1.0
@export var kneel_time := 7.5 ## Sonra başını kaldırır, yuvasında oturur

var is_settled := false

var _time := 0.0

@onready var boss: KaraKus = owner


func enter() -> void:
	_time = kneel_time if is_settled else 0.0


func physics_update(delta: float) -> void:
	boss.apply_friction(delta)
	var before := _time
	_time += delta
	(boss.visual as KaraKusVisual).hold(&"Landed" if _time >= kneel_time else &"Stunned")
	if not is_settled and before < kut_moment and _time >= kut_moment:
		is_settled = true
		GameFeel.release_kut(boss.get_parent(), boss.hurtbox.global_position, boss.stats.kut_reward)
