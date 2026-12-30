class_name AlbastiNoktalari
extends Resource
## Bir formun çiziminde can ışıklarının ve uyarı parıltısının her karedeki yeri; ayak noktasına göre, sağa bakarken.
## tools/sprites/albasti_isik.gd üretir.

@export var count := 0 ## Karedeki can ışığı sayısı; ilk sönen sondadır
@export var lights: Dictionary[StringName, PackedVector2Array] = {} ## Animasyon → kare kare art arda
@export var glints: Dictionary[StringName, PackedVector2Array] = {}
@export var faces: Dictionary[StringName, PackedVector2Array] = {}


func light(animation: StringName, frame: int, index: int) -> Vector2:
	var all: PackedVector2Array = lights.get(animation, PackedVector2Array())
	return all[clampi(frame * count + index, 0, all.size() - 1)] if not all.is_empty() else Vector2(0, -50)


func glint(animation: StringName, frame: int) -> Vector2:
	return _of(glints, animation, frame)


func face(animation: StringName, frame: int) -> Vector2:
	return _of(faces, animation, frame)


func _of(table: Dictionary[StringName, PackedVector2Array], animation: StringName, frame: int) -> Vector2:
	var all: PackedVector2Array = table.get(animation, PackedVector2Array())
	return all[clampi(frame, 0, all.size() - 1)] if not all.is_empty() else Vector2(0, -90)
