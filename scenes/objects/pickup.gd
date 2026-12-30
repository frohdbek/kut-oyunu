class_name Pickup
extends Area2D
## Yerden bir kez alınan kalıcı eşya. Ne verdiğini ve kayıt adını türeyen sınıf belirler.

@export var title := ""
@export_multiline var description := ""
@export var needs_flag := "" ## Boş değilse bu kayıt adı gelene kadar görünmez (yenilen boss)


func _ready() -> void:
	if GameManager.has_flag(flag()):
		queue_free()
		return
	body_entered.connect(_on_body_entered)
	if not needs_flag.is_empty() and not GameManager.has_flag(needs_flag):
		visible = false
		set_deferred(&"monitoring", false)
		GameManager.flag_set.connect(_on_flag_set)


func _on_flag_set(flag_name: String) -> void:
	if flag_name != needs_flag:
		return
	for arena: BossArena in get_tree().get_nodes_in_group(&"boss_arenas"):
		if arena.is_parting and arena.is_beaten_by(flag_name): # Boss'un bedeni ve vedası bitmeden ödül belirmez
			await arena.parted
			if not is_inside_tree():
				return
			modulate.a = 0.0
			visible = true
			await create_tween().tween_property(self, "modulate:a", 1.0, 0.0 if UI.is_calm() else 0.8).finished
	visible = true
	monitoring = true


func flag() -> String:
	return ""


func grant(_player: Player) -> void:
	pass


## Kuşanılan türler boş bırakmaz: eşya kendiliğinden kuşanılmaz, sözün sonu nereden kuşanılacağını söyler.
func equip_hint() -> String:
	return ""


## Türünün ilki bulununca kuşanması adım adım öğretilen eşya (StepGuide).
func taught() -> ItemData:
	return null


func _told() -> String:
	return description if equip_hint().is_empty() else tr(description).get_slice("{inventory}", 0).strip_edges() + "  {inventory}: " + tr(equip_hint())


func _on_body_entered(body: Node2D) -> void:
	if body is not Player or body.is_dead():
		return
	GameManager.set_flag(flag())
	grant(body)
	SaveManager.save_game()
	var hud := (owner as Level).hud
	hud.show_title(title)
	hud.queue_subtitle(_told().strip_edges())
	AudioManager.play(&"level_up")
	(owner as Level).guide.teach(taught())
	queue_free()
