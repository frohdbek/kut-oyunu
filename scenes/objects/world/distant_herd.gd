class_name DistantHerd
extends Node2D
## Uzakta, ufuktaki sırtın üstünden dörtnala geçen yılkı sürüsü. Yalnızca görüntü: oynanışa dokunmaz.
## Arka plan sahnesinde bir paralaks katmanının (Parallax2D) çocuğudur; sırtın çizgisini katmanın resminden okur.
## Arada geçer, sonra bir süre görünmez. Düşük efektte çizilmez.

@export var sheets: Array[SpriteFrames] = []
@export var count := 9
@export var hills: Texture2D ## Sırtın resmi; atlar ilk dolu satırın üstünde koşar
@export var scale_factor := 0.27
@export var speed := 34.0 ## Katman içinde, px/sn
@export var period := 55.0 ## Bir geçiş ve ardındaki sessizlik, sn
@export var crossing := 22.0 ## Sürünün görünür kaldığı süre, sn
@export var start_x := 40.0
@export var tint := Color(0.08, 0.09, 0.15) ## Uzaklığın pusu: sırttan biraz açık
@export var offset := 6.0 ## Döngünün başlangıcı, sn

var _time := 0.0
var _ridge := PackedInt32Array()
var _runners: Array[AnimatedSprite2D] = []
var _gaps: Array[Vector2] = []


func _ready() -> void:
	_time = offset
	visible = LivingWorld.effects(self) > 0 and not sheets.is_empty()
	if not visible:
		return
	_read_ridge()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in count:
		var runner := AnimatedSprite2D.new()
		runner.sprite_frames = sheets[i % sheets.size()]
		runner.centered = false
		runner.offset = -Vector2(48, 76)
		runner.scale = Vector2.ONE * scale_factor * rng.randf_range(0.9, 1.05)
		runner.modulate = tint
		runner.play(&"Gallop")
		runner.frame = rng.randi() % runner.sprite_frames.get_frame_count(&"Gallop")
		runner.speed_scale = rng.randf_range(0.9, 1.1)
		add_child(runner)
		_runners.append(runner)
		# Sürü dağınık koşar: öndekiler sıkı, gerideki taylar arada
		_gaps.append(Vector2(-i * 9.0 - rng.randf_range(0.0, 6.0), rng.randf_range(0.0, 2.0)))


func _read_ridge() -> void:
	if hills == null:
		return
	var image := hills.get_image()
	if image.is_compressed():
		image.decompress()
	_ridge.resize(image.get_width())
	for x in image.get_width():
		var top := image.get_height() - 1
		for y in image.get_height():
			if image.get_pixel(x, y).a > 0.5:
				top = y
				break
		_ridge[x] = top


func _process(delta: float) -> void:
	if _runners.is_empty():
		return
	_time += delta
	var phase := fposmod(_time, period)
	var shown := phase < crossing
	var fade := clampf(minf(phase, crossing - phase) / 2.0, 0.0, 1.0) if shown else 0.0
	for i in _runners.size():
		var runner := _runners[i]
		runner.visible = shown
		if not shown:
			continue
		var x := start_x + phase * speed + _gaps[i].x
		runner.position = Vector2(x, ridge_at(x) + _gaps[i].y + 1.0)
		runner.modulate.a = fade


## Sırtın katman içindeki yüksekliği, px.
func ridge_at(x: float) -> float:
	if _ridge.is_empty():
		return 0.0
	return float(_ridge[posmod(int(x), _ridge.size())])
