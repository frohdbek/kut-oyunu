extends SceneTree
## OD-27: düşme hasarı. Zıplama ve alçak iniş yaralamaz, yüksek iniş yaralar, çok yükseği öldürür; haritalarda yol üstünde tuzak iniş yok.

const Audit := preload("res://tools/environment/fall_audit.gd")
const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"
## Bilinen yüksek kenarlar: çıkılamayan kaya sırtı ve tahta basamaklı kuyuların basamak atlanan yanı (bölüm → sütunlar)
const KNOWN := {
	"res://scenes/levels/giris/gozcu_sirti.tscn": [3, 176, 259, 265, 318, 336, 358, 365, 380], # Çıkılamayan kaya sırtları; çöken yolun dibi 11 karo
	"res://scenes/levels/oba/mezar_yolu.tscn": [95, 96, 97, 50, 53, 78, 87, 61, 85, 10, 39, 108, 110, 113], # Kök yarığı, çöken taban, kök köprünün boşluğu, beşiklerin altı, bacanın dibi: en çok 14 karo; 108-113 canların kuyusu: düşeni canlar tutar (test_mezar_dibi)
	"res://scenes/levels/magara/tepegoz_magarasi.tscn": [98, 101, 158, 166, 86, 89, 11, 45, 22, 35, 39], # 158-166 dipsiz yarık (Ucurum); 86-89 devin sepetinin kuyusu (sepet alp'in katında bekler); 22-45 peri pınarı, su tutar; 11 tam 14 karo
	"res://scenes/levels/tamu/tamu.tscn": [53, 57, 64, 65, 66, 100, 117, 130, 147, 190], ## Kuyular, terazinin kuyusu ve kopan köprülerin altı: 12-13 karo, yaralamaz
	"res://scenes/levels/yazi/kurgan_yazisi.tscn": [187, 188, 189], # Kapak taşının kuyusu: 13 karo, yaralamaz
}

var _failures := 0
var _level: Node
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	_level = load(KURGAN).instantiate()
	root.add_child(_level)
	await _frames(20)
	_player = _level.player
	for enemy in get_nodes_in_group(&"enemies"):
		enemy.queue_free()
	var stats: Resource = _player.stats
	_check("zıplama yaralamaz, sınırda az, dipte ölümcül", stats.fall_damage(stats.jump_height) == 0.0
			and stats.fall_damage(stats.fall_safe_height + 1.0) < 0.2 and stats.fall_damage(stats.fall_deadly_height) >= 1.0)
	_check("güvenli iniş yaralamıyor", await _drop(stats.fall_safe_height - 20.0) == 0.0)
	var lost: float = await _drop((stats.fall_safe_height + stats.fall_deadly_height) * 0.5)
	_check("yüksekten iniş yaralıyor (%.0f)" % lost, lost > 30.0 and lost < 90.0 and not _player.is_dead())
	_player.fall_scale = 0.5
	_check("havası düşeni tutan bölümde aynı düşüş yaralamıyor", await _drop(stats.fall_safe_height + 100.0) == 0.0)
	_player.fall_scale = 1.0
	# At: aynı yükseklik atta yaralamaz, daha yükseği attan da düşürür
	game.set_flag("at:boz_at")
	var horse: Node2D = _level.get_node("BozAt")
	horse.reset()
	horse.zone.size.y = 3000.0 # Havadayken bölgeden çıkıp inmesin
	_check("at inişi yumuşatıyor", await _drop(stats.fall_safe_height + 60.0, horse) == 0.0 and _player.horse == horse)
	lost = await _drop(stats.fall_deadly_height, horse)
	_check("atla çok yüksekten düşen yaralanıp attan düşüyor (%.0f)" % lost, lost > 10.0 and not _player.is_dead() and _player.horse == null)
	await _drop(stats.fall_deadly_height + 40.0)
	_check("çok yüksekten düşen ölüyor", _player.is_dead())
	_level.queue_free()
	await _frames(3)
	for path: String in Audit.LEVELS:
		var level: Node = load(path).instantiate()
		if level.fall_scale < 1.0: # Bayterek: düşmek tırmanışın bedeli, uzun kuyu yaralar
			_check("Bayterek'te düşüş hafif", path.contains("bayterek"))
			level.free()
			continue
		var surprises: Array = Audit.drops(level.get_node("Tiles"), stats.fall_safe_height - stats.jump_height).filter(
				func(drop: Dictionary) -> bool: return int(drop.x) not in KNOWN.get(path, []))
		_check("%s: beklenmedik yüksek iniş yok %s" % [path.get_file(), surprises], surprises.is_empty())
		level.free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Alp'i düz yerin üstünde verilen yükseklikten bırakır, inişte giden canı verir.
func _drop(height: float, horse: Node2D = null) -> float:
	_player.respawn(Vector2(500, 318))
	await _frames(20)
	if horse != null:
		_player.mount_horse(horse, true)
		await _frames(3)
	var before: float = _player.health.current
	var from: Vector2 = _player.global_position
	_player.global_position = from + Vector2(0, -height)
	await _frames(4)
	for i in 240:
		await physics_frame
		if _player.is_on_floor() or _player.is_dead():
			break
	await _frames(3)
	return before - _player.health.current


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, ok: bool) -> void:
	print("%s  %s" % ["OK  " if ok else "HATA", label])
	if not ok:
		_failures += 1
