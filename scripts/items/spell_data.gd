class_name SpellData
extends ItemData
## Kam yeteneği: Tin harcar, iki yuvadan birine takılır (`GameManager.spell_slots`). C (RT) ile yapılır,
## V (sol ok) yuvalar arasında geçer. Büyü hasar değil açıklık yaratır: sersemletir, iter, korur, kut çeker.
## Yapılışı `Cast` durumudur: alp davulu kaldırır, cast_moment anında etki çıkar; vurulursa büyü boşa gider, Tin gitmez.

enum Effect { DRUM }

@export var effect := Effect.DRUM
@export var tin_cost := 35.0
@export var radius := 96.0 ## Etkinin alp'in çevresindeki yarıçapı, px
@export var attack: AttackData ## Çevredeki düşmanlara giden vuruş (duruş kırma, itme)
@export var cast_moment := 0.4 ## Etkinin çıktığı an, sn
@export var cast_duration := 0.9 ## Bütün yapılış, sn
@export var sound := &"kam_davul"
@export var ring_color := Color(0.95, 0.78, 0.45)


func save_flag() -> String:
	return GameManager.SPELL + id


## Öğrenilen büyü boş yuva varsa oraya takılır.
func grant(player: Player) -> void:
	super(player)
	player.put_spell(self)


## Büyünün etkisi. Tin'i Cast durumu öder.
func cast(player: Player) -> void:
	AudioManager.play_at(sound, player.global_position)
	var ring := SpellRing.new()
	ring.radius = radius
	ring.color = ring_color
	player.get_parent().add_child(ring)
	ring.global_position = player.global_position + Vector2(0, -20)
	match effect:
		Effect.DRUM:
			_strike_around(player)


func _strike_around(player: Player) -> void:
	if attack == null:
		return
	for node in player.get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Enemy
		if enemy == null or enemy.is_dead() or enemy.hurtbox == null:
			continue
		var away := enemy.hurtbox.global_position - (player.global_position + Vector2(0, -20))
		if away.length() > radius:
			continue
		var hit := HitInfo.new()
		hit.attack = attack
		hit.damage = attack.damage * player.hitbox.power
		hit.direction = 1 if away.x >= 0.0 else -1
		var result := enemy.hurtbox.receive(hit)
		if result != Hurtbox.Result.IGNORED:
			GameFeel.spawn_dust(enemy.get_parent(), enemy.global_position, 0.6)
