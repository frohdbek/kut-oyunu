class_name StateMachine
extends Node
## Genel durum makinesi. Alt düğümleri durum olarak kullanır; durum adı düğüm adıdır.
## Sahibi start() ile başlatır ve her fizik karesinde physics_update() çağırır.

signal state_changed(state_name: StringName)

@export var initial_state: State

var current: State


func start() -> void:
	for child in get_children():
		if child is State:
			child.machine = self
	_enter_state(initial_state)


func physics_update(delta: float) -> void:
	current.physics_update(delta)


func transition_to(state_name: StringName) -> void:
	var next := get_node_or_null(NodePath(state_name)) as State
	if next == null:
		push_error("Durum bulunamadı: %s" % state_name)
		return
	current.exit()
	_enter_state(next)


func _enter_state(state: State) -> void:
	current = state
	current.enter()
	state_changed.emit(current.name)
