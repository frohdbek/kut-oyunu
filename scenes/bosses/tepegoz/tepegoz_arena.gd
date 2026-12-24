class_name TepegozArena
extends BossArena
## Tepegöz'ün yatağı: ocakta şişe geçirilmiş koyun, pınar gölcüğü, duvarda zincire asılı kınsız kılıç.
## Gözü yaralanan dev gölcüğe koşarken koyunu devirir, şişin akkor ucu ortaya çıkar. Şiş E ile kapılır ve alp'in silahı olur
## (`Player.borrow`): dürter, savurur. Suya eğilen devin gözüne dürtülünce onu kör eder, savaş bitince yere bırakılır.
## Dev diz çökünce zincirdeki kılıcı ruh alır ve başını o keser.

## Diz çöken dev adını sorar, alp susar: saklamaz, bilmez (MD-23). Ardından gelen sözler ve gecikmeleri, sn.
const ASKING: Array[Array] = [[&"name", 3.6], [&"silence", 2.0], [&"sword", 0.0]]

## Oyuncu o ana ilk kez varınca ekranın altında beliren sözler.
const HINTS: Dictionary[StringName, String] = {
	&"eat": "Avucunda kaldın. Yüzük burnunun dibinde: ruhun koparsın.",
	&"spit": "Dev suya eğildi. Ocakta şiş akkor: kap, gözüne dürt.",
	&"name": "«Adını de. Alp erden adını saklamak ayıptır.»",
	&"silence": "…",
	&"sword": "Ölmüyor. Zincirdeki kınsız kılıç titredi. Bedenin eli ona değmez, ruhunun eli değer.",
	&"carried": "Kınsız kılıç ruhunun elinde. Devin boynuna in.",
	&"blade": "Kılıç kınını buldu: kutunu. Ruhun artık keser: {heavy_attack}.",
}

## Devin dikildiği animasyonlar: kamera başını ve gözünü ekranda tutmak için biraz daha yükselir.
const TALL: Array[StringName] = [&"slam_windup", &"throw_windup", &"Snatch", &"Airborne"]

@export var tall_drop := 20.0 ## O anlarda zemin çizgisinin alçalması, px
@export var spit_weapon: WeaponData ## Kapılan şişin silahı
@export var ring_flag := "taki:peri_yuzugu" ## Yenilince kayda geçen ödül; Heybe'den takılır
@export var wash_offset := 80.0 ## Dev gölcüğün bu kadar ötesinde durur, yüzü ocağa dönüktür, px
@export var stab_reach := 60.0 ## Şişin vuruşu göze bu kadar yakınken onu kör eder, px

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
	if is_defeated():
		held.queue_free()
	_restore_spit()


func _physics_process(_delta: float) -> void:
	var tepegoz := boss as Tepegoz if is_instance_valid(boss) else null
	ground_drop = tall_drop if tepegoz != null and TALL.any(func(id: StringName) -> bool: return String(tepegoz.visual.sprite.animation).ends_with(id)) else 0.0
	if carrier == null:
		return
	if carrier.is_dead():
		carrier.drop_borrowed()
		return
	var giant := boss as Tepegoz
	stab_prompt.visible = giant != null and giant.state() == &"Wash"
	if stab_prompt.visible:
		stab_prompt.global_position = giant.eye.global_position + Vector2(-70.0, -44.0)


## Şişin vuruşu deve değdi: göz erişimdeyse saplanır, dev kör olur. Şiş alp'in elinde kalır.
func try_stab() -> bool:
	var giant := boss as Tepegoz
	if giant == null or giant.state() != &"Wash" or not can_stab():
		return false
	stab_prompt.hide()
	AudioManager.play_at(&"broth_sizzle", giant.eye.global_position)
	giant.blind()
	return true


func can_stab() -> bool:
	return carrier != null and carrier.horse == null and not carrier.is_spirit_out() \
			and absf(carrier.global_position.x - (boss as Tepegoz).eye.global_position.x) <= stab_reach


func pond_x() -> float:
	return pond.global_position.x


func wash_x() -> float:
	return pond_x() + wash_offset


func hint(id: StringName) -> void:
	_hud().show_subtitle(HINTS[id])


## Kılıç o sürede alınırsa ya da savaş biterse söz yarıda kalır.
func ask_name() -> void:
	for beat in ASKING:
		var giant := boss as Tepegoz if is_instance_valid(boss) else null
		if giant == null or not giant.can_be_beheaded() or sword.mode != KinsizKilic.Mode.HANGING:
			return
		hint(beat[0])
		if beat[1] > 0.0:
			await get_tree().create_timer(beat[1], false).timeout
			if not is_inside_tree():
				return


func set_spit_ready(ready: bool) -> void:
	_is_open = ready
	if ready and not _is_hot:
		_is_hot = true
		GameFeel.spawn_particles(self, $Hearth.global_position + Vector2(0, -30), 1, Color(1.0, 0.6, 0.2), 22)
		AudioManager.play_at(&"broth_sizzle", $Hearth.global_position)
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
	if carrier != null:
		var holder := carrier
		carrier = null
		holder.drop_borrowed()
	_is_hot = false
	_is_open = false
	if is_instance_valid(held):
		held.hide()
	stab_prompt.hide()
	spit.enabled = false
	$Hearth/Glow.hide()
	skewer.play(&"Empty" if is_defeated() else &"Roast")


## Şiş elden bırakıldı. Dev henüz görüyorsa ocağa döner, yeniden kapılır; kör ya da ölüyse yerde kalır.
func _on_spit_dropped() -> void:
	if carrier == null:
		return
	var holder := carrier
	carrier = null
	stab_prompt.hide()
	if boss is Tepegoz and (boss as Tepegoz).phase == 1 and not boss.is_dead():
		skewer.play(&"Hot")
		spit.enabled = _is_open
		$Hearth/Glow.visible = _is_open
		return
	held.global_position = Vector2(holder.global_position.x, global_position.y + 17.0) # Çizimdeki şiş ayaktan 20 px yukarıdadır
	held.scale.x = holder.facing
	held.show()
	AudioManager.play_at(&"block_1", held.global_position)


func _on_spit_taken() -> void:
	if not is_instance_valid(boss) or not boss is Tepegoz or not _is_hot:
		return
	carrier = spit.player
	spit.enabled = false
	skewer.play(&"Empty")
	$Hearth/Glow.hide()
	if not carrier.borrowed_dropped.is_connected(_on_spit_dropped):
		carrier.borrowed_dropped.connect(_on_spit_dropped)
	carrier.borrow(spit_weapon)
	AudioManager.play_at(&"broth_sizzle", spit.global_position)


func _on_boss_died(enemy: Enemy) -> void:
	GameManager.set_flag(ring_flag)
	GameManager.set_flag(GameManager.SPIRIT_BLADE)
	super(enemy)
	if carrier != null:
		carrier.drop_borrowed()
	get_tree().create_timer(3.5).timeout.connect(func() -> void: _hud().show_subtitle(UI.fill(HINTS[&"blade"])))
