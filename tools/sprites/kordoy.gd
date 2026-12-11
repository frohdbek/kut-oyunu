extends "res://tools/sprites/kuzgun.gd"
## Kordoy: Tanrı Erlik'in körüğünü ateşe atınca körükten çıkan, bataklığı kokutan dişi kuş (Ögel M1 s. 462).
## Gövdesi körük gibi şişkin ve kırışık deri, kanatları zar; uzun boynunun ucunda çengel gaga, gözü bataklık yeşili.
## Kuzgun'un pozlarını kullanır, yalnızca çizimi kendinedir.

const HIDE: Array[Color] = [Color("0f0d0a"), Color("2a2418"), Color("4a3f28"), Color("6f6038")]
const HIDE_FAR: Array[Color] = [Color("0b0907"), Color("0f0d0a"), Color("2a2418"), Color("3c3322")]
const BOG: Array[Color] = [Color("1a2410"), Color("3b5420"), Color("6f8f2a"), Color("b8d04a")]


func _init() -> void:
	super()
	frame_size = Vector2i(72, 56)
	foot = Vector2(36, 52)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var center: Vector2 = Vector2(0, -p.lift)
	var tilt: float = deg_to_rad(p.tilt)
	var forward := Vector2.RIGHT.rotated(tilt)
	var up := forward.rotated(-PI * 0.5)
	_wing(canvas, center + up * 1.0 - forward * 1.0, p, -1.0, HIDE_FAR)
	# Kuyruk: yırtık deri püskülleri
	for i in 3:
		var root := center - forward * 7.0 + up * (1.0 - i * 1.5)
		canvas.line(root, root - forward * (7.0 + i * 2.0) + up * (2.0 - i * 2.0), HIDE[1])
	# Körük gövde: şişkin, kırışık
	canvas.ellipse(center, Vector2(9.0, 5.5), HIDE)
	for i in 3:
		var fold := center + forward * (-4.0 + i * 4.0)
		canvas.line(fold + up * 4.5, fold - up * 4.0, HIDE[0])
	# Uzun boyun ve çengel gaga
	var neck_end: Vector2 = center + forward * 13.0 + up * (5.0 - p.peck * 6.0)
	canvas.capsule(center + forward * 6.0 + up * 2.0, neck_end, 2.2, 1.6, HIDE)
	canvas.ellipse(neck_end, Vector2(3.0, 2.6), HIDE)
	var beak_dir: Vector2 = forward.rotated(deg_to_rad(20.0 + p.peck * 40.0))
	canvas.capsule(neck_end + beak_dir * 2.0, neck_end + beak_dir * 8.0, 1.3, 0.5, HIDE)
	canvas.dot(neck_end + beak_dir * 8.5 + Vector2(0, 1), HIDE[3])
	canvas.dot(neck_end + forward * 0.5 + up * 1.0, BOG[3] if p.dead < 0.5 else HIDE[1])
	# Karnından sızan bataklık damlaları
	if p.dead < 0.5:
		canvas.dot(center - up * 5.5 + forward * 2.0, BOG[2])
		canvas.dot(center - up * 6.5 - forward * 2.0, BOG[1])
	if p.fold < 0.5:
		canvas.line(center + Vector2(-1, 4), center + Vector2(-2, 8), HIDE[2])
		canvas.line(center + Vector2(2, 4), center + Vector2(2, 8), HIDE[2])
	_wing(canvas, center + up * 1.5, p, 1.0, HIDE)
	canvas.outline()
