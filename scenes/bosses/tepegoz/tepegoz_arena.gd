class_name TepegozArena
extends BossArena
## Tepegöz'ün yatağı: ocak ve kızgın şiş, pınar gölcüğü, duvarda zincire asılı kınsız kılıç.
## Dev gölcükte gözünü yıkarken ocaktaki şiş kapılır; diz çöktüğünde zincirin düğümü ruhla çözülür.

@export var ring_flag := "taki:peri_yuzugu" ## Yenilince kayda geçen ödül; takı sistemi gelince takılır

@onready var pond: Marker2D = $Pond
@onready var spit: Interactable = $Hearth/Spit
@onready var sword: KinsizKilic = $Sword


func _ready() -> void:
	super()
	spit.interacted.connect(_on_spit_taken)
	set_spit_ready(false)


func pond_x() -> float:
	return pond.global_position.x


func set_spit_ready(ready: bool) -> void:
	spit.enabled = ready
	$Hearth/Glow.visible = ready


func set_knot_ready(ready: bool) -> void:
	sword.set_knot_ready(ready)


func reset() -> void:
	super()
	set_spit_ready(false)
	sword.restore()
	for rock in get_tree().get_nodes_in_group(&"thrown_rocks"):
		rock.queue_free()


func _on_spit_taken() -> void:
	if not is_instance_valid(boss) or not boss is Tepegoz:
		return
	set_spit_ready(false)
	AudioManager.play_at(&"broth_sizzle", spit.global_position)
	(boss as Tepegoz).blind()


func _on_boss_died(enemy: Enemy) -> void:
	GameManager.set_flag(ring_flag)
	super(enemy)
