class_name SpellEffect
extends Node2D
## Kam yeteneklerinin dünyadaki etkisinin tabanı: düşman arar, vurur, kendi ışığını yakar, sönerek gider.
## Donmada ve ağır çekimde durur (`tick`). Karanlık bölümde de görünsün diye ortam renginin tersiyle parlar (`shine`).

const BOSS_SHARE := 0.7 ## Boss'a büyünün bu kadarı işler: savaş yalnız büyüyle bitmesin
const LIGHT := preload("res://assets/sprites/light.png")

var player: Player
var spell: SpellData
var age := 0.0
var is_fading := false


func setup(new_player: Player, new_spell: SpellData) -> void:
	player = new_player
	spell = new_spell


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen() or is_fading:
		return
	if not is_instance_valid(player):
		queue_free()
		return
	age += delta
	tick(delta)


func tick(_delta: float) -> void:
	pass


## Düşmanlar ve bossun çağırdıkları (gölge klonları); ölüler ve görünmeyenler dışarıda.
func foes() -> Array[Enemy]:
	return foes_of(get_tree())


static func foes_of(tree: SceneTree) -> Array[Enemy]:
	var found: Array[Enemy] = []
	for node in tree.get_nodes_in_group(&"enemies") + tree.get_nodes_in_group(&"boss_minions"):
		var enemy := node as Enemy
		if enemy != null and enemy not in found and not enemy.is_dead() and enemy.visible and enemy.hurtbox != null:
			found.append(enemy)
	return found


func strike(enemy: Enemy, attack: AttackData, direction: int, bonus := 1.0) -> Hurtbox.Result:
	return strike_with(player, enemy, attack, direction, bonus)


## Büyünün vuruşu; hasar alp'in Güç'üyle büyür.
static func strike_with(by: Player, enemy: Enemy, attack: AttackData, direction: int, bonus := 1.0) -> Hurtbox.Result:
	var hit := HitInfo.new()
	hit.attack = attack
	hit.damage = attack.damage * by.hitbox.power * bonus * (BOSS_SHARE if enemy is Boss or not enemy.once_id.is_empty() else 1.0)
	hit.direction = direction
	var result := enemy.hurtbox.receive(hit)
	if result != Hurtbox.Result.IGNORED:
		GameFeel.play_hit(enemy.get_parent(), enemy.hurtbox.global_position, hit, result)
	return result


## Zeminin yüksekliği; `reach` px içinde yer yoksa NAN.
func ground_below(at: Vector2, reach := 60.0) -> float:
	var query := PhysicsRayQueryParameters2D.create(at, at + Vector2(0, reach), 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return NAN if hit.is_empty() else hit.position.y


func add_glow(color: Color, size: float, at := Vector2.ZERO, energy := 1.0) -> FlickerLight:
	var light := FlickerLight.new()
	light.texture = LIGHT
	light.modulate = color
	light.scale = Vector2(size, size)
	light.position = at
	light.energy = energy
	var paint := CanvasItemMaterial.new()
	paint.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	light.material = paint
	add_child(light)
	return light


func shine(color: Color, strength := 0.3) -> Color:
	var gain := Vector3.ONE.lerp(GameFeel.ambient_gain(), strength)
	return Color(color.r * gain.x, color.g * gain.y, color.b * gain.z, color.a)


func is_calm() -> bool:
	return GameFeel.effects_level() == 0


func fade(duration := 0.35) -> void:
	if is_fading:
		return
	is_fading = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, duration)
	tween.tween_callback(queue_free)
