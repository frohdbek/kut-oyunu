extends CanvasLayer
## Sahneler arasında geçiş. Geçiş sürerken tuşlar menülere ve dünyaya ulaşmaz.
## İki tür: kararma (`change_scene`; menüler, ölüm, kazık yolu) ve süpürme (`sweep_scene`; bölge geçitleri).
## Süpürmede ekran kararmaz: son kare donar, yeni bölüm hemen açılır, eski kare tozlu bir kenarla
## gidiş yönünde silinir. Bölüm önceden `preload_scene` ile arka planda yüklenmişse bekleme olmaz.

const SWEEP_SHADER := preload("res://scenes/ui/sweep.gdshader")
## İçinden sahne `preload` eden betikler. Motor bunları ilk kez arka planda derlerken yüzde beş ile on arasında kilitleniyor
## ve bölüm hiç açılmıyordu; açılışta bir kez derlenen betikte kilitlenme görülmedi. Eksik kalanı tests/test_yukleme.gd bulur.
const WARM: Array[String] = [
	"res://scenes/levels/level.gd", "res://scenes/levels/giris/gozcu_sirti.gd", "res://scenes/levels/giris/gun_batimi.gd",
	"res://scenes/levels/giris/ilk_gece.gd", "res://scenes/objects/giris/at_alistirma.gd", "res://scenes/objects/world/water.gd",
	"res://scenes/objects/tamu/terazi.gd", "res://scenes/objects/tamu/tas_kefesi.gd", "res://scenes/bosses/yelbegen/moon_fire.gd",
	"res://scenes/bosses/tepegoz/tepegoz.gd", "res://scenes/bosses/yaban_domuzu/yaban_domuzu.gd", "res://scenes/enemies/kulakli/kulakli.gd",
]
## Oyunun boş zemini. Projedeki renk stüdyo logosunun zeminidir: pencere yüklenirken de o renkte durur, logo ondan belirir.
const CLEAR := Color(0.051, 0.063, 0.122)

@export var duration := 0.35
@export var sweep_duration := 0.45
@export var stall_timeout := 10.0 ## Arka plandaki yükleme bu kadar süre hiç ilerlemezse takılmıştır, sn
@export var exit_timeout := 15.0 ## Kapanışta süren yükleme bu kadar beklenir; bitmezse oyun zorla kapanır, sn

var is_busy := false
var relaunch: Callable = _relaunch ## Takılan yüklemenin ardından oyunu yeniden açar; test araya girer

var _is_closed := false ## Kapanışta süren yüklemeler bitti

var _black := ColorRect.new()
var _shot := TextureRect.new()
var _requested: Dictionary[String, bool] = {} ## Yol → hâlâ isteniyor mu
var _started: Dictionary[String, bool] = {} ## Arka plana verilmiş yollar
var _running := "" ## Aynı anda tek bölüm yüklenir; öbürleri sırasını bekler
var _intro: Resource ## Boss girişinin betiği elde tutulur: savaş başlarken ana iş parçacığında derlenmesin


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_black.color = Color.BLACK
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.modulate.a = 0.0
	_black.hide()
	add_child(_black)
	_shot.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shot.stretch_mode = TextureRect.STRETCH_SCALE
	_shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = SWEEP_SHADER
	_shot.material = material
	_shot.hide()
	add_child(_shot)
	for path in WARM:
		load(path)
	_intro = load("res://scenes/ui/boss_intro.gd")
	get_tree().scene_changed.connect(RenderingServer.set_default_clear_color.bind(CLEAR), CONNECT_ONE_SHOT) # Logodan sonraki ilk sahne


## Pencere kapatıldı: bölüm kaydını aynı bildirimde yazar, ertelenen kapanış ondan sonra gelir.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		close_game.call_deferred()


## Oyunu motorun toparlanmasına girmeden kapatır. Kalabalık bölümlerde (Tamu) motor çıkışta kendi betiklerini boşaltırken
## on kapanışın üçünde çöküyordu; kayıt ve ayarlar o ana dek yazılmış olduğu için toparlanacak bir şey kalmaz.
func close_game() -> void:
	OS.kill(OS.get_process_id())


## Oyun kapanırken arka planda süren yükleme yarıda kesilmesin diye bitmesi beklenir.
## Yükleme takılırsa oyun kapanmadan asılı kalmaz: kayıt bu noktadan önce yazılmıştır, bekçi oyunu kapatır.
func _exit_tree() -> void:
	if _started.is_empty():
		return
	var guard := Thread.new()
	guard.start(_guard_exit.bind(Time.get_ticks_msec() + int(exit_timeout * 1000.0)))
	for path: String in _started:
		ResourceLoader.load_threaded_get(path)
	_started.clear()
	_is_closed = true
	guard.wait_to_finish()


## İstenmeyen yükleme bitince alınıp bırakılır; alınmayan sonuç bütün çizimleriyle bellekte kalırdı.
func _process(_delta: float) -> void:
	if _is_running():
		return
	for path: String in _requested.keys():
		if not _requested[path]:
			if _started.has(path):
				ResourceLoader.load_threaded_get(path)
				_started.erase(path)
			_requested.erase(path)
	_start_next()


## Sıradaki istenen bölümün yüklemesini başlatır.
func _start_next() -> void:
	if is_busy or _is_running():
		return
	for path: String in _requested:
		if _requested[path] and not _started.has(path):
			if ResourceLoader.load_threaded_request(path) == OK:
				_started[path] = true
				_running = path
			else:
				_requested.erase(path)
			return


func _guard_exit(deadline: int) -> void:
	while not _is_closed:
		if Time.get_ticks_msec() > deadline:
			OS.kill(OS.get_process_id())
			return
		OS.delay_msec(20)


func _input(_event: InputEvent) -> void:
	if is_busy:
		get_viewport().set_input_as_handled()


## Bölümü arka planda yüklemeye başlar; geçide varılınca hazır olur.
func preload_scene(path: String) -> void:
	if _requested.has(path):
		_requested[path] = true
		return
	if path.is_empty() or ResourceLoader.has_cached(path):
		return
	_requested[path] = true
	_start_next()


## Alp geçitten uzaklaştı: bölüm artık bellekte beklemez.
func forget_scene(path: String) -> void:
	if _requested.has(path):
		_requested[path] = false


func is_preloading(path: String) -> bool:
	return _requested.get(path, false)


## Ekranı karartır, sahneyi değiştirir, duraklatmayı kaldırır ve yeniden açar.
func change_scene(path: String) -> void:
	if is_busy:
		return
	is_busy = true
	_black.show()
	await _fade_to(1.0)
	await _switch(path)
	get_tree().paused = false
	await _fade_to(0.0)
	_black.hide()
	is_busy = false


## Kararmadan geçer: son kare yeni bölümün üstünde kalır ve `direction` yönünde silinir.
## Düşük efektte doğrudan kesilir.
func sweep_scene(path: String, direction: int) -> void:
	if is_busy:
		return
	is_busy = true
	await get_tree().process_frame # Geçide fizik sırasında girilir; bölüm o sırada silinmemeli
	var headless := DisplayServer.get_name() == "headless"
	var image := null if UI.is_calm() or headless else get_viewport().get_texture().get_image()
	var calm := image == null or image.is_empty() # Çizim yapılmayan (headless) oyunda da kesilir
	if not calm:
		_shot.texture = ImageTexture.create_from_image(image)
		_shot.material.set_shader_parameter(&"progress", 0.0)
		_shot.material.set_shader_parameter(&"direction", float(signi(direction) if direction != 0 else 1))
		_shot.show()
	await _switch(path)
	get_tree().paused = false
	if not calm:
		var tween := create_tween()
		tween.tween_method(func(value: float) -> void:
			_shot.material.set_shader_parameter(&"progress", value), 0.0, 1.0, sweep_duration) \
			.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
		await tween.finished
		_shot.hide()
		_shot.texture = null
	is_busy = false


## Aynı yeri gösteren iki bölüm arasında görünmeden geçer: son kare donar, altında yeni bölüm açılır, kare yavaşça erir.
func melt_scene(path: String, seconds: float) -> void:
	if is_busy:
		return
	is_busy = true
	await get_tree().process_frame
	var headless := DisplayServer.get_name() == "headless"
	var image := null if headless else get_viewport().get_texture().get_image()
	if image != null and not image.is_empty():
		_shot.texture = ImageTexture.create_from_image(image)
		_shot.modulate.a = 1.0
		var paint := _shot.material
		_shot.material = null
		_shot.show()
		await _switch(path)
		var tween := create_tween()
		tween.tween_interval(0.12) # Yeni bölümün ilk kareleri yerine otursun
		tween.tween_property(_shot, "modulate:a", 0.0, seconds)
		await tween.finished
		_shot.hide()
		_shot.texture = null
		_shot.modulate.a = 1.0
		_shot.material = paint
	else:
		await _switch(path)
	is_busy = false


func _switch(path: String) -> void:
	var packed: PackedScene = await _take(path)
	var error := get_tree().change_scene_to_packed(packed) if packed != null else ERR_CANT_OPEN
	packed = null
	if error == OK:
		await get_tree().scene_changed
		for other: String in _requested:
			_requested[other] = false # Yeni bölümün geçitleri gerekeni yeniden ister
	else:
		push_error("Sahne açılamadı: %s (%s)" % [path, error_string(error)])


## Bölümü verir. Önce süren yükleme beklenir: ana iş parçacığı ile arka plan aynı anda betik derlerse ikisi de kilitlenir.
## Takılan yükleme motorun derleyici kilidini de tutar: aynı oyunda hiçbir bölüm açılamaz, oyun yeniden başlatılır.
func _take(path: String) -> PackedScene:
	if _requested.has(path):
		_requested[path] = true
	if not await _wait_running():
		push_warning("Arka plan yüklemesi takıldı, oyun yeniden açılıyor: " + path)
		SaveManager.save_travel(path)
		relaunch.call()
		return null
	var is_started := _started.has(path)
	_requested.erase(path)
	_started.erase(path)
	if is_started:
		var loaded := ResourceLoader.load_threaded_get(path)
		if loaded is PackedScene:
			return loaded
	return load(path) as PackedScene


## Süren yükleme bitene kadar bekler; `stall_timeout` boyunca hiç ilerlemezse false döner.
func _wait_running() -> bool:
	var progress := []
	var last := -1.0
	var moved_at := Time.get_ticks_msec()
	while _is_running(progress):
		if progress[0] != last:
			last = progress[0]
			moved_at = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - moved_at >= int(stall_timeout * 1000.0):
			return false
		await get_tree().process_frame
	return true


func _is_running(progress: Array = []) -> bool:
	return not _running.is_empty() and ResourceLoader.load_threaded_get_status(_running, progress) == ResourceLoader.THREAD_LOAD_IN_PROGRESS


## Kayıt ve geçiş yazıldı: yeni oyun ana menüye uğramadan geçidin öbür yanından sürer.
func _relaunch() -> void:
	OS.create_process(OS.get_executable_path(), OS.get_cmdline_args())
	close_game()


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_black, "modulate:a", alpha, duration)
	await tween.finished
