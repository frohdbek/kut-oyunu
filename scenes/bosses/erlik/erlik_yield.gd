extends EnemyState
## Erlik ölmez, diz çöker (MD-34): yenilince dağılmadan olduğu yerde kalır, alacağından vazgeçmez.
## Durumun adı "Dead"dir, çünkü savaş onun için bitmiştir: vurulmaz, yol kesmez, saldırmaz.

@export var kut_moment := 0.9 ## Diz çöktükten sonra Kut'un oyuncuya aktığı an, sn

var is_settled := false ## Kayıttan geldi: Kut da söz de verilmiştir. Yoksa sözü `ErlikArena` söyletir

var _time := 0.0
var _pose := &"Yield"

@onready var boss: ErlikHan = owner


func enter() -> void:
	_time = 0.0
	_pose = &"Yielded" if is_settled else &"Yield"
	if not is_settled:
		GameFeel.spawn_dust(boss.get_parent(), boss.global_position, 1.6)


func physics_update(delta: float) -> void:
	boss.apply_friction(delta)
	# Durum değişince görsel "Dead" çizimini açar; hanın kendi pozu onun yerine geçer
	if boss.visual.sprite.animation != _pose:
		boss.visual.play(_pose)
	elif _pose == &"Yield" and not boss.visual.sprite.is_playing():
		_pose = &"Yielded"
	var before := _time
	_time += delta
	if is_settled:
		return
	if before < kut_moment and _time >= kut_moment:
		GameFeel.release_kut(boss.get_parent(), boss.hurtbox.global_position, boss.stats.kut_reward)
		is_settled = true
