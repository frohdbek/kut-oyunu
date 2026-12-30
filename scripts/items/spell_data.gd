class_name SpellData
extends ItemData
## Kam yeteneği: Tin harcar, üç yuvadan birine takılır (`GameManager.spell_slots`). C (RT) ile yapılır,
## V (sol ok) sıradakine geçer, basılı tutulunca büyü çemberi açılır. Büyü hasar değil açıklık yaratır.
## Yapılışı `Cast` durumudur: cast_moment anında etki çıkar; önce vurulursa boşa gider, Tin gitmez.
## Davul tuş basılı tutuldukça yeniden vurur (`beats`), Kut Çekme basılı tutuldukça sürer (`is_channeled`).
## Her büyünün dünyadaki etkisi `scenes/objects/spells/` içindeki bir SpellEffect'tir.

enum Effect { DRUM, FIRE, GUARD, KUT_DRAW, WIND, WOLF }

@export var effect := Effect.DRUM
@export var tin_cost := 12.0 ## Davulda her vuruşun bedeli
@export var radius := 96.0 ## Davulun dalgası, ateş çemberi, hortumun yolu, kurdun ve ipliğin erişimi, px
@export var attack: AttackData ## Büyünün asıl vuruşu
@export var follow_attacks: Array[AttackData] = [] ## Davulun sonraki vuruşları, çemberin koru, duvara çarpma, kurdun ilk ısırıkları
@export var beats := 1 ## Davulun en çok vuruşu, Aba Töz'ün taşıdığı darbe, kurdun atılışı
@export var beat_gap := 0.45 ## Davulun iki vuruşu arası, sn
@export var is_channeled := false ## Tuş basılı kaldıkça sürer
@export var duration := 0.0 ## Çember, koruma, kurt ya da ipliğin ömrü, sn
@export var tick_time := 0.6 ## Ateş çemberi aynı düşmanı bu aralıkla yakar, sn
@export var speed := 0.0 ## Hortumun hızı, px/sn
@export var cast_moment := 0.4 ## Etkinin çıktığı an, sn
@export var cooldown := 8.0 ## Yeniden yapılana kadar bekleme, sn
@export var cast_duration := 0.9 ## Bütün yapılış, sn
@export var sounds: Array[StringName] = [&"kam_davul"] ## Davulda her vuruşun kendi sesi
@export var ring_color := Color(0.95, 0.78, 0.45) ## Yuvanın ve çemberin rengi
@export var spirit_bonus := 1.0 ## Ruhani yaratıklara hasar çarpanı (Alazlama)
@export_range(0.0, 1.0) var guard_ratio := 0.0 ## Aba Töz: gelen hasardan düşülen oran; koruma sürerken sendelenmez
@export var heal_rate := 0.0 ## Kut Çekme: kutu kopmuş her düşmandan saniyede gelen can
@export_range(0.0, 1.0) var weak_ratio := 0.4 ## Kut Çekme: kutu kopmamış yorgun düşmandan gelen pay
@export_range(0.0, 1.0) var weak_health := 0.4 ## Canı bu oranın altındaki düşman yorgun sayılır


func save_flag() -> String:
	return GameManager.SPELL + id


## Öğrenilen büyü kendiliğinden yuvaya girmez.
func grant(player: Player) -> void:
	super(player)
	player.spells_changed.emit()


## Büyünün etkisi. Tin'i Cast durumu öder; etki bulamayan büyü (çekilecek kut yoksa) false döner, Tin gitmez.
func cast(player: Player, beat := 0) -> bool:
	if effect == Effect.KUT_DRAW and kut_sources(player).is_empty():
		return false
	AudioManager.play_at(sounds[mini(beat, sounds.size() - 1)], player.global_position)
	match effect:
		Effect.DRUM:
			var wave := DrumWave.new()
			wave.beat = beat
			_place(wave, player)
			_strike_around(player, follow_attacks[beat - 1] if beat > 0 else attack, beat)
			GameFeel.shake(2.0 + beat * 1.5)
			for thing: Node2D in player.get_tree().get_nodes_in_group(&"drum_things"):
				if thing.global_position.distance_to(player.global_position) < radius + thing.reach:
					thing.drum()
		Effect.FIRE:
			_place(FireRing.new(), player)
			_strike_around(player, attack)
			for hearth: ColdHearth in player.get_tree().get_nodes_in_group(&"cold_hearths"):
				if _reaches(player, hearth.global_position + Vector2(0, -12)):
					hearth.ignite()
		Effect.GUARD:
			var had_bear := player.boons.is_guarded()
			player.boons.guard(guard_ratio, duration, beats)
			if not had_bear:
				_place(BearGuard.new(), player)
		Effect.KUT_DRAW:
			_place(KutThreads.new(), player)
		Effect.WIND:
			_place(Whirlwind.new(), player, Vector2(player.facing * 14, 0))
		Effect.WOLF:
			_place(WolfShadow.new(), player, Vector2(-player.facing * 22, 0))
	return true


## Kut Çekme'nin kaynakları: kutu kopmuş düşmanlar, ayrıca yorgun düşmüş sıradan düşmanlar.
func kut_sources(player: Player) -> Array[Enemy]:
	return SpellEffect.foes_of(player.get_tree()).filter(func(enemy: Enemy) -> bool:
		if not _reaches(player, enemy.global_position + Vector2(0, -20)):
			return false
		var is_weak := enemy is not Boss and enemy.stats.can_be_ripped and enemy.health.current <= enemy.health.max_health * weak_health
		return enemy.is_ripped or is_weak)


func _place(made: SpellEffect, player: Player, offset := Vector2.ZERO) -> SpellEffect:
	made.setup(player, self)
	made.position = player.position + offset
	player.get_parent().add_child(made)
	return made


func _reaches(player: Player, at: Vector2) -> bool:
	return at.distance_to(player.global_position + Vector2(0, -20)) <= radius


func _strike_around(player: Player, blow: AttackData, beat := 0) -> void:
	for enemy in SpellEffect.foes_of(player.get_tree()):
		if not _reaches(player, enemy.hurtbox.global_position):
			continue
		var side := 1 if enemy.hurtbox.global_position.x >= player.global_position.x else -1
		SpellEffect.strike_with(player, enemy, blow, side, spirit_bonus if enemy.stats.is_spirit and enemy is not Boss else 1.0)
		if effect == Effect.DRUM and beat < 2:
			enemy.rattle(beat == 1)
