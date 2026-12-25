extends SceneTree
## Haritalardaki yüksek inişleri listeler: hasar veren (PlayerStats "Düşme") her kenar ve altındaki yer; zıplayarak atlama payı düşülmüştür.
## Kullanım: godot --headless --path . -s res://tools/environment/fall_audit.gd -- [bölüm.tscn ...]
## Dibi haritanın altına açılan ölümcül çukurlar sayılmaz.

const LEVELS := [
	"res://scenes/levels/giris/gun_batimi.tscn",
	"res://scenes/levels/giris/gozcu_sirti.tscn",
	"res://scenes/levels/oba/mezar_yolu.tscn",
	"res://scenes/levels/oba/yagmalanmis_oba.tscn", "res://scenes/levels/orman/kara_orman.tscn",
	"res://scenes/levels/magara/tepegoz_magarasi.tscn", "res://scenes/levels/bayterek/bayterek_dallari.tscn",
	"res://scenes/levels/tamu/tamu.tscn", "res://scenes/levels/yazi/kurgan_yazisi.tscn",
	"res://scenes/levels/yazi/ak_yazi.tscn", "res://scenes/levels/yer_ucu/yer_ucu.tscn",
]


func _initialize() -> void:
	quit.call_deferred()
	var stats: Resource = load("res://scenes/player/player_stats.gd").new()
	var levels := OS.get_cmdline_user_args() if not OS.get_cmdline_user_args().is_empty() else PackedStringArray(LEVELS)
	for path in levels:
		var level: Node = load(path).instantiate()
		print("== ", path.get_file())
		for drop: Dictionary in drops(level.get_node("Tiles"), (stats.fall_safe_height - stats.jump_height) / level.fall_scale):
			print("  kenar (%d, %d) → satır %d: %d karo" % [drop.x, drop.from, drop.to, drop.to - drop.from])
		level.free()


## Her kenardan yana atılan adımın düşüşü: [{x, from, to}] karo. Yalnızca `safe` pikselden yüksekler.
static func drops(tiles: TileMapLayer, safe: float) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var rect := tiles.get_used_rect()
	for y in range(rect.position.y + 2, rect.end.y):
		for x in range(rect.position.x + 1, rect.end.x - 1):
			if not _solid(tiles, x, y) or _solid(tiles, x, y - 1) or _solid(tiles, x, y - 2):
				continue
			for side: int in [-1, 1]:
				var to := y
				if _solid(tiles, x + side, y - 1) or _solid(tiles, x + side, y):
					continue
				while to < rect.end.y and not _solid(tiles, x + side, to):
					to += 1
				if to < rect.end.y and (to - y) * 16 > safe:
					found.append({x = x + side, from = y, to = to})
	return found


static func _solid(tiles: TileMapLayer, x: int, y: int) -> bool:
	return tiles.get_cell_source_id(Vector2i(x, y)) != -1
