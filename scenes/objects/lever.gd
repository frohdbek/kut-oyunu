class_name Lever
extends Node2D
## Kol: beden E ile çeker, bağladığını (`bound`, open(instant) bilen nesne) açar ve kayda geçer (`kol:<bölüm>:<id>`).
## `partner` verilmişse kol takılıdır: öbür yandaki ruh düğümü (SpiritSeal, bound = bu kol) çözülüyken çekilebilir.
## Süreli düğüm geri bağlanınca kol yeniden takılır. Kılıç taşıyan ruh kolu uzaktan çeker (Spirit.target).

const FLAG := "kol:"

@export var lever_id := ""
@export var bound: Node2D
@export var partner: SpiritSeal ## Kolu tutan düğüm; yoksa kol serbesttir
@export_multiline var stuck_line := "Kol kıpırdamıyor. Öbür yanda bir şey onu tutuyor."

var is_pulled := false
var is_free := true

@onready var look: Interactable = $Look
@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	is_free = partner == null
	UI.write(look.prompt, "{interact}: Kolu çek")
	look.interacted.connect(pull)
	add_to_group(&"spirit_seals")
	if GameManager.has_flag(_flag()):
		_set_pulled(true)


## Ruh düğümü çözüldü (SpiritSeal.bound).
func open(_instant := false) -> void:
	is_free = true


## Süreli düğüm geri bağlandı.
func close() -> void:
	if not is_pulled:
		is_free = false


func pull() -> void:
	if is_pulled:
		return
	if not is_free:
		AudioManager.play_at(&"block_1", global_position)
		var level := owner as Level
		if level != null:
			level.hud.show_subtitle(stuck_line)
		return
	GameManager.set_flag(_flag())
	SaveManager.save_game()
	AudioManager.play_at(&"gate", global_position)
	_set_pulled(false)


func _set_pulled(instant: bool) -> void:
	is_pulled = true
	is_free = true
	look.enabled = false
	sprite.play(&"Pulled")
	if bound == null:
		return
	if instant: # Kayıttan açılırken bağlanan nesne sahnede daha sonra gelebilir, hazır olması beklenir
		bound.open.call_deferred(true)
	else:
		bound.open(false)


func _flag() -> String:
	return "%s%s:%s" % [FLAG, owner.scene_file_path if owner != null else "", lever_id]


## Ruh kılıcıyla kol çekilir (GameManager.has_spirit_blade).
func can_be_untied() -> bool:
	return GameManager.has_spirit_blade() and not is_pulled and is_free


func untie() -> void:
	pull()
