extends RefCounted
## Testler için sürücü: alp'i tuşlarla, oyuncu gibi yürütür. Duvara dayanınca zıplar, E'ye basar.
## Yolun gerçekten geçilebildiğini denetler; alp'i bir yere ışınlamaz.

var tree: SceneTree
var player: Node2D


func _init(scene_tree: SceneTree, walker: Node2D) -> void:
	tree = scene_tree
	player = walker


## done true olana dek dir yönüne (1 sağ, -1 sol) yürür. Ulaşırsa true.
func walk(dir: int, done: Callable, limit := 900, should_interact := true) -> bool:
	var action := &"move_right" if dir > 0 else &"move_left"
	Input.action_press(action)
	var reached := false
	var jump_left := 0
	for i in limit:
		if done.call():
			reached = true
			break
		jump_left -= 1
		if jump_left <= 0 and player.is_on_floor() and player.is_on_wall():
			jump_left = 34
			Input.action_press(&"jump")
			if should_interact:
				tap(&"interact")
		elif jump_left == 6:
			Input.action_release(&"jump")
		await tree.physics_frame
	Input.action_release(action)
	Input.action_release(&"jump")
	return reached


func tap(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
