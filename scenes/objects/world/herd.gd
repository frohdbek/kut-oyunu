class_name Herd
extends Node2D
## Yılkı: bozkırda başıboş otlayan at sürüsü. Düz yere konur; çarpışmaz, vurulamaz.
## Yaya yaklaşınca ürküp kaçar. Alp atla dörtnal geçerken sürü bir süre yanında koşar.

enum Mode { GRAZE, FLEE, RUN_WITH, RETURN }

@export var sheets: Array[SpriteFrames] = [] ## Atların çizimleri; sırayla dağıtılır
@export var count := 6
@export var roam := 150.0 ## Otlarken yuvadan en çok bu kadar uzaklaşır, px
@export var spook_reach := 120.0 ## Yaya bu kadar yaklaşınca ürker
@export var ride_reach := 260.0 ## Dörtnaldaki alp bu kadar yakından geçerse sürü katılır
@export var ride_speed_min := 150.0 ## Sürünün katıldığı en düşük atlı hızı
@export var flee_speed := 200.0
@export var flee_time := 2.4
@export var return_speed := 60.0
@export var lane := -6.0 ## Sürü yolun biraz gerisinde, px
@export var tint := Color(0.82, 0.82, 0.88)

var animals: Array[Dictionary] = []

var _random := RandomNumberGenerator.new()
var _tiles: TileMapLayer
var _heights: Dictionary[int, float] = {}


func _ready() -> void:
	add_to_group(&"herds")
	_random.seed = hash(name)
	var amount := count if LivingWorld.effects(self) > 0 else ceili(count * 0.5)
	for i in amount:
		var sprite := AnimatedSprite2D.new()
		sprite.sprite_frames = sheets[i % sheets.size()] if not sheets.is_empty() else null
		sprite.centered = false
		sprite.offset = Vector2(-48, -76)
		sprite.modulate = tint
		var paint := ShaderMaterial.new()
		paint.shader = SpriteVisual.SHADER
		sprite.material = paint
		add_child(sprite)
		var home := (i - (amount - 1) * 0.5) * roam * 2.0 / maxf(amount, 1) + _random.randf_range(-12.0, 12.0)
		var animal := {sprite = sprite, x = home, home = home, speed = 0.0, mode = Mode.GRAZE,
				timer = _random.randf_range(1.0, 4.0), pace = _random.randf_range(0.9, 1.06), y = lane - _random.randf_range(0.0, 5.0)}
		animals.append(animal)
		_place(animal)
		_set_anim(animal, &"Graze")
		_face(animal, -1 if _random.randf() < 0.5 else 1)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	var player := _player()
	for animal in animals:
		_think(animal, player, delta)
		animal.x += animal.speed * delta
		_place(animal)


func _think(animal: Dictionary, player: Player, delta: float) -> void:
	var at := global_position + Vector2(animal.x, 0.0)
	var gap := player.global_position.x - at.x if player != null else INF
	var near := player != null and absf(gap) < ride_reach and absf(player.global_position.y - at.y) < 80.0
	var galloping := near and player.horse != null and absf(player.velocity.x) > ride_speed_min
	animal.timer -= delta
	if galloping:
		animal.mode = Mode.RUN_WITH
		animal.timer = 1.2
		animal.speed = move_toward(animal.speed, player.velocity.x * animal.pace, 300.0 * delta)
	elif player != null and player.horse == null and absf(gap) < spook_reach and animal.mode != Mode.FLEE:
		animal.mode = Mode.FLEE
		animal.timer = flee_time * animal.pace
		animal.speed = -signf(gap) * flee_speed * animal.pace
		AudioManager.play_at(&"hoof", at)
	match animal.mode:
		Mode.FLEE, Mode.RUN_WITH:
			if animal.timer <= 0.0:
				animal.mode = Mode.RETURN
			elif animal.mode == Mode.RUN_WITH and not galloping:
				animal.speed = move_toward(animal.speed, 0.0, 120.0 * delta)
		Mode.RETURN:
			# Koşu bitince yavaşlar, yuvası uzaktaysa ağır ağır döner.
			var back: float = animal.home - animal.x
			var wanted := 0.0 if absf(back) < roam else signf(back) * return_speed
			animal.speed = move_toward(animal.speed, wanted, 160.0 * delta)
			if absf(back) < roam and absf(animal.speed) < 4.0:
				animal.mode = Mode.GRAZE
				animal.timer = _random.randf_range(2.0, 5.0)
		Mode.GRAZE:
			animal.speed = 0.0
			if animal.timer <= 0.0: # Arada başını kaldırıp bakınır
				_set_anim(animal, &"Idle" if animal.sprite.animation == &"Graze" else &"Graze")
				animal.timer = _random.randf_range(2.0, 6.0)
	if absf(animal.speed) > 8.0:
		_face(animal, 1 if animal.speed > 0.0 else -1)
		_set_anim(animal, &"Gallop")
		animal.sprite.speed_scale = clampf(absf(animal.speed) / 200.0, 0.45, 1.3)
	elif animal.sprite.animation == &"Gallop":
		_set_anim(animal, &"Idle")
		animal.sprite.speed_scale = 1.0


func is_running() -> bool:
	return animals.any(func(animal: Dictionary) -> bool: return absf(animal.speed) > 8.0)


func _place(animal: Dictionary) -> void:
	animal.sprite.position = Vector2(roundf(animal.x), animal.y + _ground(animal.x))


## Yürüdüğü yerdeki zeminin yuvaya göre yüksekliği, px. Bozkır basamaklı inip çıkar; sürü de onunla.
func _ground(x: float) -> float:
	if _tiles == null:
		_tiles = get_parent().get_node_or_null(^"Tiles") as TileMapLayer
		if _tiles == null:
			return 0.0
	var column := floori((global_position.x + x) / 16.0)
	if _heights.has(column):
		return _heights[column]
	var home := _tiles.local_to_map(_tiles.to_local(global_position))
	var height := 0.0
	for dy in range(-4, 5):
		var cell := Vector2i(column, home.y + dy)
		if _tiles.get_cell_source_id(cell) != -1 and _tiles.get_cell_source_id(cell + Vector2i.UP) == -1:
			height = dy * 16.0
			break
	_heights[column] = height
	return height


func _set_anim(animal: Dictionary, animation: StringName) -> void:
	var sprite: AnimatedSprite2D = animal.sprite
	if sprite.sprite_frames != null and sprite.animation != animation and sprite.sprite_frames.has_animation(animation):
		sprite.play(animation)


# Karakter boyası aynalanmış resmi yanlış okur; ölçek çevrilir.
func _face(animal: Dictionary, direction: int) -> void:
	animal.sprite.scale.x = -1.0 if direction < 0 else 1.0


func _player() -> Player:
	var players := get_tree().get_nodes_in_group(&"player")
	return players[0] as Player if not players.is_empty() else null
