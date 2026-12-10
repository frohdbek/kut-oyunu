extends "res://tools/environment/prop.gd"
## Göçmüş obadan kalan çadır iskeleti: çaprazlama keregü duvarı, birkaç uk sırığı, yırtık keçe parçası.
## Yanmamış; yalnızca terk edilmiş.


func _init() -> void:
	super()
	frame_size = Vector2i(96, 56)
	foot = Vector2(48, 53)


func animations() -> Dictionary:
	return waves(6, 4.0)


func draw(canvas: Canvas, p: Dictionary) -> void:
	# Keregü: çapraz kafes
	for i in 12:
		var x := -26.0 + i * 4.6
		canvas.line(Vector2(x, 0), Vector2(x + 7, -14), TIMBER[2])
		canvas.line(Vector2(x + 7, 0), Vector2(x, -14), TIMBER[1])
	# Kapı çerçevesi
	canvas.capsule(Vector2(-4, 0), Vector2(-4, -16), 0.9, 0.9, TIMBER)
	canvas.capsule(Vector2(5, 0), Vector2(5, -16), 0.9, 0.9, TIMBER)
	canvas.capsule(Vector2(-4, -16), Vector2(5, -16), 0.8, 0.8, TIMBER)
	# Kalan uk sırıkları ve yerde yatan tünlük çemberi
	for uk: Array in [[-22, -14, -6, -30], [-12, -14, 0, -32], [18, -14, 6, -29]]:
		canvas.capsule(Vector2(uk[0], uk[1]), Vector2(uk[2], uk[3]), 0.8, 0.6, TIMBER)
	canvas.ellipse(Vector2(30, -2), Vector2(6, 2), TIMBER)
	# Rüzgârda sarkan yırtık keçe
	var flap := sin(p.wave * TAU) * 2.0
	canvas.cloth(PackedVector2Array([Vector2(-26, -14), Vector2(-14, -14), Vector2(-15 + flap, -4), Vector2(-21 + flap * 0.6, -6), Vector2(-26, -2)]), FELT, 2)
	# Soğuk ocak taşları
	for i in 5:
		canvas.ellipse(Vector2(-36 + i * 3.0, -1), Vector2(1.6, 1.2), STONE)
