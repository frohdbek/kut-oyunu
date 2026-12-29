class_name ItemDrop
extends Node2D
## Düşmandan düşen eşya: yere düşüp parıldar, E ile alınır ve heybeye girer. Dinlenince kaybolur.

@export var fall_gravity := 620.0
@export var pop_speed := 110.0 ## Düşerken önce bu hızla yukarı sıçrar
@export var bob_height := 2.0
@export var bob_speed := 2.4

var item: ItemData
var is_resting := false

var _velocity := Vector2.ZERO
var _time := 0.0

@onready var icon: Sprite2D = $Icon
@onready var glow: Sprite2D = $Glow
@onready var take: Interactable = $Take


func _ready() -> void:
	add_to_group(&"item_drops")
	icon.texture = item.icon
	take.interacted.connect(_on_taken)
	_velocity = Vector2(0.0, -pop_speed)
	AudioManager.play_at(&"equip", global_position)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	if is_resting:
		icon.position.y = -14.0 + sin(_time * bob_speed) * bob_height
		glow.modulate.a = 0.4 + sin(_time * bob_speed * 1.3) * 0.1
		return
	_velocity.y += fall_gravity * delta
	var motion := _velocity * delta
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + motion + Vector2(0, 1), 1)
	var hit := space.intersect_ray(query)
	if hit.is_empty() or motion.y < 0.0:
		global_position += motion
		return
	global_position = hit.position
	is_resting = true
	take.enabled = true


func _on_taken() -> void:
	var player := take.player
	item.grant(player)
	var level := get_parent() as Level
	if level != null:
		level.hud.show_title(item.display_name)
		var slot := GameManager.quick_slots.find(item.id) if item is ConsumableData else -1
		level.hud.show_subtitle(tr("Heybeye girdi.  {inventory}: ") + tr("Heybe" if item is ConsumableData or item is GoodsData else "Heybe'den kuşan") if slot == -1 else tr("Kemere girdi.  %d: Kullan") % (slot + 1))
	if level != null:
		level.guide.teach(item)
	SaveManager.save_game()
	AudioManager.play(&"level_up")
	queue_free()
