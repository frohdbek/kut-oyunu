extends SceneTree
## Bütün sesleri üretip assets/audio/ altına WAV olarak yazar.
## Çalıştırma: godot --headless --path . -s res://tools/audio/build_audio.gd
## Yalnızca bazılarını üretmek için sona adlarını ekle: ... -- parry albasti
## Ardından --import çalıştır. Kaydedilmiş gerçek bir ses aynı adla üstüne konabilir.

const OUTPUT := "res://assets/audio/"
const GROUPS := {
	sfx = "res://tools/audio/sfx.gd",
	ambience = "res://tools/audio/ambience.gd",
	music = "res://tools/audio/music.gd",
}


func _initialize() -> void:
	quit.call_deferred() # Bir betik hata verse de araç askıda kalmasın.
	var wanted := OS.get_cmdline_user_args()
	for group: String in GROUPS:
		DirAccess.make_dir_recursive_absolute(OUTPUT + group)
		var source: RefCounted = load(GROUPS[group]).new()
		for id: String in source.PEAKS:
			if not wanted.is_empty() and id not in wanted:
				continue
			var synth: RefCounted = source.build(id)
			var error: Error = synth.save("%s%s/%s.wav" % [OUTPUT, group, id])
			if error != OK:
				push_error("%s yazılamadı: %s" % [id, error_string(error)])
			print("%s/%s: %.2f sn" % [group, id, float(synth.samples.size()) / synth.RATE])
