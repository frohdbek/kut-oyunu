class_name LevelExit
extends Area2D
## İki bölge arasındaki geçit. Oyuncu girince hedef bölge açılır ve oradaki aynı adlı geçitten çıkar.
## Atlı giren alp, öbür yanda ata binilen yere çıkarsa yine atlı başlar.
## Alp yaklaşınca hedef bölüm arka planda yüklenir; geçişte ekran kararmaz, süpürülür (`ScreenFade.sweep_scene`)
## ve alp öbür yanda aynı hızla, aynı yöne giderek belirir.

@export_file("*.tscn") var target_level := ""
@export var exit_id := "" ## İki bölgedeki karşılıklı geçitlerde aynı olmalı
@export var arrival_offset := Vector2(40, 0) ## Buradan çıkan oyuncunun yeri; alanın dışında olmalı
@export var preload_reach := 960.0 ## Alp bu kadar yaklaşınca hedef bölüm yüklenmeye başlar, px
@export var release_reach := 1440.0 ## Bu kadar uzaklaşınca yüklenen bölüm bırakılır, px

@export_group("Ağız")
@export var mouth_length := 0.0 ## Çıkıştan öteye boyanan yol, px; 0 ise ağız boyanmaz (açık bozkır)
@export var mouth_height := 64.0 ## Tünelin yüksekliği, px
@export var mouth_color := Color.BLACK ## Yolun karıştığı renk: karanlık, gün ışığı ya da Tamu kızılı
@export var mouth_fade := 72.0 ## Rengin çıkıştan önce koyulaşmaya başladığı uzaklık, px

const BANDS := 6 ## Koyulaşmanın kaç parçada çizildiği
const MOUTH_Z := 5 ## Alp ağzın içinde kaybolur: karakterlerin önünde

var _player: Player
var _is_near := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if mouth_length > 0.0:
		z_index = MOUTH_Z
		var unlit := CanvasItemMaterial.new()
		unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		material = unlit


## Yolun öteye sürdüğü görünsün: tünel renge karışır, alp duvara değil ağzın içine yürür.
func _draw() -> void:
	if mouth_length <= 0.0:
		return
	var way := heading()
	var clear := Color(mouth_color, 0.0)
	for i in BANDS: # Renk düz değil kavisle koyulaşır: ağız uzaktan leke gibi durmaz
		var from := float(i) / BANDS
		var to := float(i + 1) / BANDS
		_draw_band((from - 1.0) * mouth_fade * way, (to - 1.0) * mouth_fade * way,
				clear.lerp(mouth_color, from * from), clear.lerp(mouth_color, to * to))
	_draw_band(0.0, mouth_length * way, mouth_color, mouth_color)


func _draw_band(from: float, to: float, start: Color, end: Color) -> void:
	draw_polygon(PackedVector2Array([Vector2(from, -mouth_height), Vector2(to, -mouth_height), Vector2(to, 0), Vector2(from, 0)]),
			PackedColorArray([start, end, end, start]))


## Geçide giriş yönü: varış yerinin tersi (buradan çıkan oyuncu geçitten uzaklaşır).
func heading() -> float:
	return -signf(arrival_offset.x)


func _physics_process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group(&"player") as Player
		if _player == null:
			return
	var gap := _player.global_position.distance_to(global_position)
	if gap < (release_reach if _is_near else preload_reach):
		_is_near = true
		ScreenFade.preload_scene(target_level)
	elif _is_near:
		_is_near = false
		ScreenFade.forget_scene(target_level)


func _on_body_entered(body: Node2D) -> void:
	if body is not Player or body.is_dead() or ScreenFade.is_busy:
		return
	var way := heading() if not is_zero_approx(arrival_offset.x) else float(body.facing)
	GameManager.start_travel(exit_id, body.health.current, body.flask.charges, body.horse != null)
	GameManager.travel_speed = absf(body.velocity.x) if signf(body.velocity.x) == way else 0.0
	SaveManager.save_game()
	get_tree().paused = true # Geçerken oyuncu ölmesin; geçiş duraklatmayı kaldırır.
	ScreenFade.sweep_scene(target_level, int(way))
