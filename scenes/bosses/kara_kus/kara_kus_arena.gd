class_name KaraKusArena
extends BossArena
## Kara Kuş'un yuvası. İlk gelişte girişten önce tek kare her şeyi anlatır: yavru, boynundaki kara düğüm, ipin ucunda ana.
## Yeni anlarda ekranın altında kısa söz belirir (`HINTS`); hepsi savaş başına bir kez.

const HINTS: Dictionary[StringName, String] = {
	&"knot": "Ana gökteyken kılıç az keser. Yavrunun düğümünü ruhun çözsün, yanına iner.",
	&"branch": "Hayal dallara ruhun dokunsun: bir süre bedenini taşırlar.",
	&"split": "Gök tutuldu, tüyüne kılıç geçmez. Düğüm ikiye bölündü: iki yavru da çözülmeli.",
	&"half": "Yarısı çözüldü. Bağlanmadan öbür yavruya yetiş.",
	&"glance": "Kılıç işlemiyor. İki yavrunun düğümü de çözük olmalı.",
}

@export var tale := "Yavruların boynunda kara düğüm. Ucu ananın yüreğinde."
@export var tale_time := 4.2

var _told: Dictionary[StringName, bool] = {}

@onready var chicks: Array[ChickKnot] = [$Chick1, $Chick2]


func reset() -> void:
	super()
	_told.clear()


func prelude(player: Player) -> void:
	boss.set_physics_process(false)
	var chick := chicks[0]
	for other in chicks:
		if absf(other.global_position.x - boss.global_position.x) < absf(chick.global_position.x - boss.global_position.x):
			chick = other
	intro = INTRO_SCENE.instantiate()
	add_child(intro)
	intro.focus = Vector2((boss.global_position.x - chick.global_position.x) * 0.5, -74)
	intro.play(chick, player, null, "", tale, true, tale_time)
	for beat in 2:
		await get_tree().create_timer(1.1 if beat == 0 else 1.6, false).timeout
		if not is_fighting:
			return
		chick.cry_out()
		AudioManager.play_at(&"yavru_cik", chick.global_position)
	if is_instance_valid(intro) and intro.is_blocking():
		await intro.finished
	chick.calm()


func _begin(player: Player) -> void:
	await super(player)
	if not is_fighting:
		return
	_tell_after(1.5, &"knot")
	_tell_after(13.0, &"branch")


func hint(id: StringName) -> void:
	if _told.has(id) or not is_fighting:
		return
	_told[id] = true
	_hud().show_subtitle(HINTS[id])


## Üçüncü formda ikisi de çözük mü?
func both_loose() -> bool:
	return chicks.all(func(chick: ChickKnot) -> bool: return chick.is_loose())


## Ana yere indi: yavruların düğümü o kalkana dek bağlanmaz.
func hold_chicks(time: float) -> void:
	for chick in chicks:
		chick.hold(time)


func retie_chicks() -> void:
	for chick in chicks:
		chick.reset()


func _tell_after(time: float, id: StringName) -> void:
	get_tree().create_timer(time, false).timeout.connect(func() -> void:
		if is_inside_tree() and is_instance_valid(boss) and (boss as KaraKus).phase == 1:
			hint(id))
