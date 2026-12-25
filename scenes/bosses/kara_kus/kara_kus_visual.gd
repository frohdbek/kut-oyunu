class_name KaraKusVisual
extends SpriteVisual
## Kara Kuş'un çizimi hareketten harekete sıçramadan geçer:
## - Kanat çırpan animasyonlar (`BEATS`) aynı vuruşun içindedir; biri ötekine kanadın o anki yerinden bağlanır.
## - Saldırı uçuşun ortasında başlarsa hazırlığın ilk `LEAD_TIME` saniyesinde kanadın o yerinden hazırlığa giden
##   kısa giriş oynar ("dive_lead2"); saldırının süresi değişmez.
## - Dalıştan çıkarken frenler (`Brake`), yavrusuna inerken kanat açıp konar (`Settle`), kalkarken sıçrar (`TakeOff`).

const BEATS: Array[StringName] = [&"Chase", &"gust", &"Blaze", &"Soar"]
const LEADS := 4 ## Çizimdeki uçuş anlarının sayısı (kara_kus.gd)
const LEAD_TIME := 0.14

var _bridge := &"" ## Oynayan ara hareket; bitince durumun kendi animasyonu sürer
var _lead := ""


func _process(delta: float) -> void:
	super(delta)
	if _bridge != &"" and (sprite.animation != _bridge or not sprite.is_playing()):
		_bridge = &""
		if not _is_attacking:
			_play_state()


func play(animation: StringName) -> void:
	var from := sprite.animation
	_bridge = &""
	super(animation)
	if animation == &"Stunned":
		_cross(&"Settle_dive" if from.begins_with("dive_a") else &"" if from == &"Hurt" else &"Settle")
	elif animation == &"Chase" and from in [&"Stunned", &"Hurt"]:
		_cross(&"TakeOff_ground")


## Durumdan bağımsız bir animasyonu sürdürür (yuvada oturmak, tutulan poz).
func hold(animation: StringName) -> void:
	if sprite.animation == animation and sprite.is_playing():
		return
	_bridge = &""
	_play_beat(animation)


func show_attack(hitbox: Hitbox) -> void:
	var was_attacking := _is_attacking
	var from := sprite.animation
	var frame := sprite.frame
	if hitbox.phase == Hitbox.Phase.IDLE:
		super(hitbox)
		if was_attacking and from == &"dive_active" and held_pose == &"":
			_cross(&"Brake")
		return
	if held_pose != &"":
		super(hitbox)
		_match_beat(from, frame)
		return
	if hitbox.phase == Hitbox.Phase.RECOVERY and from in BEATS:
		_play_beat(&"Chase") # Kasırgadan çıkan kanat vuruşunu yarıda kesmez
		return
	if hitbox.phase == Hitbox.Phase.WINDUP and not from.begins_with(attack_animation(hitbox.attack) + "_"):
		_bridge = &""
		_lead = _lead_from(from, frame)
	super(hitbox)
	if hitbox.phase != Hitbox.Phase.WINDUP or _lead == "":
		return
	var lead := StringName(attack_animation(hitbox.attack) + "_lead" + _lead)
	var share := hitbox.progress() * hitbox.attack.windup / hitbox.tempo / LEAD_TIME
	if share < 1.0 and sprite.sprite_frames.has_animation(lead):
		sprite.animation = lead
		sprite.frame = mini(int(share * sprite.sprite_frames.get_frame_count(lead)), sprite.sprite_frames.get_frame_count(lead) - 1)


func _play_state(restart := false) -> void:
	if _bridge != &"":
		return
	var from := sprite.animation
	var frame := sprite.frame
	if from == &"Landed" and _state == &"Chase":
		_cross(&"TakeOff")
		return
	super(restart)
	_match_beat(from, frame)


func _cross(animation: StringName) -> void:
	if animation == &"" or not sprite.sprite_frames.has_animation(animation):
		return
	_bridge = animation
	sprite.play(animation)


func _play_beat(animation: StringName) -> void:
	var from := sprite.animation
	var frame := sprite.frame
	sprite.play(animation)
	_match_beat(from, frame)


func _match_beat(from: StringName, frame: int) -> void:
	if from in BEATS and sprite.animation in BEATS and from != sprite.animation:
		var share := frame / float(sprite.sprite_frames.get_frame_count(from))
		sprite.set_frame_and_progress(int(share * sprite.sprite_frames.get_frame_count(sprite.animation)), 0.0)


## Kanadın o anki yerine en yakın giriş; kanat tepedeyse giriş gerekmez.
func _lead_from(from: StringName, frame: int) -> String:
	if from.begins_with("dive_a"):
		return "_dive"
	if from == &"Stunned":
		return "_ground"
	if from not in BEATS:
		return ""
	var moment := roundi(frame / float(sprite.sprite_frames.get_frame_count(from)) * LEADS) % LEADS
	return "" if moment == 0 else str(moment)
