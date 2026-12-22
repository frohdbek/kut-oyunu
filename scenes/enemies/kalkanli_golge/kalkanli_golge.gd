class_name KalkanliGolge
extends Enemy
## Kalkanlı Gölge: önden gelen vuruşu kalkanla karşılar. Takla atıp arkasına geçmeye çalışanı kalkanıyla
## geri savurur; üstünden zıplayarak geçilir.

@export_group("Savurma")
@export var shove_reach := 26.0 ## Takla bu kadar yaklaşınca kalkan iner, px
@export var shove_height := 20.0 ## Ayakları bundan yüksekteki (zıplayan) savrulmaz, px
@export var shove_speed := 260.0
@export var shove_stagger := 0.45 ## Savrulan alp bu kadar sendeler, sn
@export var shove_shake := 5.0


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen() and _is_rolled_at():
		_shove()
	super(delta)


func _is_rolled_at() -> bool:
	if target == null or target.state_machine.current.name != &"Roll":
		return false
	if state_machine.current.name in [&"Shove", &"Hurt", &"Stunned", &"Fallen", &"Dead"]:
		return false
	var away := target.global_position - global_position
	# Önünde olacak ve ona doğru yuvarlanacak.
	return away.x * facing >= 0.0 and absf(away.x) <= shove_reach and absf(away.y) < shove_height \
			and signf(target.velocity.x) == -facing


func _shove() -> void:
	state_machine.transition_to(&"Shove")
	target.shove(facing, shove_speed, shove_stagger)
	GameFeel.shake(shove_shake)
	GameFeel.hit_stop(5)
	GameFeel.spawn_particles(get_parent(), global_position + Vector2(facing * 16.0, -20.0), facing, GameFeel.spark_color, 12)
	AudioManager.play_at(&"block", global_position)
	AudioManager.play_at(&"hit_heavy", global_position)
