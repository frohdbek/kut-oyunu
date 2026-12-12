class_name KapakTasi
extends RockPlug
## Kuyunun ağzını zeminle aynı hizada örten yassı taş: üstünden yürünür, atla geçilir. Düğümü çözülünce toprağın içine kayar.
## Açıkken kuyuya yalnızca yaya düşer; atlı alp ve başıboş at ağzın üstünden atlayıp geçer.

const FOOT_REACH := 220.0 ## Yaya alp bu kadar yakınken ağız açıktır, px


func _physics_process(_delta: float) -> void:
	if not is_open:
		return
	var player := (owner as Level).player
	var on_foot := player.horse == null and player.global_position.distance_to(global_position) < FOOT_REACH
	if shape.disabled != on_foot:
		shape.set_deferred("disabled", on_foot)


func _roll(amount: float) -> void:
	pivot.position.x = roll_distance * amount
