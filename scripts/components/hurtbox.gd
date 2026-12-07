class_name Hurtbox
extends Area2D
## Vurulabilir alan. Sahibi `handler` atar; vuruşun sonucuna o karar verir.

enum Result { IGNORED, HIT, BLOCKED, PARRIED, GUARD_BROKEN }

## func(hit: HitInfo) -> Hurtbox.Result
var handler: Callable


func receive(hit: HitInfo) -> Result:
	return handler.call(hit)
