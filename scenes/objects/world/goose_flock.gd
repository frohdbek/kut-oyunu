class_name GooseFlock
extends Node2D
## Göç eden yaban kazları: birkaç katar, her biri kendi uzaklığında ve hızında uçar. Her kuş yerine yaylanarak oturur;
## katar arada bozulur, öncü yorulup geriye geçer, sıra yeniden toplanır. Yakındakinin kanadı görünür, uzaktaki bir çizgidir.
## Arka plan sahnesinde durur, kamerayı izler; geçişlerin arasında gök boş kalır.

@export var count := 11 ## En yakın katarın kuş sayısı; uzaktakiler daha azdır
@export var period := 46.0 ## Bir geçiş ve ardındaki sessizlik, sn
@export var crossing := 30.0 ## En yakın katarın gökten geçişi, sn
@export var height := 0.22 ## Ekran boyuna oranla
@export var spacing := Vector2(11, 5) ## Katarın kolları, en yakında, px
@export var color := Color(0.06, 0.07, 0.12, 0.9)
@export var offset := 0.0 ## Döngünün başlangıcı, sn
@export var flocks := 3
@export var drift := 0.12 ## Yürüyüşün kuşlara yansıyan payı: gök de derindir

## Katarlar: uzaklık (1 en yakın), gecikme (sn), yüksekliğe ek (px)
const DEPTHS: Array[Vector3] = [Vector3(1.0, 0.0, 0.0), Vector3(0.62, 7.0, -22.0), Vector3(0.4, 13.0, 14.0), Vector3(0.75, 3.0, 26.0)]
const BREAK_EVERY := 13.0 ## Sıra bu kadar saniyede bir bozulur
const GLIDE := 0.32 ## Kanat çırpmadan süzülmenin payı

var _time := 0.0
var _birds: Array[Dictionary] = [] ## Her kuş: katar, yer, konum, hız, kanat evresi
var _start_x := INF


func _ready() -> void:
	z_index = -20
	process_priority = 100 # Kameradan sonra
	_time = offset
	visible = LivingWorld.effects(self) > 0
	for flock in mini(flocks, DEPTHS.size()):
		var size := maxi(int(count * lerpf(0.55, 1.0, DEPTHS[flock].x)), 5)
		for i in size:
			_birds.append({size = size, flock = flock, slot = i, at = _slot(i, flock), speed = Vector2.ZERO, phase = fposmod(i * 0.618, 1.0), side = 1 if i % 2 else -1})


## Katardaki yer: öncünün ardında iki kol, biri öbüründen uzun; hiçbir aralık tam eşit değildir.
func _slot(i: int, flock: int) -> Vector2:
	if i == 0:
		return Vector2.ZERO
	var arm := (i + 1) / 2 if i < 8 else i - 3
	var side := (1 if i % 2 else -1) if i < 8 else 1
	return Vector2(-arm * spacing.x + sin(i * 4.1 + flock) * 2.0, arm * spacing.y * side + cos(i * 2.7 + flock) * 1.6)


func _process(delta: float) -> void:
	_time += delta
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var view := get_viewport_rect().size / camera.zoom
	var center := camera.get_screen_center_position()
	if _start_x == INF:
		_start_x = center.x
	global_position = center - view * 0.5
	for bird in _birds:
		_fly(bird, delta)
	queue_redraw()


func _fly(bird: Dictionary, delta: float) -> void:
	var turn: float = _time + bird.flock * 5.0
	var cycle := floori(turn / BREAK_EVERY)
	var loose := smoothstep(0.0, 1.5, fposmod(turn, BREAK_EVERY)) * (1.0 - smoothstep(2.6, 5.5, fposmod(turn, BREAK_EVERY))) # Bozulup toplanır
	var slot: int = posmod(bird.slot - cycle, bird.size) # Öncü geriye geçer, arkadaki öne
	var goal := _slot(slot, bird.flock)
	goal += Vector2(sin(turn * 0.9 + bird.phase * 30.0) * 9.0, sin(turn * 1.3 + bird.phase * 47.0) * 8.0) * loose
	goal.y += sin(turn * 0.8 - goal.x * 0.06) * 2.2 # Katarın içinden geçen dalga
	bird.speed += ((goal - bird.at) * 2.6 - bird.speed * 2.3) * delta
	bird.speed = bird.speed.limit_length(16.0)
	bird.at += bird.speed * delta


## En yakın katarın gökteki yeri; 1'den büyükse görünmez.
func progress() -> float:
	return fposmod(_time, period) / crossing


## Kanat: birkaç güçlü çırpış, sonra kısa süzülüş. -1 aşağıda, 1 yukarıda.
func _flap(bird: Dictionary, near: float) -> float:
	var beat: float = _time * lerpf(3.6, 3.0, near) + bird.phase * 5.0
	var rest := smoothstep(1.0 - GLIDE, 1.0 - GLIDE + 0.06, fposmod(beat / 7.0, 1.0)) * (1.0 - smoothstep(0.94, 1.0, fposmod(beat / 7.0, 1.0)))
	var swing := fposmod(beat, 1.0) # İniş hızlı, kalkış yavaş
	var stroke := cos(swing / 0.42 * PI) if swing < 0.42 else -cos((swing - 0.42) / 0.58 * PI)
	return lerpf(stroke, 0.25, rest)


func _draw() -> void:
	var view := get_viewport_rect().size
	for bird in _birds:
		var depth: Vector3 = DEPTHS[bird.flock]
		var near := depth.x
		var t := (fposmod(_time - depth.y, period)) / (crossing / lerpf(0.55, 1.0, near))
		if t > 1.0:
			continue
		var from := Vector2(lerpf(-70.0, view.x + 70.0, t), view.y * height + depth.z - t * 20.0 * near + sin(_time * 0.2 + bird.flock * 2.0) * 5.0)
		from.x -= clampf((global_position.x + view.x * 0.5 - _start_x) * drift * near * 0.02, -60.0, 60.0)
		_bird(from + bird.at * near, near, _flap(bird, near), Color(color, color.a * lerpf(0.42, 1.0, near)))


## Yandan görünen kaz: uzun boyun, dolgun gövde, omuzdan kırılan kanat.
func _bird(at: Vector2, near: float, flap: float, tint: Color) -> void:
	if near < 0.5: # Uzaktaki: yalnız kanat çizgisi
		draw_line(at + Vector2(-2, -1.6 * flap), at, tint, 1.0)
		draw_line(at, at + Vector2(1.6, -1.2 * flap), tint, 1.0)
		return
	var s := near * 1.25
	draw_line(at + Vector2(-3, 0.4) * s, at + Vector2(2.4, 0) * s, tint, 1.7 * s) # Gövde
	draw_line(at + Vector2(2.4, 0) * s, at + Vector2(6.2, -0.7) * s, tint, 0.9 * s) # Boyun
	draw_line(at + Vector2(6.0, -0.8) * s, at + Vector2(7.2, -0.6) * s, tint, 1.3 * s) # Baş
	var elbow := at + Vector2(-0.6, -2.6 * flap - 0.5) * s
	draw_line(at + Vector2(0.8, -0.3) * s, elbow, tint, 1.5 * s)
	draw_line(elbow, elbow + Vector2(-2.6, -2.7 * flap + absf(flap) * 0.5) * s, tint, 1.0 * s)
	draw_line(at + Vector2(0.6, -0.3) * s, at + Vector2(1.6, -2.4 * flap - 0.4) * s, Color(tint, tint.a * 0.55), 1.0 * s) # Öbür kanat
