extends Node
## Bölümler arasında yaşayan oyun durumu: Kut, düşen Kut ve son dinlenilen ağaç.

signal kut_changed(amount: int)

var kut := 0
## Son dinlenilen ağaç. Boşsa oyuncu bölümün başlangıç noktasında doğar.
var checkpoint_level := ""
var checkpoint_tree := ""
## Ölünce düşen Kut. Miktar 0 ise yerde Kut yoktur.
var dropped_amount := 0
var dropped_level := ""
var dropped_position := Vector2.ZERO


func new_game() -> void:
	from_dict({})


func add_kut(amount: int) -> void:
	kut += amount
	kut_changed.emit(kut)


## Tüm Kut'u yere düşürür. Daha önce düşüp alınmamış Kut kaybolur.
func drop_kut(level: String, at: Vector2) -> void:
	dropped_amount = kut
	dropped_level = level
	dropped_position = at
	add_kut(-kut)


func recover_kut() -> void:
	add_kut(dropped_amount)
	dropped_amount = 0


func set_checkpoint(level: String, tree_id: String) -> void:
	checkpoint_level = level
	checkpoint_tree = tree_id


func to_dict() -> Dictionary:
	return {
		"kut": kut,
		"checkpoint_level": checkpoint_level,
		"checkpoint_tree": checkpoint_tree,
		"dropped_amount": dropped_amount,
		"dropped_level": dropped_level,
		"dropped_x": dropped_position.x,
		"dropped_y": dropped_position.y,
	}


func from_dict(data: Dictionary) -> void:
	kut = int(data.get("kut", 0))
	checkpoint_level = str(data.get("checkpoint_level", ""))
	checkpoint_tree = str(data.get("checkpoint_tree", ""))
	dropped_amount = int(data.get("dropped_amount", 0))
	dropped_level = str(data.get("dropped_level", ""))
	dropped_position = Vector2(float(data.get("dropped_x", 0.0)), float(data.get("dropped_y", 0.0)))
	kut_changed.emit(kut)
