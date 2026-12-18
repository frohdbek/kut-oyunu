extends SceneTree
## Pilot yürüyüşü: alp her bölümde tuşlarla bir uçtan öbürüne yürür (tests/pilot.gd). Takıldığı ya da öldüğü yer yazılır,
## sonra engelin ötesine konup sürdürülür. Düşmanlar kaldırılır, kapılar ve düğümler olduğu gibi kalır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tools/qa/yuruyus.gd → qa/yuruyus.txt

const Pilot := preload("res://tests/pilot.gd")
const Tour := preload("res://tools/qa/screenshot_tour.gd")
const STUCK := 420 ## Bu kadar kare ilerlemeyen takılmıştır

var _out := PackedStringArray()


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var game := root.get_node("GameManager")
	root.get_node("SaveManager").save_path = "user://qa_walk.json"
	game.skip_boss_intros = true
	for id: String in Tour.LEVELS:
		for dir: int in [1, -1]:
			game.from_dict({})
			change_scene_to_file(Tour.LEVELS[id])
			for i in 30:
				await physics_frame
			await _cross(id, dir)
	FileAccess.open("res://qa/yuruyus.txt", FileAccess.WRITE).store_string("\n".join(_out))
	quit()


func _log(text: String) -> void:
	_out.append(text)
	print(text)


func _floor_at(tiles: TileMapLayer, x: int, near_y: int) -> int:
	var best := -999
	var rect := tiles.get_used_rect()
	for y in range(rect.position.y + 3, rect.end.y):
		var data := tiles.get_cell_tile_data(Vector2i(x, y))
		if data == null or data.get_collision_polygons_count(0) == 0:
			continue
		var is_open := true
		for up in range(1, 4):
			var above := tiles.get_cell_tile_data(Vector2i(x, y - up))
			if above != null and above.get_collision_polygons_count(0) > 0:
				is_open = false
		if is_open and absi(y - near_y) < absi(best - near_y):
			best = y
	return best


func _cross(id: String, dir: int) -> void:
	var level: Node2D = current_scene
	var player: CharacterBody2D = level.player
	for enemy in get_nodes_in_group(&"enemies"):
		enemy.queue_free()
	for exit in get_nodes_in_group(&"level_exits"):
		exit.set_deferred(&"monitoring", false)
	var tiles: TileMapLayer = level.get_node("Tiles")
	var rect := tiles.get_used_rect()
	var start := (rect.position.x + 4) if dir > 0 else (rect.end.x - 5)
	var y := _floor_at(tiles, start, int(player.global_position.y / 16.0))
	player.respawn(Vector2(start * 16 + 8, y * 16))
	var pilot := Pilot.new(self, player)
	var goal := (rect.end.x - 5) * 16.0 if dir > 0 else (rect.position.x + 5) * 16.0
	_log("== %s %s (%d → %d)" % [id, "doğuya" if dir > 0 else "batıya", start, int(goal / 16.0)])
	for hop in 40:
		var best := [player.global_position.x, 0]
		var done := func() -> bool:
			if player.is_dead() or (player.global_position.x - goal) * dir >= 0.0:
				return true
			if (player.global_position.x - best[0]) * dir > 4.0:
				best[0] = player.global_position.x
				best[1] = 0
			best[1] += 1
			return best[1] > STUCK
		await pilot.walk(dir, done, 20000)
		if (player.global_position.x - goal) * dir >= 0.0:
			_log("  vardı")
			return
		var at := player.global_position / 16.0
		_log("  %s: karo (%.1f, %.1f)%s" % ["ÖLDÜ" if player.is_dead() else "takıldı", at.x, at.y, _near(level, player.global_position)])
		if player.is_dead():
			await create_timer(6.0).timeout
		for ahead in range(4, 30):
			var x := int(at.x) + dir * ahead
			var floor_y := _floor_at(tiles, x, int(at.y))
			if floor_y > -900:
				player.respawn(Vector2(x * 16 + 8, floor_y * 16))
				break
		await physics_frame
		if (player.global_position.x - goal) * dir >= 0.0:
			_log("  vardı (ışınlanarak)")
			return


func _near(level: Node, at: Vector2) -> String:
	var found := ""
	for child in level.get_children():
		if child is Node2D and not child is TileMapLayer and child.global_position.distance_to(at) < 56.0 and child.name != &"Player" and child.global_position != Vector2.ZERO:
			found += " " + child.name
	return found
