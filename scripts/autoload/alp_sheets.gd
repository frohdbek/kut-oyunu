extends Node
## Alp'in silah ve zırh çizimleri. Yalnızca istenenler bellekte durur (`keep`): iki yuvanın silahı giyilen zırhla ve
## az sonra gerekecek olan (Heybe'de seçili satır, yerdeki ödünç silah). Eksikler arka planda yüklenir, istenmeyenler
## bırakılır. Autoload olduğu için bölge geçişinde yeniden yüklenmezler.

var _held: Dictionary[String, SpriteFrames] = {}
var _loading: Dictionary[String, bool] = {} ## Yol → hâlâ isteniyor mu


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	for path: String in _loading.keys():
		if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_collect(path)


func _exit_tree() -> void:
	for path: String in _loading.keys():
		_collect(path)
	_held.clear()


## Bundan sonra yalnızca bu sayfalar tutulur.
func keep(paths: Array[String]) -> void:
	for path: String in _held.keys():
		if path not in paths:
			_held.erase(path)
	for path: String in _loading:
		_loading[path] = path in paths
	for path in paths:
		if _held.has(path) or _loading.has(path):
			continue
		if ResourceLoader.has_cached(path):
			_held[path] = load(path)
		elif ResourceLoader.load_threaded_request(path) == OK:
			_loading[path] = true


## Hazırsa sayfa, değilse null; beklemez.
func find(path: String) -> SpriteFrames:
	if _loading.has(path) and ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_collect(path)
	return _held.get(path)


## Sayfayı ne pahasına olursa olsun verir; yükleme sürüyorsa bitmesini bekler.
func take(path: String) -> SpriteFrames:
	if _loading.has(path):
		_collect(path)
	if not _held.has(path):
		_held[path] = load(path)
	return _held[path]


func held() -> Array[String]:
	return _held.keys()


func is_loading() -> bool:
	return not _loading.is_empty()


## Bitmemişse bekler. İstenmeyen yükleme de alınır: alınmayan sonuç bellekte kalırdı.
func _collect(path: String) -> void:
	var sheet := ResourceLoader.load_threaded_get(path) as SpriteFrames
	if _loading[path] and sheet != null:
		_held[path] = sheet
	_loading.erase(path)
