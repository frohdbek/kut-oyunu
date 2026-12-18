extends SceneTree
## Denetim dökümü: bütün bölümlerin düğümlerini ve data/ kaynaklarını JSON olarak qa/veri/ altına yazar. Hiçbir şeyi değiştirmez.
## Çalıştırma: godot --headless --path . -s res://tools/qa/dump_data.gd

const OUT := "res://qa/veri/"
const SKIP := ["script", "resource_local_to_scene", "resource_name", "resource_path", "resource_scene_unique_id"]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var scenes := {}
	for path in _files("res://scenes", "tscn"):
		var packed: PackedScene = load(path)
		if packed == null:
			printerr("YÜKLENEMEDİ ", path)
			continue
		var root := packed.instantiate()
		if root == null:
			printerr("KURULAMADI ", path)
			continue
		var list := []
		_walk(root, root, Transform2D.IDENTITY, 0, true, list)
		scenes[path] = list
		root.free()
	_write("sahneler.json", scenes)
	var data := {}
	for path in _files("res://data", "tres") + _files("res://scenes", "tres"):
		var res := load(path)
		if res == null:
			printerr("YÜKLENEMEDİ ", path)
			continue
		data[path] = _props(res, 0)
		data[path]["_sinif"] = _class(res)
	_write("veri.json", data)
	quit()


func _write(file_name: String, value: Variant) -> void:
	var file := FileAccess.open(OUT + file_name, FileAccess.WRITE)
	file.store_string(JSON.stringify(value, " "))


func _files(folder: String, ext: String) -> Array:
	var found := []
	for sub in DirAccess.get_directories_at(folder):
		found.append_array(_files(folder + "/" + sub, ext))
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() == ext:
			found.append(folder + "/" + file)
	return found


func _class(object: Object) -> String:
	var script: Script = object.get_script()
	if script == null:
		return object.get_class()
	return script.get_global_name() if script.get_global_name() != &"" else script.resource_path


func _walk(node: Node, root: Node, parent: Transform2D, z: int, seen: bool, list: Array) -> void:
	var at := parent
	var depth := z
	var shown := seen
	if node is Node2D:
		at = parent * (node as Node2D).transform
	if node is CanvasItem:
		depth = (z if node.z_as_relative else 0) + node.z_index
		shown = seen and node.visible
	var entry := {yol = str(root.get_path_to(node)), ad = str(node.name), sinif = _class(node), tur = node.get_class(),
		sahne = node.scene_file_path, x = at.origin.x, y = at.origin.y, z = depth, gorunur = shown,
		gruplar = node.get_groups().map(func(g: StringName) -> String: return str(g))}
	entry["deger"] = _props(node, 0)
	list.append(entry)
	for child in node.get_children():
		_walk(child, root, at, depth, shown, list)


func _props(object: Object, level: int) -> Dictionary:
	var out := {}
	for info in object.get_property_list():
		if not info.usage & PROPERTY_USAGE_STORAGE or info.name in SKIP or str(info.name).begins_with("metadata/"):
			continue
		var value: Variant = object.get(info.name)
		if not info.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			var base: Variant = ClassDB.class_get_property_default_value(object.get_class(), info.name)
			if typeof(base) == typeof(value) and base == value or value == null:
				continue
		out[str(info.name)] = _value(value, level + 1)
	return out


func _value(value: Variant, level: int) -> Variant:
	if value is Resource:
		if not value.resource_path.is_empty() and not value.resource_path.contains("::"):
			return value.resource_path
		return _props(value, level) if level < 5 else value.get_class()
	if value is Object:
		return "<%s>" % (value.name if value is Node else value.get_class())
	if value is Array:
		return value.map(func(item: Variant) -> Variant: return _value(item, level + 1))
	if value is Dictionary:
		var out := {}
		for key: Variant in value:
			out[str(_value(key, level + 1))] = _value(value[key], level + 1)
		return out
	if typeof(value) >= TYPE_PACKED_BYTE_ARRAY:
		return Array(value) if value.size() < 60 else "%d öğe" % value.size()
	if typeof(value) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_NIL]:
		return value
	return str(value)
