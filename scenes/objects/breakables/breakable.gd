class_name Breakable
extends Area2D
## Kırılabilir küçük nesne: her vuruş, takla ya da atla üstünden geçmek kırar. Yolu kesmez.
## İçinden sık sık tamgalı yarmak, çok seyrek bir yudum kımız çıkar; dinlenince yerine gelir, kayda geçmez.

@export var data: BreakableData
@export var loot_reach := 420.0 ## Alp bundan uzaktayken kırılan (tuzak, hortum) bir şey vermez, px
@export var sure_coins := 0 ## Sıfırdan büyükse içinden hep bu kadar yarmak çıkar (girişte öğretmek için)

var is_broken := false

@onready var sprite: Sprite2D = $Sprite
@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	add_to_group(&"breakables")
	sprite.texture = data.texture
	# Yan yana duranlar aynı görünmesin.
	sprite.flip_h = posmod(int(global_position.x / 16.0), 2) == 1
	var rect := RectangleShape2D.new()
	rect.size = data.size
	for shape: CollisionShape2D in [$CollisionShape2D, $Hurtbox/CollisionShape2D]:
		shape.shape = rect
		shape.position = Vector2(0, -data.size.y * 0.5)
	hurtbox.handler = _receive_hit


func _physics_process(_delta: float) -> void:
	if is_broken:
		return
	for body: Node2D in get_overlapping_bodies():
		var player := body as Player
		if player != null and (player.horse != null or player.state_machine.current.name == &"Roll") and absf(player.velocity.x) > 60.0:
			shatter(1 if player.velocity.x > 0.0 else -1)
			return


func reset() -> void:
	is_broken = false
	sprite.show()
	hurtbox.set_deferred(&"monitorable", true)


func shatter(direction: int) -> void:
	if is_broken:
		return
	is_broken = true
	sprite.hide()
	hurtbox.set_deferred(&"monitorable", false)
	var middle := global_position + Vector2(0, -data.size.y * 0.5)
	AudioManager.play_at(data.sound, middle)
	GameFeel.spawn_dust(get_parent(), global_position, data.dust)
	var field := GameFeel.debris(get_parent())
	if field != null:
		var share := 1.0 if GameFeel.effects_level() > 0 else 0.4
		field.shards(middle, direction, data.shards, int(data.shard_count * share))
	_spill()


# IGNORED döner: vuruş ne Tin kazandırır ne de düşmana değmiş sayılır, savrulması sürer.
func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	shatter(hit.direction)
	return Hurtbox.Result.IGNORED


func _spill() -> void:
	var level := owner as Level
	if level == null:
		return
	var player := level.player
	if player.global_position.distance_to(global_position) > loot_reach:
		return
	var has_flask := GameManager.has_flag(TulumPickup.FLAG) or not GameManager.is_in_giris()
	if sure_coins <= 0 and has_flask and randf() < data.flask_chance and player.flask.charges < player.flask.max_charges:
		player.flask.set_charges(player.flask.charges + 1)
		AudioManager.play_at(&"drink", global_position)
		level.hud.show_subtitle("Kırıkların arasında bir yudum kımız kalmış.")
	elif level.gives_kut and (sure_coins > 0 or randf() < data.coin_chance):
		var amount := sure_coins if sure_coins > 0 else randi_range(data.coins.x, data.coins.y)
		GameManager.add_goods(GameManager.COIN, amount, GameManager.COIN_LIMIT)
		var burst := YarmakBurst.new()
		burst.position = position
		get_parent().add_child(burst)
		burst.setup(amount, player)
