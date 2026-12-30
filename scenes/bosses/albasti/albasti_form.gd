class_name AlbastiForm
extends Resource
## Albastı'nın bir formu: çizimi, karanlıkta parlayan renkleri, ışıklarının yeri ve bedeninin boyu.

@export var frames: SpriteFrames
@export var shine: PackedColorArray = [] ## Karanlıkta parlayan iki renk: göz ve boğaz (albasti_goz.gdshader)
@export var points: AlbastiNoktalari
@export var body := Vector2(38, 112) ## Yol kesen beden, ayak noktasının üstünde ortalı
@export var hurt := Rect2(-24, -112, 66, 112) ## Vurulan alan, sağa bakarken; çizime uyar
@export var shadow := 34.0 ## Ayak gölgesinin yarı eni
