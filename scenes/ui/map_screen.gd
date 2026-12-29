class_name MapScreen
extends CanvasLayer
## Harita: gezilen bölgeler, kutsal ağaçlar, bağlı kazıklar, bosslar ve alp'in yeri. Açıkken oyun durur.
## Kazıktan açılınca (open_road) yalnızca gidilebilecek kazıklar seçilir; onaylanan kazığa yola çıkılır.

signal chosen(post_id: String)

const WORLD: WorldMap = preload(WorldMap.PATH)
const BOSSES := {
	sari_albasti = "Sarı Albastı", albasti = "Albastı", yelbegen = "Yelbegen", tepegoz = "Tepegöz", kara_kus = "Kara Kuş", erlik_han = "Erlik Han",
}
const POST_DROP := Vector2(0, 18) ## Ağaçla kazık yan yanadır; kazık yerin altına çizilir ki ikisi de görünsün (karo)

var is_road := false ## Kazık Yolu: seçim yolculuktur
var _player: Player
var _level := ""
var _stick_free := true ## Çubuk ortaya dönmeden ikinci adım atılmaz

@onready var panel: Control = $Center
@onready var canvas: MapCanvas = %Canvas
@onready var heading: Label = %Heading
@onready var title_label: Label = %Title
@onready var note_label: Label = %Note
@onready var hint_label: Label = %Hint


func _ready() -> void:
	hide()
	canvas.hovered.connect(select)
	canvas.clicked.connect(_on_clicked)
	UI.device_changed.connect(_show_hint)


func bind(player: Player, level: String) -> void:
	_player = player
	_level = level


func _unhandled_input(event: InputEvent) -> void:
	if visible or not event.is_action_pressed(&"map"):
		return
	if get_tree().paused or ScreenFade.is_busy or _player == null or _player.is_dead() or _player.input_locked:
		return
	get_viewport().set_input_as_handled()
	open()


func _input(event: InputEvent) -> void:
	if not visible or event is InputEventMouse:
		return
	get_viewport().set_input_as_handled()
	if event.is_action_pressed(&"map") or event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		AudioManager.play(&"ui_back")
		close()
		return
	if event.is_action_pressed(&"ui_accept") or event is InputEventKey and event.is_action_pressed(&"interact"):
		_confirm()
		return
	var step := _direction(event)
	if step.x != 0:
		select(canvas.selected + step.x)
	elif step.y != 0:
		_jump_region(step.y)


func _direction(event: InputEvent) -> Vector2i:
	if event is InputEventJoypadMotion:
		if event.axis not in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
			return Vector2i.ZERO
		if absf(event.axis_value) < 0.3:
			_stick_free = true
		if absf(event.axis_value) < 0.6 or not _stick_free:
			return Vector2i.ZERO
		_stick_free = false
		var way := 1 if event.axis_value > 0.0 else -1
		return Vector2i(way, 0) if event.axis == JOY_AXIS_LEFT_X else Vector2i(0, way)
	var ways := {left = Vector2i.LEFT, right = Vector2i.RIGHT, up = Vector2i.UP, down = Vector2i.DOWN}
	for way: String in ways:
		if event.is_action_pressed("ui_" + way, true) or event.is_action_pressed("move_" + way, true):
			return ways[way]
	return Vector2i.ZERO


func open() -> void:
	is_road = false
	_show(_collect([]))


## Kazık Yolu: verilen kazıktan gidilebilecek yerler.
func open_road(post: HitchingPost) -> void:
	is_road = true
	_show(_collect(post.destinations()))


func close() -> void:
	hide()
	get_tree().paused = false


## Seçilebilen işaretler, batıdan doğuya.
func stops() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for i in canvas.stops:
		found.append(canvas.marks[i])
	return found


func select(index: int) -> void:
	if canvas.stops.is_empty():
		return
	var before := canvas.selected
	canvas.selected = clampi(index, 0, canvas.stops.size() - 1)
	if before != canvas.selected:
		AudioManager.play(&"ui_move")
	var mark := stops()[canvas.selected]
	title_label.text = mark.title
	note_label.text = mark.note


func _show(marks: Array[Dictionary]) -> void:
	heading.text = "Kazık Yolu" if is_road else "Harita"
	canvas.show_map(WORLD, marks)
	canvas.stops.clear()
	for i in marks.size():
		if marks[i].is_stop:
			canvas.stops.append(i)
	canvas.stops.sort_custom(func(a: int, b: int) -> bool: return marks[a].at.x < marks[b].at.x)
	# Alp'in kendisinden, yolda ona en yakın kazıktan başlanır
	var region := WORLD.region_of(_level)
	var here := Vector2.ZERO if region.is_empty() else WorldMap.to_map(region, _player.global_position / 16.0)
	canvas.selected = 0
	for i in canvas.stops.size():
		if marks[canvas.stops[i]].at.distance_to(here) < marks[canvas.stops[canvas.selected]].at.distance_to(here):
			canvas.selected = i
	_show_hint()
	get_tree().paused = true
	show()
	title_label.text = ""
	note_label.text = ""
	select(canvas.selected)
	canvas.snap.call_deferred() # Ölçüsü ilk açılışta bu karenin sonunda belli olur
	UI.pop_in(panel)
	AudioManager.play(&"ui_open")


## Haritadaki bütün işaretler. Kazık Yolu'nda yalnızca `road` kazıkları seçilir.
func _collect(road: Array[String]) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	for region in WORLD.regions:
		var seen := WorldMap.seen_chunks(region)
		var add := func(kind: String, tile: Vector2, title: String, note: String, is_stop: bool, post := "") -> void:
			marks.append({kind = kind, at = WorldMap.to_map(region, tile), title = title, note = note,
					is_stop = is_stop, region = region.id, post = post})
		for id: String in region.trees:
			if WorldMap.chunk_of(region.trees[id] - Vector2(0, 1)) in seen:
				var is_last: bool = GameManager.checkpoint_level == region.level and GameManager.checkpoint_tree == id
				add.call("tree", region.trees[id], "%s: %s" % [tr(region.name), tr(region.tree_names[id])],
						"Son dinlendiğin kutsal ağaç" if is_last else "Kutsal ağaç", not is_road)
		for id: String in region.posts:
			if GameManager.has_flag(GameManager.POST + id):
				add.call("post", region.posts[id] + POST_DROP, HitchingPost.post_name(id),
						"Atınla bu kazığa var" if is_road else "Bağlı kazık. Yola bir kazığın başından çıkılır",
						id in road if is_road else true, id)
		if not region.boss.is_empty():
			var flag := "%s:%s" % [region.boss.level, region.boss.id]
			if GameManager.has_flag(flag) or GameManager.has_flag("giris:" + flag):
				add.call("boss", region.boss.at, "%s: %s" % [tr(region.name), tr(BOSSES[region.boss.id])],
						"Yenildi" if GameManager.has_flag(flag) else "Seni bekliyor", not is_road)
		if GameManager.dropped_amount > 0 and GameManager.dropped_level == region.level:
			add.call("kut", GameManager.dropped_position / 16.0, tr("%s: Düşen Kut") % tr(region.name),
					tr("%d Kut burada, seni bekliyor") % GameManager.dropped_amount, not is_road)
		if region.level == _level:
			add.call("alp", _player.global_position / 16.0, region.name, "Buradasın", not is_road)
	return marks


## Yukarı ve aşağı, komşu bölgenin ilk işaretine geçer.
func _jump_region(way: int) -> void:
	var list := stops()
	if list.is_empty():
		return
	var index := canvas.selected
	var region: String = list[index].region
	while index >= 0 and index < list.size() and list[index].region == region:
		index += way
	if index >= 0 and index < list.size():
		select(index)


func _confirm() -> void:
	if not is_road or canvas.stops.is_empty():
		return
	hide()
	AudioManager.play(&"ui_select")
	chosen.emit(stops()[canvas.selected].post)


func _on_clicked(index: int) -> void:
	select(index)
	_confirm()


func _show_hint() -> void:
	if is_road:
		hint_label.text = UI.hint([["side", "kazık seç"], ["accept", "yola çık"], ["back", "kal"]])
	else:
		hint_label.text = UI.hint([["side", "gez"], ["move", "bölge"], ["back", "kapat"]])
