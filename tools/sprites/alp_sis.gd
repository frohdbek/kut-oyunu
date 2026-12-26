extends "res://tools/sprites/alp_govde.gd"
## Tepegöz'ün ocağından kapılan şişi taşıyan alp. Dürtmez, savurur (OT-143): saldırılar kılıcınkilerdir, akkor uç çaprazlama çizer.
## Demir çubuk, halka kabza. Boyu elde, ocakta ve yerde aynıdır: LENGTH.

const LENGTH := 50.0 ## `tools/environment/kizgin_sis.gd` ile aynı
const BUTT := 12.0 ## Elin gerisinde kalan
const HEAT := 13.0 ## Ucun kızgın kalan boyu


func _blade(canvas: Canvas, hand: Vector2, angle: float) -> void:
	_skewer(canvas, hand, blade_direction(angle))


func finish(canvas: Canvas, p: Dictionary) -> void:
	if p.has("dropped"):
		_skewer(canvas, p.dropped, blade_direction(88.0))


func _skewer(canvas: Canvas, hand: Vector2, direction: Vector2) -> void:
	var side := direction.rotated(PI * 0.5)
	var tip := LENGTH - BUTT
	canvas.line(hand - direction * (BUTT - 2.0), hand + direction * (tip - 1.0), Palette.IRON[1])
	canvas.line(hand - direction * (BUTT - 2.0) + side * 0.8, hand + direction * (tip - 2.0) + side * 0.8, Palette.IRON[2])
	canvas.capsule(hand - direction * BUTT, hand - direction * (BUTT - 0.5), 1.8, 1.8, Palette.IRON)
	canvas.line(hand - direction * 4.0, hand + direction * 3.0, Palette.LEATHER[3])
	for i in int(HEAT * 2.0) + 1:
		var t := i / (HEAT * 2.0)
		var at := hand + direction * (tip - 1.0 - HEAT + t * HEAT)
		var tone := Palette.EMBER[1] if t < 0.35 else Palette.EMBER[2] if t < 0.7 else Palette.EMBER[3]
		canvas.line(at, at + side * 0.8 * (1.0 - t * 0.6), tone)
	canvas.dot(hand + direction * tip, Color("ffe9b8"))
