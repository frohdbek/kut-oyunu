class_name ProgressionData
extends Resource
## Seviye atlama sayıları. data/progression.tres üzerinden ayarlanır.

@export var base_cost := 80
@export var cost_growth := 1.3 ## Alınan her seviyede bedel bu kadar katlanır
@export var health_per_level := 12.0
@export var stamina_per_level := 8.0
@export var damage_per_level := 0.08 ## Hasar çarpanına eklenen oran


func cost(total_levels: int) -> int:
	return roundi(base_cost * pow(cost_growth, total_levels))
