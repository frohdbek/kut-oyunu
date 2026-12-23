extends "res://tools/environment/prop.gd"
## Balbal: öldürülen düşman için dikilen kaba, yontulmamış taş (İnan, s. 178, 230). `kind` biçimini seçer:
## "0", "1", "2" sıradan taşlar; "damgali" yüzünde boyun koçboynuzu damgası (kırık tamganın ucu); "bos" yüzü yeni düzlenmiş,
## dibi yeni kazılmış, adı yazılmamış taş.
## Görünüşü değiştirmek için aşağıdaki sayılar yeter; sonra: build_sprites.gd -- balbal balbal_2 balbal_3 balbal_damgali balbal_bos
## ve --import. Kare 28×44: yükseklik 40'ı, yarım genişlik 12'yi geçmemeli.

## Yükseklik, yarım genişlik, tepenin eğimi, yana yatma, gürültü tohumu
const SHAPES := {
	"0": [35, 8.0, 0.55, 0.05, 1.0],
	"1": [30, 9.0, -0.7, -0.07, 5.0],
	"2": [37, 6.6, 0.9, 0.09, 9.0],
	"damgali": [36, 8.4, 0.35, 0.02, 14.0],
	"bos": [36, 8.4, -0.3, 0.0, 21.0],
}

## Boş taş: yeni düzlenmiş yüzün açık renkli payı (0 eski taş, 1 bütünü yeni) ve dibindeki toprak öbeği
const BLANK_FRESH := 0.75
const BLANK_SOIL := 9
const SOIL: Array[Color] = [Color("1a1417"), Color("33272a"), Color("4c3a38"), Color("695147")]

var kind := "0"


func _init() -> void:
	super()
	frame_size = Vector2i(28, 44)
	foot = Vector2(14, 41)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	var shape: Array = SHAPES[kind]
	var height: int = shape[0]
	var half: float = shape[1]
	var salt: float = shape[4]
	var is_marked := kind in ["damgali", "bos"]
	for y in height:
		var t := y / float(height)
		# Kenarlar birkaç satırda bir kırılır: taş yontulmamış, koparılmıştır
		var step := floorf(y / 4.0)
		var left := -half * (1.0 - t * t * 0.28) + noise(step, salt) * 2.4
		var right := half * (1.0 - t * t * 0.28) - noise(step, salt + 2.0) * 2.4
		var lean: float = shape[3] * y
		for x in range(floori(left), ceili(right) + 1):
			# Tepe eğri kırıktır
			if y > height - 3 - absf(x - signf(shape[2]) * half) * absf(shape[2]):
				continue
			var across := (x - left) / maxf(right - left, 1.0)
			var crest := 0.62 + (noise(floorf(y / 7.0), salt + 4.0) - 0.5) * 0.3 # Işıklı yüzle gölgeli yüzün ayrıldığı sırt
			var tone := 3 if across > crest + 0.16 else 2 if across > 0.24 else 1
			if noise(x * 3.0 + y, salt + 6.0) > 0.86:
				tone = maxi(tone - 1, 1)
			if is_marked and across > 0.16 and across < 0.86 and y > 11 and y < height - 7:
				tone = 3 if kind == "bos" and noise(x + y * 7.0, salt) > 1.0 - BLANK_FRESH else 2 # Düzlenmiş yüz
			canvas.dot(Vector2(x + lean, -y - 1), STONE[tone])
	match kind:
		"damgali":
			_tamga(canvas, Vector2(0.5, -20))
		"bos":
			for i in BLANK_SOIL: # Yeni kazılmış çukurun toprağı
				var x := (i - (BLANK_SOIL - 1) * 0.5) * 2.6 - 0.6
				canvas.ellipse(Vector2(x, -1.0 - noise(i, 3.0) * 1.6), Vector2(2.6, 1.8), SOIL)
		_:
			# Çatlak ve liken
			var at := Vector2(half * 0.2, -height * 0.78)
			for i in 5:
				var next := at + Vector2((noise(i, salt + 8.0) - 0.6) * 4.0, 4.0)
				canvas.line(at, next, STONE[0], true)
				at = next
	if kind != "bos":
		for i in 16:
			canvas.dot(Vector2((noise(i, salt + 1.0) - 0.5) * half * 2.0, -noise(i, salt + 7.0) * 9.0 - 1.0), LICHEN[1 + i % 3], true)
		for i in 5:
			canvas.dot(Vector2((noise(i, salt + 3.0) - 0.8) * half, -height * 0.55 - noise(i, salt + 5.0) * 7.0), LICHEN[1 + i % 2], true)


## Boyun damgası: sapın iki yanına kıvrılan koçboynuzu. Yazıttaki iz de bunu kullanır (stele.gd).
static func tamga_lines() -> Array:
	return [[Vector2(0, 5), Vector2(0, -2)],
			[Vector2(0, -2), Vector2(-2, -5)], [Vector2(-2, -5), Vector2(-5, -4)], [Vector2(-5, -4), Vector2(-5, -1)], [Vector2(-5, -1), Vector2(-3, 0)],
			[Vector2(0, -2), Vector2(2, -5)], [Vector2(2, -5), Vector2(5, -4)], [Vector2(5, -4), Vector2(5, -1)], [Vector2(5, -1), Vector2(3, 0)]]


func _tamga(canvas: Canvas, at: Vector2) -> void:
	for stroke: Array in tamga_lines():
		canvas.line(at + stroke[0] + Vector2(1, 1), at + stroke[1] + Vector2(1, 1), STONE[3], true)
	for stroke: Array in tamga_lines():
		canvas.line(at + stroke[0], at + stroke[1], Palette.OUTLINE, true)
