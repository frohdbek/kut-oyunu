class_name BossArena
extends Node2D
## Boss savaşının akışı: oyuncu girince kapı kapanır, can barı açılır.
## Oyuncu ölürse her şey başa döner; boss ölürse sonuç kayda geçer.

@export var boss_id := "" ## Bölüm içinde benzersiz olmalı; kayıtta kullanılır
@export var victory_text := ""
@export var bounds := Rect2(0, -224, 560, 224) ## Dövüş alanı, yerel koordinat; alt kenar zemindir
@export var door_fade_time := 0.4
@export_range(0.0, 1.0) var darkness_strength := 1.0 ## set_darkness() en çok bu kadar karartır
@export var music: AudioStream
@export var rage_music: AudioStream ## Müziğe eşlik eden katman; boss set_rage() ile açar
@export_group("Giriş")
@export var intro_runes: Texture2D ## Boss'un adı Göktürk harfleriyle (tools/ui/build_runes.gd)
@export var intro_epithet := "" ## Adın altındaki kısa söz
@export var intro_time := 3.2 ## İlk görüşte süre, sn; sonra kısa ad bandı

const INTRO_SCENE := preload("res://scenes/ui/boss_intro.tscn")

var is_fighting := false
var intro: BossIntro

@onready var boss: Boss = $Boss
@onready var trigger: Area2D = $Trigger
@onready var door_shape: CollisionShape2D = $Door/CollisionShape2D
@onready var door_visual: CanvasItem = $Door/Visual
## Varsa boss yenilene kadar kapalı durur ve sonraki bölgenin yolunu açar.
@onready var exit_door: StaticBody2D = get_node_or_null(^"ExitDoor")
@onready var darkness: ArenaDarkness = get_node_or_null(^"Darkness")


func _ready() -> void:
	boss.arena = self
	boss.died.connect(_on_boss_died)
	trigger.body_entered.connect(_on_trigger_entered)
	door_visual.modulate.a = 0.0
	door_shape.disabled = true
	if is_defeated():
		_open_exit()
		boss.queue_free()


func is_defeated() -> bool:
	return GameManager.has_flag(_flag())


## Bölüm, oyuncu dirilince veya dinlenince çağırır. Boss kendini Enemy.reset() ile toparlar.
func reset() -> void:
	if is_instance_valid(intro):
		intro.skip()
	if is_fighting:
		_end_fight()


func set_darkness(active: bool) -> void:
	if darkness != null:
		darkness.fade_to(darkness_strength if active else 0.0)


func set_rage(active: bool) -> void:
	AudioManager.set_music_intensity(active)
	_hud().set_boss_rage(active)


## Dünya koordinatındaki x değerini duvarlardan `margin` px içeride tutar.
func clamp_x(x: float, margin: float) -> float:
	var left := global_position.x + bounds.position.x
	return clampf(x, left + margin, left + bounds.size.x - margin)


func center_x() -> float:
	return global_position.x + bounds.get_center().x


func _on_trigger_entered(body: Node2D) -> void:
	if not body is Player or body.is_dead() or is_fighting or is_defeated():
		return
	if not is_instance_valid(boss):
		return
	is_fighting = true
	_set_door_closed(true)
	AudioManager.play_at(&"arena_door", $Door.global_position)
	AudioManager.play_music(music, rage_music)
	if not GameManager.skip_boss_intros:
		var seen := GameManager.has_flag(intro_flag())
		GameManager.set_flag(intro_flag())
		intro = INTRO_SCENE.instantiate()
		add_child(intro)
		intro.play(boss, body, intro_runes, boss.stats.display_name, intro_epithet, not seen, intro_time)
		if not seen:
			boss.set_physics_process(false)
			await intro.finished
			if not is_instance_valid(boss):
				return
			boss.set_physics_process(true)
			if not is_fighting:
				return
	_hud().show_boss(boss.stats.display_name, boss.health)
	boss.wake()


func _on_boss_died(_enemy: Enemy) -> void:
	GameManager.set_flag(_flag())
	_end_fight()
	_open_exit()
	_hud().show_title(victory_text)
	AudioManager.play(&"victory")
	# Bölüm aynı sinyalde Kut ödülünü ekler; kayıt ondan sonra yazılsın.
	SaveManager.save_game.call_deferred()


func _end_fight() -> void:
	is_fighting = false
	AudioManager.stop_music()
	_set_door_closed(false)
	_hud().hide_boss()


func _open_exit() -> void:
	if exit_door == null:
		return
	(exit_door.get_node(^"CollisionShape2D") as CollisionShape2D).set_deferred("disabled", true)
	create_tween().tween_property(exit_door, "modulate:a", 0.0, door_fade_time)


func _set_door_closed(closed: bool) -> void:
	door_shape.set_deferred("disabled", not closed)
	create_tween().tween_property(door_visual, "modulate:a", 1.0 if closed else 0.0, door_fade_time)


func _hud() -> HUD:
	return (owner as Level).hud


## Girişin görüldüğü kayıt adı; bir kez görülünce kısa banda döner.
func intro_flag() -> String:
	return "giris:%s" % _flag()


func _flag() -> String:
	return "%s:%s" % [owner.scene_file_path, boss_id]
