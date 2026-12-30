class_name CanIsiklari
extends Node2D
## Albastı'nın saçına dolanmış, çaldığı can ışıkları (OT-215): çizimin her karesinde kendi yerlerinde dururlar
## (AlbastiNoktalari). Canı azaldıkça biri kurtulup yükselir; ölünce kalanlar birer birer gider.

const CORE := Color(0.95, 1.0, 0.98)
const HALO := Color(0.5, 0.9, 0.95)
const WARM := Color(1.0, 0.8, 0.42) ## Vedadaki ışıkların rengi (BossFarewell); ölümde canlar ona döner
const RISE := 34.0 ## Kurtulan canın yükselme hızı, px/sn
const LIFE := 3.2

var strength := 1.0 ## 0 sönük, 1 parlak: geçişte kısılır, hayalette artar
var shown := 99 ## Saçta kalan ışık sayısı

var _time := 0.0
var _free: Array[Dictionary] = [] ## Kurtulanlar: yeri (dünya), yaşı, salınımı
var _queue := 0.0
var _releasing := false
var _every := 0.24 ## Ölümde iki canın arası, sn
var _held := 1 ## Ölürken yumakta kalmış canlar

@onready var boss: Albasti = owner


func _init() -> void:
	z_index = 7
	light_mask = 0
	var unlit := CanvasItemMaterial.new()
	unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unlit


func reset() -> void:
	shown = 99
	strength = 1.0
	_free.clear()
	_releasing = false


## Bu formda saçta kaç ışık kalmalı: formun başında hepsi, sonunda üçte biri.
func settle(share: float) -> void:
	var count := boss.points().count
	var left := ceili(count * lerpf(0.34, 1.0, clampf(share, 0.0, 1.0)))
	while mini(shown, count) > left:
		shown = mini(shown, count) - 1
		_let_go(shown)
	shown = mini(shown, count)


## Yeni formun ışıkları yerlerine toplanır.
func gather() -> void:
	shown = boss.points().count


## Ölüm: yumak çözülür, kalan canlar birer birer yükselir.
func release_all() -> void:
	_releasing = true
	_queue = 0.7
	_every = clampf(1.8 / maxi(mini(shown, boss.points().count), 1), 0.2, 0.6)
	_held = maxi(mini(shown, boss.points().count), 1)


## Ölümde yumaktan çıkmış canların payı.
func gone_share() -> float:
	return 1.0 - clampf(shown / float(_held), 0.0, 1.0)


func _let_go(index: int) -> void:
	var at := _place(index)
	_free.append({at = at, age = 0.0, salt = index * 1.7 + _time, is_last = _releasing})
	AudioManager.play_at(&"can_kurtulur", at)


func _place(index: int) -> Vector2:
	var sprite := boss.visual.sprite
	return boss.visual.to_global(sprite.position + boss.points().light(sprite.animation, sprite.frame, index) * sprite.scale)


func _process(delta: float) -> void:
	queue_redraw() # Donma karesinde de: çizimle birlikte dursunlar
	if GameFeel.is_frozen():
		return
	_time += delta
	if _releasing:
		_queue -= delta
		if _queue <= 0.0:
			if shown > 0:
				shown -= 1
				_let_go(shown)
				_queue = _every
			else:
				_releasing = false
	for life in _free:
		life.age += delta
	_free = _free.filter(func(life: Dictionary) -> bool: return life.age < LIFE)


func _draw() -> void:
	var seen := strength * boss.visual.visibility * (1.0 - boss.visual.dissolve if not boss.is_dead() else 1.0)
	if seen > 0.02:
		for i in mini(shown, boss.points().count):
			var beat := 0.72 + 0.28 * sin(_time * 2.3 + i * 1.9)
			_spark(to_local(_place(i)), seen * beat, 1.0)
	for life in _free:
		var age: float = life.age
		var at: Vector2 = life.at + Vector2(sin(age * 2.6 + life.salt) * (3.0 + age * 7.0), -RISE * age * (0.6 + age * 0.35))
		var alpha := minf(age * 5.0, 1.0) * clampf((LIFE - age) / 1.2, 0.0, 1.0)
		var halo := HALO.lerp(WARM, clampf(age * 0.8, 0.0, 1.0)) if life.is_last else HALO
		for step in 5:
			var past := maxf(age - step * 0.07, 0.0)
			var tail: Vector2 = life.at + Vector2(sin(past * 2.6 + life.salt) * (3.0 + past * 7.0), -RISE * past * (0.6 + past * 0.35))
			draw_rect(Rect2(to_local(tail).round(), Vector2.ONE), Color(halo, alpha * (0.6 - step * 0.1)))
		_spark(to_local(at), alpha, 1.35, halo)


func _spark(at: Vector2, alpha: float, size: float, halo := HALO) -> void:
	var place := at.round()
	draw_circle(place, 7.0 * size, Color(halo, 0.10 * alpha))
	draw_circle(place, 4.0 * size, Color(halo, 0.20 * alpha))
	draw_rect(Rect2(place - Vector2.ONE, Vector2(2, 2)), Color(CORE, alpha))
	draw_rect(Rect2(place + Vector2(-1, -2), Vector2(1, 1)), Color(halo, 0.8 * alpha))
