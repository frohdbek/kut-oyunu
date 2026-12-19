class_name TepegozArena
extends BossArena
## Tepegöz'ün yatağı: ocakta şişe geçirilmiş koyun, pınar gölcüğü, duvarda zincire asılı kınsız kılıç.
## Gözü yaralanan dev gölcüğe koşarken koyunu devirir, şişin akkor ucu ortaya çıkar. Şiş E ile kapılır, elde taşınır,
## suya eğilen devin gözünün dibinde saldırı tuşuyla saplanır. Diz çöktüğünde zincirin düğümü ruhla çözülür.

## Oyuncu o ana ilk kez varınca ekranın altında beliren sözler.
const HINTS: Dictionary[StringName, String] = {
	&"eat": "Avucunda kaldın. Yüzük burnunun dibinde: ruhun koparsın.",
	&"spit": "Dev suya eğildi. Ocakta şiş akkor.",
	&"sword": "Ölmüyor. Zincirdeki kınsız kılıç titredi, düğümünü ruh çözer.",
}

@export var ring_flag := "taki:peri_yuzugu" ## Yenilince kayda geçen ödül; Heybe'den takılır
@export var wash_offset := 80.0 ## Dev gölcüğün bu kadar ötesinde durur, yüzü ocağa dönüktür, px
@export var stab_reach := 44.0 ## Şişi taşıyan göze bu kadar yakınken saplar, px

var carrier: Player ## Kızgın şişi taşıyan

var _is_hot := false
var _is_open := false ## Dev suya koşuyor ya da yıkanıyor: şiş kapılabilir

@onready var pond: Marker2D = $Pond
@onready var spit: Interactable = $Hearth/Spit
@onready var sword: KinsizKilic = $Sword
@onready var skewer: AnimatedSprite2D = $Hearth/Skewer
@onready var held: AnimatedSprite2D = $Held
@onready var stab_prompt: Label = $StabPrompt


func _ready() -> void:
	super()
	spit.interacted.connect(_on_spit_taken)
	held.play(&"Held")
	_restore_spit()


func _physics_process(_delta: float) -> void:
	if carrier == null:
		return
	if carrier.is_dead() or carrier.swallowed_by != null:
		_put_back()
		return
	held.global_position = carrier.global_position + Vector2(carrier.facing * 22.0, 0.0)
	held.scale.x = carrier.facing
	var giant := boss as Tepegoz
	var is_washing := giant != null and giant.state() == &"Wash"
	stab_prompt.visible = is_washing
	if is_washing:
		stab_prompt.global_position = giant.eye.global_position + Vector2(-70.0, -44.0)
	if is_washing and can_stab() and Input.is_action_just_pressed(&"light_attack"):
		carrier = null
		held.hide()
		stab_prompt.hide()
		_is_hot = false
		skewer.play(&"Empty")
		AudioManager.play_at(&"broth_sizzle", giant.eye.global_position)
		giant.blind()


func can_stab() -> bool:
	return carrier != null and carrier.horse == null and not carrier.is_spirit_out() \
			and absf(carrier.global_position.x - (boss as Tepegoz).eye.global_position.x) <= stab_reach


func pond_x() -> float:
	return pond.global_position.x


func wash_x() -> float:
	return pond_x() + wash_offset


func hint(id: StringName) -> void:
	_hud().show_subtitle(HINTS[id])


func set_spit_ready(ready: bool) -> void:
	_is_open = ready
	if ready and not _is_hot:
		_is_hot = true
		GameFeel.spawn_particles(self, $Hearth.global_position + Vector2(0, -30), 1, Color(1.0, 0.6, 0.2), 22)
		AudioManager.play_at(&"broth_sizzle", $Hearth.global_position)
	if not ready and carrier != null:
		_put_back()
	spit.enabled = ready and carrier == null
	$Hearth/Glow.visible = ready and carrier == null
	if carrier == null and skewer.animation != &"Empty":
		skewer.play(&"Hot" if _is_hot else &"Roast")


func set_knot_ready(ready: bool) -> void:
	sword.set_knot_ready(ready)


func reset() -> void:
	super()
	_restore_spit()
	sword.restore()
	for rock in get_tree().get_nodes_in_group(&"thrown_rocks"):
		rock.queue_free()


func _restore_spit() -> void:
	carrier = null
	_is_hot = false
	_is_open = false
	held.hide()
	stab_prompt.hide()
	spit.enabled = false
	$Hearth/Glow.hide()
	skewer.play(&"Empty" if is_defeated() else &"Roast")


## Fırsat kaçtı ya da taşıyan düştü: şiş ocağa döner, dev yeniden suya koşunca yine kapılır.
func _put_back() -> void:
	carrier = null
	held.hide()
	stab_prompt.hide()
	skewer.play(&"Hot")
	spit.enabled = _is_open
	$Hearth/Glow.visible = _is_open


func _on_spit_taken() -> void:
	if not is_instance_valid(boss) or not boss is Tepegoz or not _is_hot:
		return
	carrier = spit.player
	spit.enabled = false
	skewer.play(&"Empty")
	$Hearth/Glow.hide()
	held.show()
	AudioManager.play_at(&"broth_sizzle", spit.global_position)


func _on_boss_died(enemy: Enemy) -> void:
	GameManager.set_flag(ring_flag)
	super(enemy)
