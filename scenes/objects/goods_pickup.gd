class_name GoodsPickup
extends Pickup
## Yerde parıldayan eşya (GoodsData): alınınca heybenin Eşyalar sekmesinde görünür. Hikâyeyi açıklaması anlatır.

@export var goods: GoodsData
@export var hover_height := 12.0
@export var pickup_flag := "" ## Sarf eşyası için: bu yerdeki tanenin alındığını gösteren kayıt adı
@export var amount := 1
@export var world_frames: SpriteFrames ## Doluysa yerde simge yerine bu canlı çizim durur

var _time := 0.0

@onready var visual: Node2D = $Visual


func _ready() -> void:
	if title.is_empty(): # Verilmemişse eşyanın kendi adı ve açıklaması görünür
		title = goods.display_name
	if description.is_empty():
		description = goods.description.get_slice("\n\n", 0)
	super()
	if not is_queued_for_deletion():
		$Visual/Icon.texture = goods.icon
		if world_frames != null:
			_show_world()


func _process(delta: float) -> void:
	_time += delta
	visual.position.y = roundf(-hover_height + sin(_time * 2.2) * 2.0)


func _show_world() -> void:
	$Visual/Icon.hide()
	hover_height = maxf(hover_height, 24.0)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = world_frames
	visual.add_child(sprite)
	sprite.play(&"Idle")


func flag() -> String:
	return pickup_flag if not pickup_flag.is_empty() else goods.save_flag()


func grant(player: Player) -> void:
	for i in amount:
		goods.grant(player)
