class_name Swarm
extends MeshInstance2D
## Havada uçuşan küçük şeyler: count kadar kare. Yerlerini gölgelendirici zamandan hesaplar, işlemciye yük olmaz.
## Karenin köşesi VERTEX içinde (-1..1), sıra numarası UV.x içindedir.

@export var count := 16
@export var bounds := Rect2(-60, -100, 140, 110) ## Çizimin çıkmadığı alan; ekran dışındaysa hiç çizilmez

static var _meshes: Dictionary[int, ArrayMesh] = {}


func _ready() -> void:
	mesh = _quads(count)
	RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), true, bounds)


static func _quads(amount: int) -> ArrayMesh:
	if _meshes.has(amount):
		return _meshes[amount]
	var corners := PackedVector2Array()
	var ids := PackedVector2Array()
	var order := PackedInt32Array()
	for i in amount:
		corners.append_array([Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)])
		for corner in 4:
			ids.append(Vector2(i, 0))
		for index: int in [0, 1, 2, 0, 2, 3]:
			order.append(i * 4 + index)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_TEX_UV] = ids
	arrays[Mesh.ARRAY_INDEX] = order
	var quads := ArrayMesh.new()
	quads.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_meshes[amount] = quads
	return quads
