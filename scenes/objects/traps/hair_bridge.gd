class_name HairBridge
extends StaticBody2D
## Kıl köprü: Tamu'nun uçurumlarında gerili saç örgüsü. Yükü `holds` sınırını aşan alp'in altında (zırhının ağırlığı;
## koşan, takla atan ya da üstüne atlayan bir kat ağır basar)
## önce gerilip sızlar, sonra kopar; bir süre sonra kendiliğinden yeniden gerilir.
## Düğümü (SpiritSeal) ruhla çözülürse örgü kalınlaşır, bir daha kopmaz (`open`).
## Düğüm köprünün ortasına, iki yakanın zemin hizasına konur.

const ASK_REACH := Vector2(70, 40) ## Köprünün uçlarından bu kadar ötede uyarır, px

enum Knit { HELD, CREAKING, BROKEN }

@export var length := 192.0 ## İki yakanın arası, px
@export var holds := ArmorData.Weight.LIGHT ## Taşıdığı en ağır yük
@export var careful_speed := 105.0 ## Bundan hızlı geçen ağır basar, px/sn
@export var creak_time := 0.55 ## Koptuğu ana kadar sızladığı süre, sn
@export var return_time := 4.0
@export var sag := 5.0 ## Ortadaki sarkma, yalnızca çizimde, px
@export var strand := Color(0.2, 0.15, 0.16)
@export var shine := Color(0.62, 0.5, 0.44)
@export var braid := Color(0.86, 0.74, 0.5) ## Düğümü çözülmüş köprünün rengi

var state := Knit.HELD
var is_braided := false

var _left := 0.0
var _was_on := false
var _has_landed := false ## Üstüne yürüyerek değil, atlayarak gelindi
var _fall := 0.0 ## Kopan uçların sarkması, 0–1
var _press := Vector2.ZERO ## Üstündekinin yeri (x) ve köprüyü eğmesi (y)
var _time := 0.0

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var sensor: Area2D = $Sensor


func _ready() -> void:
	add_to_group(&"item_asks")
	var board := RectangleShape2D.new()
	board.size = Vector2(length, 5)
	shape.shape = board
	var zone := RectangleShape2D.new()
	zone.size = Vector2(length - 4.0, 4)
	$Sensor/CollisionShape2D.shape = zone


func _physics_process(delta: float) -> void:
	_time += delta
	var walker := _walker()
	_press.y = move_toward(_press.y, 1.0 if walker != null else 0.0, delta * 6.0)
	if walker != null:
		_press.x = to_local(walker.global_position).x
	if walker != null and not _was_on:
		_has_landed = absf(_press.x) < length * 0.5 - 20.0
	_was_on = walker != null
	match state:
		Knit.HELD:
			if walker != null and not carries(walker):
				state = Knit.CREAKING
				_left = creak_time
				AudioManager.play_at(&"log_creak", walker.global_position)
		Knit.CREAKING:
			_left -= delta
			if _left <= 0.0:
				_snap()
		Knit.BROKEN:
			_fall = minf(_fall + delta * 3.0, 1.0)
			_left -= delta
			if _left <= 0.0:
				reset()
				AudioManager.play_at(&"seal_tie", global_position)
	queue_redraw()


## Ağır zırhla gelene hafif zırhı nasıl giyeceği gösterilir; hafif zırhlıya nasıl geçeceği.
func ask(player: Player) -> ItemAsk:
	var away := (player.global_position - global_position).abs()
	if is_braided or away.x > length * 0.5 + ASK_REACH.x or away.y > ASK_REACH.y:
		return null
	var light: ArmorData = player.armor if player.armor.weight <= holds else player.armors[0]
	return ItemAsk.of(light, "Köprüde yavaş yürü: koşma, atlama", "", "Köprü bu zırhı taşımaz.")


func carries(player: Player) -> bool:
	var hurries := _has_landed or absf(player.velocity.x) > careful_speed
	return is_braided or int(player.armor.weight) + int(hurries) <= holds


func reset() -> void:
	state = Knit.HELD
	_fall = 0.0
	shape.set_deferred(&"disabled", false)


## Ruh düğümü çözdü: örgü sıkılaşır, her ağırlığı taşır.
func open(_instant := false) -> void:
	is_braided = true
	reset()


func _snap() -> void:
	state = Knit.BROKEN
	_left = return_time
	shape.set_deferred(&"disabled", true)
	AudioManager.play_at(&"kut_snap", global_position)


func _walker() -> Player:
	for body in sensor.get_overlapping_bodies():
		if body is Player and body.is_on_floor():
			return body
	return null


func _draw() -> void:
	var half := length * 0.5
	var count := 7 if is_braided else 4
	for i in count:
		var lift := (i - (count - 1) * 0.5) * (1.2 if is_braided else 1.6)
		var color := braid.darkened(0.45 - 0.07 * i) if is_braided else (shine if i == 0 else strand.lightened(0.07 * i))
		if state == Knit.BROKEN:
			for side: float in [-1.0, 1.0]:
				_hang(side, half, lift, color)
			continue
		var points := PackedVector2Array()
		for step in 25:
			var x := lerpf(-half, half, step / 24.0)
			points.append(Vector2(x, _sag_at(x) + lift * sin(step * 0.9 + i * 1.7) + 1.5))
		draw_polyline(points, color, 1.0)
	# Uçlardaki kemik kazıklar
	for side: float in [-1.0, 1.0]:
		draw_rect(Rect2(side * (half + 3.0) - 2.0, -9, 4, 13), Color(0.46, 0.41, 0.37))
		draw_rect(Rect2(side * (half + 3.0) - 3.0, -11, 6, 3), Color(0.7, 0.64, 0.55))


func _sag_at(x: float) -> float:
	var t := x / (length * 0.5)
	var deep := sag * (1.0 - t * t)
	if _press.y > 0.0:
		deep += 2.5 * _press.y * exp(-pow((x - _press.x) / 22.0, 2.0))
	if state == Knit.CREAKING:
		deep += sin(_time * 70.0 + x * 0.3)
	return deep


## Kopan yarı, bağlı olduğu kazıktan aşağı sallanır.
func _hang(side: float, half: float, lift: float, color: Color) -> void:
	var points := PackedVector2Array()
	var reach := minf(half, 70.0)
	for step in 12:
		var t := step / 11.0
		var angle := lerpf(0.0, PI * 0.46, _fall) + sin(_time * 3.0 + t * 2.0) * 0.06
		points.append(Vector2(side * (half - cos(angle) * reach * t) + lift, sin(angle) * reach * t))
	draw_polyline(points, color, 1.0)
