class_name Tugrul
extends Kuzgun
## Tuğrul: Kara Kuş'un kanat bekçisi, anka gibi korkunç kuş. Kuzgun gibi süzülüp dalar ama başa konmaz;
## dalışların arasında kanat çırpıp yelpaze gibi tüy atar (parry edilmez, kalkan tutar). Bir kez yenilir.

@export var feather_attack: AttackData
@export var feather_count := 3
@export var feather_spread := 14.0 ## Tüylerin arasındaki açı, derece
@export var volley_every := 2 ## Kaç dalışta bir tüy atar

var _dives := 0


## Başa konmaz: dalış değince yalnızca yaralar.
func _on_dive_hit(_result: Hurtbox.Result) -> void:
	pass


func _hover(delta: float) -> void:
	if hitbox.phase != Hitbox.Phase.IDLE and hitbox.attack == feather_attack:
		velocity = velocity.move_toward(Vector2.ZERO, 400.0 * delta)
		global_position += velocity * delta
		var was_windup := hitbox.phase == Hitbox.Phase.WINDUP
		hitbox.advance(delta)
		if was_windup and hitbox.phase == Hitbox.Phase.ACTIVE:
			_volley()
		if hitbox.phase == Hitbox.Phase.IDLE:
			start_attack_cooldown()
		return
	var was_idle := hitbox.phase == Hitbox.Phase.IDLE
	super(delta)
	# Süzülürken sırası gelen saldırı tüy atışıysa dalış yerine onu başlatır
	if was_idle and hitbox.phase == Hitbox.Phase.WINDUP and hitbox.attack == dive_attack:
		_dives += 1
		if feather_attack != null and _dives % (volley_every + 1) == 0:
			hitbox.start(feather_attack, facing)
			AudioManager.play_at(feather_attack.windup_sound, global_position)


func _volley() -> void:
	if target == null:
		return
	var aim := (target.hurtbox.global_position - global_position).normalized()
	for i in feather_count:
		var feather: Projectile = feather_attack.projectile.instantiate()
		feather.position = position + Vector2(0, -20)
		get_parent().add_child(feather)
		var offset := (i - (feather_count - 1) * 0.5) * feather_spread
		feather.launch(feather_attack, aim.rotated(deg_to_rad(offset)))
