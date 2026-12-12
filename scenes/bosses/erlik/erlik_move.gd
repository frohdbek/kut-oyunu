class_name ErlikMove
extends Resource
## Erlik'in bir hamlesi: sırayla yapılan vuruşlar, seçilme ağırlığı ve hedefe uzaklık aralığı.
## Yere inen kılıç ("slam") her zaman iki yana ateş yürütür; "call" vuruşunun etkisini `effect` söyler.

enum Effect { NONE, HANDS, INFERNO }

@export var combo: Array[AttackData] = []
@export var weight := 1.0
@export var reach := Vector2(0, 100) ## Hedef bu uzaklıklar arasındaysa seçilebilir, px
@export var effect := Effect.NONE
