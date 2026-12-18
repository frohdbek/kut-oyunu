class_name FloorLook
extends Resource
## Katlı bölümde bir katın görünüşü: göğü, ışığı ve havası. `FloorSky` alp'in yüksekliğine göre seçer.

@export var top_row := 0 ## Katın en üst karo satırı; altındaki kat bundan sonra başlar
@export var sky: Texture2D ## Ekrana sabit gök
@export var ambient := Color.WHITE
@export var moon_energy := 0.9
@export var moon_color := Color.WHITE
@export var moon_angle := 0.0 ## Düşeyden sağa, derece
@export var air: AtmosphereData
@export var ground_share := 0.0 ## Ufuktaki sırtların (Far, Near) ve ön otların görünürlüğü; yükseldikçe kaybolur
@export var mist := Color(1, 1, 1, 0.35) ## Geriden kayan bulutun rengi
