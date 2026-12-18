class_name MoltenLead
extends Hazard
## Kaynar kurşun gölcüğü: yalan and içenin ağzına dökülen. Basanı durmadan yakar, Tamu'nun kendi soyuna dokunmaz.
## Bir karo derin çukura konur; düğümün yeri çukurun ortası, zemin hizasıdır.

@export var width := 48.0
@export var depth := 16.0
@export var skin := Color(0.36, 0.3, 0.33) ## Soğuyan yüz
@export var glow := Color(1.0, 0.45, 0.14)

const SURFACE := 5.0 ## Kurşunun yüzü zeminden bu kadar aşağıda, px

var _age := 0.0


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width - 6.0, depth - SURFACE)
	$CollisionShape2D.shape = rect
	$CollisionShape2D.position = Vector2(0, SURFACE + rect.size.y * 0.5)
	$Glow.scale = Vector2(width / 52.0, 0.55)


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()


func _draw() -> void:
	var left := -width * 0.5
	for x in int(width):
		var wave := sin(x * 0.33 + _age * 1.4) * 0.8 + sin(x * 0.11 - _age * 0.9)
		var top := SURFACE + roundf(wave * 0.6)
		draw_rect(Rect2(left + x, top, 1, depth - top), glow.darkened(0.25 + 0.2 * sin(x * 0.21 + _age)))
		# Kabuk: yer yer soğuyup yırtılır
		if sin(x * 0.5 + _age * 0.5) + sin(x * 0.19 - _age * 0.35) > -0.35:
			draw_rect(Rect2(left + x, top, 1, 2), skin)
		else:
			draw_rect(Rect2(left + x, top, 1, 1), Color(1.0, 0.86, 0.5))
	for i in maxi(int(width / 18.0), 2):
		var t := fposmod(_age * 0.7 + i * 0.37, 1.0)
		draw_circle(Vector2(left + fposmod(i * 23.0 + floorf(_age * 0.7 + i * 0.37) * 11.0, width), SURFACE - t * 3.0), 1.0 + t * 1.5, Color(glow, 1.0 - t))
