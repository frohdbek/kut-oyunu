class_name HitchingPost
extends Sprite2D
## At bağlama kazığı. Alp yanından bir kez geçince kazık bağlanır (kayda geçer).
## At bulunduysa E ile yol menüsü açılır: bağlı kazıklardan birine atıyla gider.

## Bütün kazıklar: kimlik → [ad, bölüm]. Yol menüsü bu sırayla dizer.
const POSTS := {
	"oba_bozkir": ["Oba Bozkırı", "res://scenes/levels/oba/yagmalanmis_oba.tscn"],
	"kurgan_bati": ["Kurgan Yazısı: Oba yolu", "res://scenes/levels/yazi/kurgan_yazisi.tscn"],
	"kurgan_agac": ["Kurgan Yazısı: Balbal dizisi", "res://scenes/levels/yazi/kurgan_yazisi.tscn"],
	"ak_bati": ["Ak Yazı: Dağın ardı", "res://scenes/levels/yazi/ak_yazi.tscn"],
	"ak_dogu": ["Ak Yazı: Bayterek'in dibi", "res://scenes/levels/yazi/ak_yazi.tscn"],
	"yer_ucu": ["Yer Ucu: Kökün yanı", "res://scenes/levels/yer_ucu/yer_ucu.tscn"],
}

signal travel_requested(post: HitchingPost)

@export var post_id := ""
@export var arrival_offset := Vector2(-56, 0) ## Yolculukla gelen alp'in yeri; at kazığın solunda bekler

@onready var touch: Area2D = $Touch
@onready var road: Interactable = $Road


func _ready() -> void:
	add_to_group(&"hitching_posts")
	touch.body_entered.connect(_on_touched)
	road.interacted.connect(func() -> void: travel_requested.emit(self))


func _process(_delta: float) -> void:
	road.enabled = can_travel()


func is_bound() -> bool:
	return GameManager.has_flag(GameManager.POST + post_id)


## At bulunmuş ve gidilecek başka bağlı kazık var.
func can_travel() -> bool:
	return is_bound() and GameManager.has_flag(Horse.FLAG) and not destinations().is_empty()


## Bu kazıktan gidilebilecek bağlı kazıklar.
func destinations() -> Array[String]:
	var found: Array[String] = []
	for id: String in POSTS:
		if id != post_id and GameManager.has_flag(GameManager.POST + id):
			found.append(id)
	return found


static func post_name(id: String) -> String:
	return POSTS[id][0] if POSTS.has(id) else id


static func post_level(id: String) -> String:
	return POSTS[id][1] if POSTS.has(id) else ""


func _on_touched(body: Node2D) -> void:
	if body is Player and not is_bound():
		GameManager.set_flag(GameManager.POST + post_id)
		AudioManager.play_at(&"seal_untie", global_position)
