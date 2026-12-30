extends Node2D
## Kaba dikili taş. Aynı taş yan yana dizilmesin diye çizimini yerinden seçer.

@export var looks: Array[Texture2D]
@export var pick := -1 ## Verilirse yerine bakmadan bu çizim (iki bölümde aynı taş)


func _ready() -> void:
	if not looks.is_empty():
		$Sprite.texture = looks[posmod(int(position.x / 38.0) if pick < 0 else pick, looks.size())]
