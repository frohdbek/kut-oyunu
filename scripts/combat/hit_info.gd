class_name HitInfo
extends RefCounted
## Hitbox'tan Hurtbox'a giden tek vuruş bilgisi.

var attack: AttackData
var damage := 0.0
var critical_multiplier := 1.0 ## Sersemlemiş hedefe uygulanır
var direction := 1 ## Vuruşun gittiği yön
