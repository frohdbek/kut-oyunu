class_name AtmosphereData
extends Resource
## Bir yerin havası. Alan adları gölgelendiricilerdeki uniform adlarıdır; yüzeyden yeraltına hepsi birlikte geçer.

@export var wind_strength := 1.0
@export var wind_wave := 0.0 ## Otların üstünden yürüyen geniş dalga; bozkırda açılır
@export var rim_strength := 0.3 ## Karakterlerin kenarına düşen ay ışığı

@export_group("Uzaklık")
@export var haze_color := Color(0.1, 0.14, 0.24) ## Arka planın üstüne binen pus
@export_range(0.0, 1.0) var haze := 0.25
@export var haze_top := 0.35 ## Pusun başladığı yer, ekran yüksekliğine oranla
@export var moon_at := Vector2(0.775, 0.215) ## Ayın ekrandaki yeri; huzmeler buradan yayılır
@export var moon_hole := 0.06 ## Ayın yuvarlağı: hale bunun dışından başlar; gökte ay ya da güneş yoksa 0
@export var moon_glow := Color(0.1, 0.14, 0.26)
@export var moon_glow_falloff := 2.6
@export_range(0.0, 1.0) var back_shade := 0.15 ## Karakterlerin arkasındaki her şeyi karartır; dövüş okunaklı kalır

@export_group("Huzme")
@export var shaft_color := Color(0.5, 0.65, 1.0)
@export var shaft_behind := 0.2 ## Karakterlerin arkasında
@export var shaft_front := 0.05
@export var shaft_reach := 1.2 ## Ekran yüksekliğine oranla
@export var shaft_spread := 1.0 ## Yelpazenin yarı açısı, radyan

@export_group("Sis")
@export var mist_color := Color(0.3, 0.36, 0.5)
@export var mist_behind := 0.3
@export var mist_front := 0.1
@export var mist_drift := 5.0 ## px/sn

@export_group("Uçuşanlar")
@export var mote_color := Color(1.0, 0.45, 0.15)
@export_range(0.0, 1.0) var mote_amount := 0.0
@export var mote_rise := 9.0 ## px/sn

@export_group("Görüntü")
@export var bloom := 0.8
@export var bloom_threshold := 0.35
@export var exposure := 1.0
@export var contrast := 1.0
@export var saturation := 1.1
@export var shadow_tint := Color(0.5, 0.5, 0.5) ## 0.5 gri etkisizdir
@export var light_tint := Color(0.5, 0.5, 0.5)
@export var vignette := 0.5
