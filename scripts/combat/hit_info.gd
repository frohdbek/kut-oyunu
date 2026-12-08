class_name HitInfo
extends RefCounted
## Hitbox'tan Hurtbox'a giden tek vuruş bilgisi.

var attack: AttackData
var damage := 0.0
var critical_multiplier := 1.0 ## Sersemlemiş hedefe uygulanır
var direction := 1 ## Vuruşun gittiği yön

# Vurulan doldurur; yalnızca görüntü ve ses bunlara bakar.
var blood := Color(0.72, 0.1, 0.12) ## Sıçrayan kanın veya gölge özünün rengi
var is_critical := false
var is_kill := false
var is_boss_kill := false
var is_glancing := false ## Kalın deriden sekti, hasarın azı geçti
