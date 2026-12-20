class_name KutThreads
extends SpellEffect
## Kut Çekme: kutu kopmuş düşmanlardan alp'in eline akan gök iplikler. Tuş basılı kaldıkça can taşır;
## alp kıpırdayınca, vurulunca, tuş bırakılınca ya da kaynak kalmayınca kopar. Yorgun düşmandan da az akar.

const SKY := Color(0.35, 0.74, 1.0)
const PALE := Color(0.88, 0.97, 1.0)

var drawn := 0.0 ## Bu çekişte gelen can

var _sources: Array[Enemy] = []
var _heart := 0.0


func _ready() -> void:
	z_index = 3
	global_position = player.global_position
	_sources = spell.kut_sources(player)
	add_glow(Color(0.4, 0.75, 1.0, 0.18), 0.9, _hand(), 0.35)


func tick(delta: float) -> void:
	_sources = spell.kut_sources(player)
	if age >= spell.duration or player.state_machine.current.name != &"Cast" or _sources.is_empty():
		cut()
		return
	_heart -= delta
	if _heart <= 0.0:
		_heart = 0.62
		AudioManager.play_at(&"heartbeat", global_position)
	for enemy in _sources:
		var amount := spell.heal_rate * (1.0 if enemy.is_ripped else spell.weak_ratio) * delta
		player.health.heal(amount)
		drawn += amount
		enemy.health.take_damage(amount * 0.5)
		if enemy.health.is_empty():
			enemy.die()
	queue_redraw()


## İplikler kopar: kutu emilen düşman bitirici açıklığını yitirir.
func cut() -> void:
	if is_fading:
		return
	for enemy in _living():
		if enemy.is_ripped:
			enemy.is_ripped = false
			enemy.visual.tint = Color.WHITE
	player.visual.pulse(SKY, 0.4)
	fade(0.2)


func _living() -> Array[Enemy]:
	return _sources.filter(func(enemy: Variant) -> bool: return is_instance_valid(enemy))


func _hand() -> Vector2:
	return Vector2(player.facing * 13, -27)


func _draw() -> void:
	var to := _hand()
	for enemy in _living():
		var from := enemy.hurtbox.global_position - global_position
		var strands := 1 if is_calm() or not enemy.is_ripped else 3
		for strand in strands:
			var bend := Vector2(0, -22.0 + strand * 17.0 + sin(age * 5.0 + strand * 2.0) * 7.0)
			var middle := (from + to) * 0.5 + bend
			var points := PackedVector2Array()
			for i in 17:
				var t := i / 16.0
				points.append(from.lerp(middle, t).lerp(middle.lerp(to, t), t))
			draw_polyline(points, shine(Color(SKY, 0.8 - strand * 0.18), 0.08), 1.5 if strand == 0 else 1.0)
			for k in 3: # İplikte alp'e akan taneler
				var t := fposmod(age * 1.5 + k / 3.0 + strand * 0.21, 1.0)
				var at := from.lerp(middle, t).lerp(middle.lerp(to, t), t)
				draw_rect(Rect2(at.round() - Vector2.ONE, Vector2(2, 2) if strand else Vector2(3, 3)), shine(PALE))
