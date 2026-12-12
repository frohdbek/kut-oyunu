extends SceneTree
## Paket denetimi: sahnelerin ve verilerin değerlerini dosyaya döker. Projede ve pakette çalıştırılıp
## çıktılar karşılaştırılır; fark, dışa aktarmanın bir değeri bozduğunu gösterir (tüccarın fiyatları böyle silinmişti).
## Projede: godot --headless --path . -s res://tools/export_check.gd -- proje.txt
## Pakette: cd build/KUT && KUT.exe --headless -s <proje>/tools/export_check.gd -- paket.txt
## Sonra: diff proje.txt paket.txt (yalnızca test_level farklı olmalı)

const ROOTS := ["res://scenes", "res://data"]


func files(folder: String) -> PackedStringArray:
	var found := PackedStringArray()
	for sub in ResourceLoader.list_directory(folder):
		if sub.ends_with("/"):
			found.append_array(files(folder + "/" + sub.trim_suffix("/")))
		elif sub.get_extension() in ["tscn", "tres"]:
			found.append(folder + "/" + sub)
	return found


## Değerin metni; dosyası olan kaynak yoluyla yazılır.
func s(v: Variant, d := 0) -> String:
	if v is Object:
		if v == null: return "null"
		if v is Resource and not v.resource_path.is_empty() and not v.resource_path.contains("::"): return "<%s>" % v.resource_path
		if v is Script or d > 4: return v.get_class()
		return "{" + props(v, d + 1) + "}"
	if v is Array:
		return "[" + ", ".join(v.map(func(x): return s(x, d + 1))) + "]"
	if v is Dictionary:
		var o := []
		for k in v: o.append(s(k, d + 1) + ":" + s(v[k], d + 1))
		return "(" + ", ".join(o) + ")"
	if typeof(v) >= TYPE_PACKED_BYTE_ARRAY:
		return "%d#%d#%s" % [typeof(v), v.size(), str(hash(v)) if v.size() > 12 else str(v)]
	return str(v)

func props(o: Object, d: int) -> String:
	var r := []
	for p in o.get_property_list():
		if p.usage & PROPERTY_USAGE_STORAGE and not p.name in ["resource_path", "resource_name", "resource_local_to_scene", "script", "resource_scene_unique_id"]:
			r.append(p.name + "=" + s(o.get(p.name), d))
	return "; ".join(r)

func _initialize() -> void:
	var paths := PackedStringArray()
	for folder in ROOTS:
		paths.append_array(files(folder))
	paths.sort()
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	for p in paths:
		var res := load(p)
		if res == null:
			f.store_line(p + " NULL"); continue
		if res is PackedScene:
			var st: SceneState = res.get_state()
			for i in st.get_node_count():
				for j in st.get_node_property_count(i):
					f.store_line("%s|%s|%s=%s" % [p, st.get_node_path(i), st.get_node_property_name(i, j), s(st.get_node_property_value(i, j))])
		else:
			f.store_line("%s|%s" % [p, props(res, 0)])
	quit()
