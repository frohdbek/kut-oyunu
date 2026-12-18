extends "res://tools/qa/screenshot_tour.gd"
## Heybe'yi dolu envanterle, oyuncunun yapacağı gibi bir kez açıp sekmeleri gezer; panelin ekrana sığıp sığmadığını yazar.


func _run() -> void:
	await process_frame
	_game = root.get_node("GameManager")
	root.get_node("SaveManager").save_path = "user://qa_heybe.json"
	_game.skip_boss_intros = true
	await _open("kurgan")
	_give_all()
	await _wait(200)
	var heybe: CanvasLayer = _level.heybe
	heybe.open()
	for tab in [0, 1, 2, 3, 4, 0]:
		heybe.show_tab(tab)
		await _wait(40)
		var panel: Control = heybe.get_node("Center/Panel")
		print("sekme %d: panel y %.0f .. %.0f (ekran 0..270)" % [tab, panel.global_position.y, panel.global_position.y + panel.size.y])
		await _shot("arayuz/05b_heybe_dolu_%d" % tab)
		heybe.select(99)
		await _wait(10)
		await _shot("arayuz/05b_heybe_dolu_%d_son" % tab)
	var merchant: Node = _level.get_node("Bezirgan")
	heybe.close()
	merchant.get_node("ShopMenu").open(merchant)
	await _wait(30)
	var shop: Control = merchant.get_node("ShopMenu/Center/Panel")
	print("bezirgan: panel y %.0f .. %.0f" % [shop.global_position.y, shop.global_position.y + shop.size.y])
	quit()
