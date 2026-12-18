class_name SpellData
extends ItemData
## Kam yeteneği: Tin harcar, iki yuvadan birine takılır (`GameManager.spell_slots`). C (RT) ile yapılır,
## V (sol ok) yuvalar arasında geçer. Büyü hasar değil açıklık yaratır: sersemletir, iter, korur, kut çeker.
## Yapılışı `Cast` durumudur: alp davulu kaldırır, cast_moment anında etki çıkar; vurulursa büyü boşa gider, Tin gitmez.

const WOLF_SCENE := "res://scenes/objects/bayterek/wolf_shadow.tscn"

enum Effect { DRUM, FIRE, GUARD, KUT_DRAW, WIND, WOLF }

@export var effect := Effect.DRUM
@export var tin_cost := 35.0
@export var radius := 96.0 ## Etkinin alp'in çevresindeki yarıçapı, px
@export var attack: AttackData ## Çevredeki düşmanlara giden vuruş (duruş kırma, itme)
@export var cast_moment := 0.4 ## Etkinin çıktığı an, sn
@export var cast_duration := 0.9 ## Bütün yapılış, sn
@export var sound := &"kam_davul"
@export var ring_color := Color(0.95, 0.78, 0.45)
@export var front_only := false ## Yalnızca alp'in baktığı yöndekiler (Yel Soluğu); fırlatılanları da savurur
@export var spirit_bonus := 1.0 ## Ruhani yaratıklara hasar çarpanı (Alazlama)
@export var guard_time := 0.0 ## Aba Töz: koruma süresi, sn
@export_range(0.0, 1.0) var guard_ratio := 0.0 ## Aba Töz: gelen hasardan düşülen oran; koruma sürerken sendelenmez
@export var heal_per_kut := 0.0 ## Kut Çekme: kutu koparılmış her düşmandan gelen can


func save_flag() -> String:
	return GameManager.SPELL + id


## Öğrenilen büyü boş yuva varsa oraya takılır.
func grant(player: Player) -> void:
	super(player)
	player.put_spell(self)


## Büyünün etkisi. Tin'i Cast durumu öder; etki bulamayan büyü (çekilecek kut yoksa) false döner, Tin gitmez.
func cast(player: Player) -> bool:
	if effect == Effect.KUT_DRAW and _ripped_near(player).is_empty():
		return false
	AudioManager.play_at(sound, player.global_position)
	var ring := SpellRing.new()
	ring.radius = radius
	ring.color = ring_color
	player.get_parent().add_child(ring)
	ring.global_position = player.global_position + Vector2(0, -20)
	match effect:
		Effect.DRUM, Effect.FIRE, Effect.WIND:
			_strike_around(player)
			if effect == Effect.FIRE:
				for hearth: ColdHearth in player.get_tree().get_nodes_in_group(&"cold_hearths"):
					if _reaches(player, hearth.global_position + Vector2(0, -12)):
						hearth.ignite()
			if effect == Effect.WIND: # Yelin düğümleri ve Hollotuk
				for thing: Node2D in player.get_tree().get_nodes_in_group(&"wind_things"):
					if _reaches(player, thing.blow_point()):
						thing.be_blown()
		Effect.WOLF:
			var wolf: Node2D = (load(WOLF_SCENE) as PackedScene).instantiate()
			wolf.setup(player, attack, radius)
			wolf.position = player.position
			player.get_parent().add_child(wolf)
		Effect.GUARD:
			player.boons.guard(guard_ratio, guard_time)
		Effect.KUT_DRAW:
			for enemy in _ripped_near(player):
				enemy.is_ripped = false
				enemy.visual.tint = Color.WHITE
				player.health.heal(heal_per_kut)
				GameFeel.spawn_particles(enemy.get_parent(), enemy.hurtbox.global_position, -enemy.facing, Color(0.75, 0.9, 1.0), 8)
	return true


## Çevredeki, kutu koparılmış düşmanlar.
func _ripped_near(player: Player) -> Array[Enemy]:
	var found: Array[Enemy] = []
	for node in _foes(player):
		var enemy := node as Enemy
		if enemy != null and not enemy.is_dead() and enemy.is_ripped and _reaches(player, enemy.global_position + Vector2(0, -20)):
			found.append(enemy)
	return found


## Düşmanlar ve bossun çağırdıkları (gölge klonları).
func _foes(player: Player) -> Array[Node]:
	return player.get_tree().get_nodes_in_group(&"enemies") + player.get_tree().get_nodes_in_group(&"boss_minions")


func _reaches(player: Player, at: Vector2) -> bool:
	var away := at - (player.global_position + Vector2(0, -20))
	if away.length() > radius:
		return false
	return not front_only or away.x * player.facing > 0.0


func _strike_around(player: Player) -> void:
	if attack == null:
		return
	for node in _foes(player):
		var enemy := node as Enemy
		if enemy == null or enemy.is_dead() or enemy.hurtbox == null:
			continue
		if not _reaches(player, enemy.hurtbox.global_position):
			continue
		var away := enemy.hurtbox.global_position - player.global_position
		var hit := HitInfo.new()
		hit.attack = attack
		hit.damage = attack.damage * player.hitbox.power * (spirit_bonus if enemy.stats.is_spirit else 1.0)
		hit.direction = 1 if away.x >= 0.0 else -1
		var result := enemy.hurtbox.receive(hit)
		if result != Hurtbox.Result.IGNORED:
			GameFeel.spawn_dust(enemy.get_parent(), enemy.global_position, 0.6)
	if front_only:
		for projectile in player.get_tree().get_nodes_in_group(&"projectiles"):
			if projectile is Node2D and _reaches(player, projectile.global_position):
				projectile.queue_free()
