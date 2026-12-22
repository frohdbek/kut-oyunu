extends PlayerState
## Kam yeteneği: alp durur, her büyünün kendi hareketini yapar (`Cast_<id>`). Etki cast_moment anında çıkar ve
## Tin o an ödenir; önce vurulursa büyü boşa gider. Saldırılar gibi kesilemez. Tuş basılı tutulursa davul yeniden
## vurur, Kut Çekme sürer; Kut Çekme'de yürümek iplikleri koparır.

const REPLAY_FROM := 1 ## Davulun sonraki vuruşları bu kareden başlar
const REPLAY_LEAD := 0.2 ## O kareden tokmağın deriye değdiği ana kadar, sn

var _elapsed := 0.0
var _next := 0.0 ## Sıradaki vuruşun anı
var _ends := 0.0
var _beat := 0
var _is_replayed := false
var _is_channeling := false
var _is_paid := false
var _spell: SpellData


func enter() -> void:
	_elapsed = 0.0
	_beat = 0
	_is_paid = false
	_is_replayed = true
	_is_channeling = false
	_spell = player.spell
	_next = _spell.cast_moment
	_ends = _spell.cast_duration
	player.visual.cast_pose = StringName("Cast_" + _spell.id)


## Bekleme büyü bitince başlar; Tin'i ödenmeden kesilen büyü bekletmez.
func exit() -> void:
	if _is_paid:
		player.spell_waits[_spell.id] = _spell.cooldown
		player.spells_changed.emit()


func physics_update(delta: float) -> void:
	_elapsed += delta
	player.apply_gravity(delta)
	player.apply_friction(delta)
	if _is_channeling:
		_channel()
		return
	if _beat < _max_beats():
		if not _is_replayed and _elapsed >= _next - REPLAY_LEAD:
			if player.is_held(&"spell") and _can_pay():
				_is_replayed = true
				player.visual.replay_cast(REPLAY_FROM)
			else:
				_beat = _max_beats()
		if _is_replayed and _elapsed >= _next:
			_strike()
	if _elapsed >= _ends and (_beat >= _max_beats() or not _is_replayed and not player.is_held(&"spell")):
		transition_to_neutral()


func _strike() -> void:
	if not _can_pay() or not _spell.cast(player, _beat):
		_beat = _max_beats()
		return
	player.tin.drain(player.spell_cost(_spell))
	_is_paid = true
	_beat += 1
	_is_replayed = false
	_next = _elapsed + _spell.beat_gap
	_ends = _elapsed + _spell.cast_duration - _spell.cast_moment
	_is_channeling = _spell.is_channeled


## İplikler (KutThreads) durum bitince kendiliğinden kopar.
func _channel() -> void:
	var since := _elapsed - _spell.cast_moment
	var lets_go := not player.is_held(&"spell") and since >= _spell.cast_duration - _spell.cast_moment
	if lets_go or since >= _spell.duration or absf(player.move_input()) > 0.3 or _spell.kut_sources(player).is_empty():
		transition_to_neutral()


func _max_beats() -> int:
	return _spell.beats if _spell.effect == SpellData.Effect.DRUM else 1


func _can_pay() -> bool:
	return player.tin.current >= player.spell_cost(_spell)
