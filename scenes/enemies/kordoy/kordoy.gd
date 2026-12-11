class_name Kordoy
extends Kuzgun
## Kordoy: Erlik'in körüğünden doğan, bataklığı kokutan dişi kuş (Ögel M1 s. 462). Kuzgun gibi süzülüp dalar
## ama başa konmaz; her dalışın sonunda indiği yere kokuşmuş bir bulut bırakır (basanı yavaş yavaş yaralar,
## kalkan ve parry işlemez). Bulutlar alanı daraltır, alp'i yerinden oynatır.

@export var stink_attack: AttackData ## Kokuşmuş bulut; mermisi yerde kalan iz


## Başa konmaz: dalış değince yalnızca yaralar.
func _on_dive_hit(_result: Hurtbox.Result) -> void:
	pass


func _dive(delta: float) -> void:
	super(delta)
	if mode == Mode.HOVER and stink_attack != null:
		var cloud: Node2D = stink_attack.projectile.instantiate()
		cloud.position = position
		get_parent().add_child(cloud)
		cloud.launch(stink_attack, Vector2(facing, 0))
