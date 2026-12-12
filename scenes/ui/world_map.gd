class_name WorldMap
extends Resource
## Harita ekranının verisi. `tools/ui/build_map.gd` bölümlerden üretir; elle düzenlenmez.
## Gidilen yerler CHUNK karoluk parçalarla açılır ve kayda geçer (`GameManager.seen`).

const PATH := "res://data/world_map.tres"
const CHUNK := 8 ## karo
const ROW := 1000 ## Parça numarası: satır × ROW + sütun
const SCALE := 0.5 ## Karo başına harita pikseli

@export var regions: Array[Dictionary] = []


## Karo yerinin haritadaki yeri, px.
static func to_map(region: Dictionary, tile: Vector2) -> Vector2:
	return region.offset + tile * SCALE


static func chunk_of(tile: Vector2) -> int:
	return maxi(floori(tile.y / CHUNK), 0) * ROW + maxi(floori(tile.x / CHUNK), 0)


## Alp bu karodayken gördüğü parçalar: birer parça sağı ve solu, başının üstünden ayağının altına.
static func chunks_around(tile: Vector2) -> Array[int]:
	var found: Array[int] = []
	for y: float in [tile.y - 6.0, tile.y - 1.0, tile.y + 3.0]:
		for x: float in [tile.x - CHUNK, tile.x, tile.x + CHUNK]:
			var chunk := chunk_of(Vector2(x, y))
			if x >= 0.0 and chunk not in found:
				found.append(chunk)
	return found


func region_of(level_path: String) -> Dictionary:
	for region in regions:
		if region.level == level_path:
			return region
	return {}


## Bölgenin açık parçaları: gezilenler, bağlı kazıkların ve son ağacın çevresi (eski kayıtlarda iz yoktur).
static func seen_chunks(region: Dictionary) -> Array[int]:
	var found: Array[int] = []
	found.assign(GameManager.seen.get(region.id, {}).keys())
	var known: Array[Vector2] = []
	for id: String in region.posts:
		if GameManager.has_flag(GameManager.POST + id):
			known.append(region.posts[id])
	if GameManager.checkpoint_level == region.level and region.trees.has(GameManager.checkpoint_tree):
		known.append(region.trees[GameManager.checkpoint_tree])
	for at in known:
		for chunk in chunks_around(at):
			if chunk not in found:
				found.append(chunk)
	return found
