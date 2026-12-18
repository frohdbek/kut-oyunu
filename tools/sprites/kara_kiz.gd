extends "res://tools/sprites/ocak_iyesi.gd"
## Kara Kız: Erlik'in utanmaz kızlarından. Hep süzülür; zift gibi saçı iki yana açılır, kaftanı kara yılan derisi,
## göğsünde ve kuşağında yılan kıvrımları, alnında eğri boynuzlar. Ocak İyesi'nin kare düzenini kullanır.

const PITCH: Array[Color] = [Color("050308"), Color("110a16"), Color("231529"), Color("49304f")]
const SCALE: Array[Color] = [Color("0b0510"), Color("260d20"), Color("4a1731"), Color("84304a")]
const SNAKE: Array[Color] = [Color("10180f"), Color("2c4420"), Color("5d7a2c"), Color("b5c94e")]


func _init() -> void:
	super()
	hair = PITCH
	gown = SCALE
	skin = Palette.PALE
	sash = SNAKE
	claw = PITCH


func draw(canvas: Canvas, p: Dictionary) -> void:
	super(canvas, p)
	var brow := _head_place(p) + Vector2(1, -15)
	for side: float in [-1.0, 1.0]:
		canvas.merged([[brow + Vector2(side * 4, 1), brow + Vector2(side * 8, -5), 1.7, 1.3], [brow + Vector2(side * 8, -5), brow + Vector2(side * 6, -11), 1.3, 0.6]], Palette.BONE, Palette.BONE[0])
	var chest := top_of(p) + Vector2(1, 5) # Boynuna dolanan yılan
	for i in 15:
		var t := i / 14.0
		canvas.ellipse(chest + Vector2(-8 + t * 17, sin(t * TAU + p.wave * TAU) * 3.0 + t * 4.0), Vector2(1.6, 1.4), SNAKE)
	canvas.dot(chest + Vector2(10, 4), Palette.EYE[0])


func animations() -> Dictionary:
	var result := super()
	result.Idle = result.Chase
	return result
