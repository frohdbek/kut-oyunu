extends SceneTree
## Bezirgan testi: Kurgan Yazısı'nda ve Ak Yazı'da durur; E ile menü açılır, oyun durur; Kut yetince satın alınır,
## Kut düşer, heybedeki sayı artar ve kayda geçer; Kut yetmezse ya da heybe doluysa alınmaz.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_bezirgan.gd

const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"

var _failures := 0
var _save: Node
var _game: Node
var _level: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	_level = load(KURGAN).instantiate()
	root.add_child(_level)
	await _frames(10)
	var merchant: Node = _level.get_node("Bezirgan")
	_check("Ak Yazı'nın kervan konağında da bezirgan var", load("res://scenes/levels/yazi/ak_yazi.tscn").instantiate().has_node("Bezirgan"))
	merchant.look.interacted.emit()
	await _frames(2)
	_check("menü açılıyor, oyun duruyor", merchant.menu.visible and paused)
	_check("her mal bir satır", merchant.menu.buttons().size() == merchant.stock.size())
	var kurut: Resource = load("res://data/items/kurut.tres")
	var price: int = merchant.price_of(kurut)
	var row: Button = merchant.menu.buttons()[merchant.stock.find(kurut)]
	_game.goods["yarmak"] = price - 1
	row.pressed.emit()
	_check("Yarmak yetmezse alınmıyor, menü söylüyor", kurut.count() == 0 and _game.goods_count("yarmak") == price - 1 and merchant.menu.info_label.text.contains("yetmiyor"))
	_check("her malın bedeli var", merchant.stock.all(func(item: Resource) -> bool: return merchant.price_of(item) > 0))
	_check("paket sahneleri ikiliye çevirmiyor (fiyatlar siliniyordu)", not ProjectSettings.get_setting("editor/export/convert_text_resources_to_binary", true))
	_game.goods["yarmak"] = 99999
	_check("fiyatı olmayan mal satılmıyor", not merchant.buy(load("res://data/items/kara_polad.tres")) and _game.goods_count("yarmak") == 99999)
	_game.goods["yarmak"] = price - 1
	merchant.menu._refresh()
	_check("yetmeyen satır soluk", row.self_modulate.a < 1.0)
	_game.goods["yarmak"] = price * 10
	row.pressed.emit()
	_check("yarmak yetince alınıyor, yarmak düşüyor", kurut.count() == 1 and _game.goods_count("yarmak") == price * 9)
	_check("satır sayıyı gösteriyor", row.text.contains("(1/"))
	for i in kurut.max_carry + 2:
		_game.goods["yarmak"] = 99999
		row.pressed.emit()
	_check("heybe dolunca alınmıyor", kurut.count() == kurut.max_carry)
	merchant.menu.close()
	_check("menü kapanınca oyun sürüyor", not paused and not merchant.menu.visible)
	_save.save_game()
	_game.from_dict({})
	_save.load_game()
	_check("alınan mal kayıtta", kurut.count() == kurut.max_carry)
	_check("bezirgan sırrı baştan söylemiyor (MD-37)", not range(merchant.lines.size()).any(func(i: int) -> bool: return "sattı" in merchant.line_at(i)))
	_game.set_flag(merchant.late_flag)
	_check("Kara Kuş'tan sonra söylüyor", "Hanın sattı" in merchant.line_at(0))
	_level.queue_free()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
