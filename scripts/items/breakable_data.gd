class_name BreakableData
extends Resource
## Kırılabilir bir nesne türü: çizimi, parçaları, sesi ve içinden çıkabilecekler.

@export var texture: Texture2D
@export var size := Vector2(24, 18) ## Vurulabilir alan; alt kenarın ortası düğümün yeridir
@export var shards: Array[Color] = [Color(0.5, 0.35, 0.22)]
@export var shard_count := 14
@export var dust := 1.0 ## Toz bulutunun gücü
@export var sound := &"pot_break"

@export_group("İçinden çıkanlar")
@export_range(0.0, 1.0) var flask_chance := 0.02 ## Bir yudum kımız
@export_range(0.0, 1.0) var coin_chance := 0.45 ## Tamgalı yarmak
@export var coins := Vector2i(1, 3)
