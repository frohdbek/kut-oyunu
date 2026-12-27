extends CanvasLayer
## Sahneler arasında geçiş. Geçiş sürerken tuşlar menülere ve dünyaya ulaşmaz.
## İki tür: kararma (`change_scene`; menüler, ölüm, kazık yolu) ve süpürme (`sweep_scene`; bölge geçitleri).
## Süpürmede ekran kararmaz: son kare donar, yeni bölüm hemen açılır, eski kare tozlu bir kenarla
## gidiş yönünde silinir. Bölüm önceden `preload_scene` ile arka planda yüklenmişse bekleme olmaz.

const SWEEP_SHADER := preload("res://scenes/ui/sweep.gdshader")

@export var duration := 0.35
@export var sweep_duration := 0.45
@export var load_timeout := 25.0 ## Arka plandaki yükleme bundan uzun sürerse bölüm baştan, doğrudan yüklenir, sn
@export var exit_timeout := 15.0 ## Kapanışta süren yükleme bu kadar beklenir; bitmezse oyun zorla kapanır, sn

var is_busy := false

var _is_closed := false ## Kapanışta süren yüklemeler bitti

var _black := ColorRect.new()
var _shot := TextureRect.new()
var _requested: Dictionary[String, bool] = {} ## Yol → hâlâ isteniyor mu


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
	if _requested.is_empty():
		return
	var guard := Thread.new()
	guard.start(_guard_exit.bind(Time.get_ticks_msec() + int(exit_timeout * 1000.0)))
	for path: String in _requested:
		ResourceLoader.load_threaded_get(path)
	_requested.clear()
	_is_closed = true
	guard.wait_to_finish()


## İstenmeyen yükleme bitince alınıp bırakılır; alınmayan sonuç bütün çizimleriyle bellekte kalırdı.
func _process(_delta: float) -> void:
	for path: String in _requested.keys():
		if not _requested[path] and ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			ResourceLoader.load_threaded_get(path)
			_requested.erase(path)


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
	if ResourceLoader.load_threaded_request(path) == OK:
		_requested[path] = true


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


## Önceden istenmişse arka plandaki yüklemeyi alır (bitmediyse `load_timeout` kadar bekler), yoksa hemen yükler.
func _take(path: String) -> PackedScene:
	if _requested.has(path):
		_requested[path] = true
		var deadline := Time.get_ticks_msec() + int(load_timeout * 1000.0)
		while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			if Time.get_ticks_msec() >= deadline:
				push_warning("Arka plan yüklemesi bitmedi, bölüm baştan yükleniyor: " + path)
				# Takılan yüklemeye dokunmaz: parçaları da önbellekten değil diskten okur
				return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE_DEEP) as PackedScene
			await get_tree().process_frame
		_requested.erase(path)
		var loaded := ResourceLoader.load_threaded_get(path)
		if loaded is PackedScene:
			return loaded
	return load(path) as PackedScene


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_black, "modulate:a", alpha, duration)
	await tween.finished
