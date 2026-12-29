extends SceneTree
## Çeviri dosyası testi (assets/ceviri/en.po): oyundaki her sözün İngilizcesi var, anahtarlar oyundaki Türkçeyle bire bir,
## tuş ve sayı yerleri aynı, terimler ve ilk geçişteki sezdirmeler docs/ceviri_terimleri.md ile uyumlu.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_ceviri.gd

const PO := "res://assets/ceviri/en.po"
const TERMS := "res://docs/ceviri_terimleri.md"
const FOLDERS: Array[String] = ["res://scenes", "res://scripts", "res://data"]
## Çevrilmeyenler: iki dilde aynı duranlar ve betiğin kendi parçaları.
const SAME: Array[String] = ["LB / RB", "Türkçe", "Dil / Language:  ‹ %s ›", "Language / Dil:  ‹ %s ›", "  {inventory}: ", "{interact}", "Idle", "Yielded", "Müzik okunamadı: "]
const SKIPPED_KEYS := "path|flag|_id|script|name$|animation|bus|code|region|track|sound|music|^id$|_file|save"
## Türkçesinde kapalı duran yer İngilizcede açılmaz: kesenin kim olduğu ve silinen ad.
const SECRETS := {
	"Balta tek seferde inmemiş.": "\\b(he|his|khan)\\b",
	"Bu kayına bez bağlardık.": "\\b(he|his|khan)\\b",
	"Kesik bir kayın.": "\\b(he|his|khan)\\b",
	"Obanın kayını devrildi.": "\\b(he|his|khan)\\b",
	"Kesileni görmeden": "\\b(he|his|khan|birch)\\b",
	"Kutun koptu. Biri seni adınla": "\\b(kayın|birch)\\b",
	"Kayın Alp. Ben.": "\\bbirch\\b",
	"Altına sonradan bir ad kazılmış": "\\b(kayın|birch)\\b",
}

var _failures := 0
var _english: Dictionary[String, String] = {}


func _initialize() -> void:
	_read_po()
	_check("çeviri dosyası okundu (%d söz)" % _english.size(), _english.size() > 1000)
	_check_entries()
	_check_sources()
	_check_terms()
	for start: String in SECRETS:
		var pattern := RegEx.create_from_string("(?i)" + SECRETS[start])
		_check("kapalı kalıyor: %s" % start, pattern.search(_find(start)) == null and not _find(start).is_empty())
	var named := _english.values().filter(func(text: String) -> bool: return "kayın" in text.replace("Kayın Alp", ""))
	_check("kayın yalnız iki yerde bu adla geçer, öbürlerinde birch", named.size() == 2 and named.has(_find("Obanın kayını devrildi.")) and named.has(_find("Bu kayına bez bağlardık.")))
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _read_po() -> void:
	var pattern := RegEx.create_from_string("msgid (\".+\")\\r?\\nmsgstr (\".*\")")
	for found in pattern.search_all(FileAccess.get_file_as_string(PO)):
		var key: String = JSON.parse_string(found.get_string(1))
		_check_quiet("aynı söz iki kez yok: %s" % key, not key in _english)
		_english[key] = JSON.parse_string(found.get_string(2))


func _check_entries() -> void:
	var before := _failures
	var keys := RegEx.create_from_string("\\{\\w+\\}")
	var numbers := RegEx.create_from_string("%[ds%]")
	var short_form := RegEx.create_from_string("(?i)\\b\\w+n['’]t\\b|\\b(it|he|she|that|there|what|who)['’]s (a|an|the|not|been|gone)\\b|\\b(you|they|we)['’]re\\b|\\bI['’]m\\b")
	for key in _english:
		var text := _english[key]
		_check_quiet("boş değil: %s" % key, not text.is_empty())
		var here := _all(keys, key)
		var there := _all(keys, text)
		here.sort()
		there.sort()
		_check_quiet("tuşlar aynı: %s" % key, here == there)
		_check_quiet("sayı yerleri aynı sırada: %s" % key, _all(numbers, key) == _all(numbers, text))
		_check_quiet("satırlar aynı: %s" % key, key.count("\n") == text.count("\n"))
		_check_quiet("tırnak İngilizce: %s" % text, not "«" in text and text.count("“") == text.count("”"))
		_check_quiet("kısaltma yok: %s" % text, short_form.search(text) == null)
	_check("bütün sözlerin tuşları, sayıları, satırları tutuyor", before == _failures)


## Sahnelerde, betiklerde ve veride geçen her söz çeviride, çevirideki her söz de oyunda olmalı.
func _check_sources() -> void:
	var before := _failures
	var everything := ""
	var in_code := RegEx.create_from_string("(?<![&^\\w])\"((?:[^\"\\\\]|\\\\.)*)\"")
	var in_data := RegEx.create_from_string("(?m)^(\\w+) = (\"(?:[^\"\\\\]|\\\\.)*\"|PackedStringArray\\([\\s\\S]*?\\)\\n|\\{[\\s\\S]*?\\n\\})")
	var quoted := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	var skipped := RegEx.create_from_string("(?i)" + SKIPPED_KEYS)
	var turkish := RegEx.create_from_string("[çğıöşüÇĞİÖŞÜ]")
	var letters := RegEx.create_from_string("\\p{L}{2}")
	var plain := RegEx.create_from_string("^[\\w/.:%*-]+$")
	var comment := RegEx.create_from_string("(^|\\s)#.*$")
	for path in _files():
		var text := FileAccess.get_file_as_string(path).replace("\r\n", "\n")
		everything += text
		if path.ends_with(".gd"):
			for line in text.split("\n"):
				if "@export_" in line or "push_" in line or "@export var" in line and "enum" in line:
					continue
				line = comment.sub(line, "")
				for found in in_code.search_all(line):
					var word := found.get_string(1)
					if word.begins_with("res:") or word.begins_with("user:") or word.ends_with("&") or not " " in word and turkish.search(word) == null:
						continue
					_expect(word, path, letters)
		else:
			for found in in_data.search_all(text):
				var key := found.get_string(1)
				if skipped.search(key) != null and not key in ["description", "display_name", "boss_name"]:
					continue
				for piece in quoted.search_all(found.get_string(2)):
					var word := piece.get_string(1)
					if word.begins_with("res:") or word.begins_with("user:") or plain.search(word) != null and turkish.search(word) == null and word == word.to_lower():
						continue
					_expect(word, path, letters)
	everything = everything.c_unescape()
	for key in _english:
		_check_quiet("oyunda böyle bir söz var: %s" % key, key in everything)
	_check("oyundaki her sözün çevirisi var, fazlası yok", before == _failures)


func _expect(word: String, path: String, letters: RegEx) -> void:
	word = word.c_unescape()
	if letters.search(word) != null and not word in SAME:
		_check_quiet("çevirisi var (%s): %s" % [path.get_file(), word], word in _english)


func _check_terms() -> void:
	var before := _failures
	var terms := 0
	var glosses := 0
	for line in FileAccess.get_file_as_string(TERMS).replace("\r", "").split("\n"):
		if not line.begins_with("| ") or line.begins_with("| Türkçe") or line.begins_with("| Kelime"):
			continue
		var cells := line.trim_prefix("|").trim_suffix("|").split("|")
		for i in cells.size():
			cells[i] = cells[i].strip_edges()
		if cells.size() == 3:
			glosses += 1
			_check("ilk geçişte sezdirilir: %s" % cells[0], cells[2] in _find(cells[1]))
			continue
		terms += 1
		var forms := PackedStringArray()
		for form in cells[1].split(","):
			forms.append(form.strip_edges().replace("*", "\\p{L}*"))
		var pattern := RegEx.create_from_string("(^|[^\\p{L}])(%s)(?!\\p{L})" % "|".join(forms))
		var used := 0
		for key in _english:
			var low := _low(key)
			for left_out in cells[4].split(",", false):
				low = low.replace(left_out.strip_edges(), "#")
			if pattern.search(low) == null:
				continue
			used += 1
			var text := _english[key].to_lower()
			var is_kept := false
			for wanted in cells[3].split(","):
				is_kept = is_kept or wanted.strip_edges().to_lower() in text
			_check_quiet("terim [%s → %s]: %s → %s" % [cells[0], cells[2], key, _english[key]], is_kept)
		_check_quiet("terim oyunda geçiyor: %s" % cells[0], used > 0)
	_check("terimler her yerde aynı (%d terim, %d sezdirme)" % [terms, glosses], before == _failures and terms > 60 and glosses > 12)


func _find(start: String) -> String:
	for key in _english:
		if key.begins_with(start):
			return _english[key]
	return ""


static func _low(text: String) -> String:
	return text.replace("İ", "i").replace("I", "ı").to_lower()


static func _all(pattern: RegEx, text: String) -> Array:
	return pattern.search_all(text).map(func(found: RegExMatch) -> String: return found.get_string())


func _files() -> PackedStringArray:
	var found := PackedStringArray()
	var folders := FOLDERS.duplicate()
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		for sub in DirAccess.get_directories_at(folder):
			folders.append(folder + "/" + sub)
		for file in DirAccess.get_files_at(folder):
			if file.get_extension() in ["gd", "tscn", "tres"] and not file.ends_with("_frames.tres") and not file.ends_with("_eye.tres") and file != "test_level.tscn":
				found.append(folder + "/" + file)
	return found


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)


## Yalnızca tutmayanı yazar: binlerce söz tek tek dökülmez.
func _check_quiet(label: String, passed: bool) -> void:
	if not passed:
		_check(label, false)
