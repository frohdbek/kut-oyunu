class_name UzakAtes
extends Node2D
## Alp'in yanan çadırı. Uzaktan ufukta kızıl bir ışıktır; yaklaştıkça büyür, dumanı seçilir, yolun kıyısına iner ve
## varınca kendi yerine oturur (NobetYeri'nin doğudaki eşi). Düğümün yeri çadırın yeridir.

@export var near := 140.0 ## Kamera bu kadar yakınken her şey kendi yerindedir, px
@export var span := 34.0 ## Uzaklaştıkça ekranda daha ne kadar kayar, px
@export var depth := 900.0 ## Küçülmenin hızı: bu kadar ötede yarı boyda, px
@export var horizon := 41.0
@export var crest := 47.0
@export var seen_from := 2050.0 ## Işığın ilk seçildiği yer: ölü domuzun ardı, px
@export var seen_full := 3000.0
@export var far_tint := Color(0.42, 0.3, 0.4)
@export var smoke := Color(0.3, 0.2, 0.24, 0.42)

var _time := 0.0

@onready var body: Node2D = $Govde
@onready var spark: Sprite2D = $Uzak
@onready var _lights: Array[Node] = find_children("*", "YerAlevi")


func _ready() -> void:
	process_priority = 201 # Kameradan sonra


func _process(delta: float) -> void:
	_time += delta
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var center := camera.get_screen_center_position()
	var gap := global_position.x - center.x
	var size := 1.0
	var at := global_position
	if gap > near:
		size = 1.0 / (1.0 + (gap - near) / depth)
		at.x = center.x + near + span * (1.0 - exp(-(gap - near) / span))
		at.y = center.y + lerpf(horizon, crest, minf(size / 0.6, 1.0))
		at.y = lerpf(at.y, global_position.y, smoothstep(0.6, 1.0, size))
	var share := smoothstep(0.62, 1.0, size)
	var seen := smoothstep(seen_from, seen_full, center.x)
	body.global_transform = Transform2D(0.0, Vector2.ONE * size, 0.0, at)
	body.z_index = -15 if size < 0.6 else 0
	body.modulate = Color(far_tint.lerp(Color.WHITE, smoothstep(0.2, 0.95, size)), smoothstep(0.1, 0.24, size) * seen)
	for fire: YerAlevi in _lights:
		for light in fire.find_children("*", "PointLight2D", true, false):
			light.visible = share > 0.0
			(light as PointLight2D).energy *= share
		(fire.get_node(^"Crackle") as AudioStreamPlayer2D).volume_db = linear_to_db(maxf(share, 0.001))
	var beat := 1.0 if UI.is_calm() else 0.84 + 0.11 * sin(_time * 7.0) + 0.05 * sin(_time * 19.0)
	spark.global_position = at + Vector2(0, -16.0 * size)
	spark.modulate.a = lerpf(1.0, 0.62, share) * beat * seen # Yanında da gökyüzüne vuran kızıllık kalır
	spark.scale = Vector2.ONE * lerpf(0.34, 1.9, pow(size, 1.2))
	queue_redraw()


## Uzaktan görünen duman sütunu: dibi kızıl, üstü is.
func _draw() -> void:
	var size := body.scale.x
	var seen := body.modulate.a
	if size > 0.98 or seen < 0.02:
		return
	var base := to_local(body.global_position) + Vector2(0, -34.0 * size)
	for i in 46:
		var rise := fposmod(i / 46.0 + _time * 0.035, 1.0)
		var spot := base + Vector2(sin(rise * 6.0 + _time * 0.3 + i) * 5.0 * size + rise * rise * 38.0, -rise * (60.0 + 130.0 * size))
		var puff := (1.5 + rise * 11.0) * maxf(size, 0.3)
		draw_rect(Rect2((spot - Vector2.ONE * puff * 0.5).round(), Vector2(puff, puff).round()),
				Color(Color(0.75, 0.25, 0.12).lerp(smoke, smoothstep(0.0, 0.3, rise)), smoke.a * (1.0 - rise) * seen))
