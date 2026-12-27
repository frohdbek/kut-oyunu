extends Node
## Bölümler arasında yaşayan oyun durumu: Kut, düşen Kut ve son dinlenilen ağaç.

signal kut_changed(amount: int)
signal flag_set(flag: String)
signal difficulty_changed(health_ratio: float) ## Düşman canının yeni düzeyde eskisine oranı

enum Difficulty { EASY, NORMAL, HARD }
const RULES: Array[DifficultyData] = [preload("res://data/difficulty/kolay.tres"), preload("res://data/difficulty/orta.tres"), preload("res://data/difficulty/zor.tres")]

const PROGRESSION: ProgressionData = preload("res://data/progression.tres")
const START_LEVEL := "res://scenes/levels/giris/gun_batimi.tscn" ## Yeni oyunun başı: nöbetten önceki gün batımı
const GOZCU := "res://scenes/levels/giris/gozcu_sirti.tscn" ## O gece: girişin asıl bölümü
const SUNSET := "giris:gb" ## Bu oyun gün batımıyla başladı; ondan önceki yarım girişler Gözcü Sırtı'ndan sürer
const SLEPT := "giris:uyudu" ## Alp gözcü ateşinde uyudu: gün batımı bitti
const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn" ## Girişin ardı; eski kayıtlar da burada başlar
const GIRIS := "giris:basladi" ## Bu oyun giriş bölümüyle başladı
const GIRIS_DONE := "giris:bitti" ## Giriş bölümü geçildi ya da atlandı
const TIN_RELIC := "tin:" ## Alınan ata tılsımlarının kayıt öneki
const WEAPON := "weapon:" ## Bulunan silahların kayıt öneki
const ARMOR := "armor:" ## Bulunan zırhların kayıt öneki
const TALISMAN := "taki:" ## Bulunan takıların kayıt öneki
const SPELL := "kam:" ## Öğrenilen kam yeteneklerinin kayıt öneki
const POST := "kazik:" ## Bağlanan at kazıklarının kayıt öneki
const UNITY := "kut_birligi" ## Kut ile bedenin birliği açıldı (Erlik'in üçüncü formu)
const UNITY_SEEN := "kut_birligi_goruldu" ## Kut çekme sahnesi izlendi; sonrakiler kısa sürer
const ERLIK := "res://scenes/levels/tamu/tamu.tscn:erlik_han"
const SPIRIT_BLADE := "ruh_kilici" ## Kınsız kılıç ruha geçti (Tepegöz'ün ölümü)
const VITALITY := &"vitality" ## Can
const STRENGTH := &"strength" ## Güç
const ENDURANCE := &"endurance" ## Dayanıklılık
const ATTRIBUTES: Array[StringName] = [VITALITY, STRENGTH, ENDURANCE]

## Kaldırılan kutsal ağaçlar: kimlik → onun yerine uyanılacak [bölüm, ağaç]. Eski kayıtlar için.
const REMOVED_TREES := {
	"bayterek_kok": ["res://scenes/levels/yazi/ak_yazi.tscn", "ak_yazi"],
}

var kut := 0
var deaths := 0 ## Girişten sonraki ölümler (Tutanlar); eski kayıtlarda sıfırdan başlar
var death_floor := 0 ## Zorluk değişince sınırın inemeyeceği yer
var scar_floor := 0.0 ## Kalıcı yaranın ağırlığı, 0–1
var asena_word := "" ## Asena'nın dirilişten sonra söyleyeceği
var is_released := false ## Dördüncü son oynuyor: hiçbir şey kaydedilmez, kayıt yüklenince biter
var difficulty: int = Difficulty.HARD ## Zorluktan önceki kayıtlar Zor sayılır
## Özellik adı → satın alınan seviye sayısı.
var levels: Dictionary[StringName, int] = {}
var weapon_slots: Array[String] = ["", ""] ## İki eldeki silahlar; F aralarında geçer
var active_slot := 0 ## Kuşanılan yuva
var armor_id := "" ## Giyilen zırh; boşsa ilk zırh
var talisman_slots: Array[String] = ["", ""] ## Takılı takılar
const SPELL_SLOTS := 3
var spell_slots: Array[String] = ["", "", ""] ## Takılı kam yetenekleri
var resume_level := "" ## Doluysa oyun son ağaçtan değil bu bölümün başından sürer (kökün dibi); başka bölüme geçince silinir
var is_drum_waived := false ## Davul kuralından önceki kayıt: öğrendiği büyüleri davulsuz da yapar
var active_spell := 0 ## Seçili büyü yuvası
## Son dinlenilen ağaç. Boşsa oyuncu bölümün başlangıç noktasında doğar.
var checkpoint_level := ""
var checkpoint_tree := ""
## Ölünce düşen Kut. Miktar 0 ise yerde Kut yoktur.
var dropped_amount := 0
var dropped_level := ""
var dropped_position := Vector2.ZERO
## Dünyadaki kalıcı değişiklikler: açılan kapılar, ileride yenilen bosslar.
var flags: Dictionary[String, bool] = {}
## Tamgalı yarmak: boyun gömdüğü bakır para. Bezirgan yalnızca bunu alır; ölünce düşmez.
const COIN := "yarmak"
const COIN_LIMIT := 999

var goods: Dictionary[String, int] = {} ## Sarf eşyalarının sayısı
signal goods_changed ## Sayı ya da kemer değişti
const QUICK_SLOTS := 4
var quick_slots: Array[String] = ["", "", "", ""] ## Kemer: 1-2-3-4 ile kullanılan sarf eşyaları
var is_belt_unset := true ## Kemersiz eski kayıt: oyuncu eldekileri kendisi dizer
var are_slots_unset := false ## İki yuvasız eski kayıt: bulunan silah boş yuvaya bir kez dağıtılır
var weapon_levels: Dictionary[String, int] = {} ## Demircinin güçlendirdiği silahlar: kimlik → kademe
signal weapon_upgraded(id: String)
## Haritada açılan yerler: bölge kimliği → {parça numarası: true} (WorldMap).
var seen: Dictionary[String, Dictionary] = {}
## Bölge geçişinde taşınanlar. Yeni bölüm okuyunca boşalır, kayda yazılmaz.
var skip_boss_intros := false ## Testler için: boss girişleri hiç oynatılmaz (kayda geçmez)

var travel_exit := ""
var travel_health := 0.0
var travel_flasks := 0
var travel_post := "" ## Kazıklar arası yolculukta varılacak kazık
var travel_mounted := false ## Oyuncu bölge geçişine atlı girdi
var travel_speed := 0.0 ## Geçide giriş hızı; alp öbür yanda bu hızla, aynı yöne yürümeye devam eder


## Seçili zorluğun sayıları.
func rules() -> DifficultyData:
	return RULES[difficulty]


func set_difficulty(level: int) -> void:
	if level == difficulty:
		return
	var before := rules().enemy_health
	difficulty = clampi(level, 0, RULES.size() - 1)
	Tutanlar.on_difficulty_changed()
	difficulty_changed.emit(rules().enemy_health / before)


## Uyarı süresi: zorluk düştükçe uzar.
func warn_time(seconds: float) -> float:
	return seconds * rules().warning


func new_game(level: int = Difficulty.HARD) -> void:
	from_dict({})
	difficulty = level
	set_flag(GIRIS)
	set_flag(SUNSET)


func is_in_giris() -> bool:
	return has_flag(GIRIS) and not has_flag(GIRIS_DONE)


## Giriş bölümü biter: oyun Oba'nın başından sürer. Ödünç oklar ve geride kalan Kut orada kalır.
func leave_giris() -> void:
	set_flag(GIRIS)
	set_flag(GIRIS_DONE)
	set_flag(Horse.FLAG)
	set_checkpoint(OBA, "")
	dropped_amount = 0
	if not has_flag(WEAPON + "yay"):
		goods.erase("ok")
		goods_changed.emit()


func add_kut(amount: int) -> void:
	kut += amount
	kut_changed.emit(kut)


## Tüm Kut'u yere düşürür. Daha önce düşüp alınmamış Kut kaybolur.
func drop_kut(level: String, at: Vector2) -> void:
	dropped_amount = kut
	dropped_level = level
	dropped_position = at
	add_kut(-kut)


## Taşınan da yerde duran da gider.
func lose_kut() -> void:
	add_kut(-kut)
	dropped_amount = 0


func recover_kut() -> void:
	add_kut(dropped_amount)
	dropped_amount = 0


func level_up_cost() -> int:
	var total := 0
	for attribute in ATTRIBUTES:
		total += levels[attribute]
	return PROGRESSION.cost(total)


func try_level_up(attribute: StringName) -> bool:
	var cost := level_up_cost()
	if kut < cost:
		return false
	levels[attribute] += 1
	add_kut(-cost)
	return true


func set_checkpoint(level: String, tree_id: String) -> void:
	checkpoint_level = level
	checkpoint_tree = tree_id


## Oyuna devam edilecek bölüm. Hiç dinlenilmediyse ilk bölge.
func current_level() -> String:
	if not resume_level.is_empty() and ResourceLoader.exists(resume_level):
		return resume_level
	if ResourceLoader.exists(checkpoint_level):
		return checkpoint_level
	if not is_in_giris():
		return OBA
	return START_LEVEL if has_flag(SUNSET) and not has_flag(SLEPT) else GOZCU


func start_travel(exit_id: String, health: float, flasks: int, mounted := false) -> void:
	travel_exit = exit_id
	travel_health = health
	travel_flasks = flasks
	travel_mounted = mounted
	travel_speed = 0.0


func travel_to_dict() -> Dictionary:
	return {exit = travel_exit, post = travel_post, health = travel_health, flasks = travel_flasks, mounted = travel_mounted}


func travel_from_dict(data: Dictionary) -> void:
	start_travel(str(data.get("exit", "")), float(data.get("health", 0.0)), int(data.get("flasks", 0)), bool(data.get("mounted", false)))
	travel_post = str(data.get("post", ""))


## Kazıktan kazığa yolculuk: can ve kımız geldiği gibi kalır, alp hedef kazıkta atının yanında belirir.
## Kazıklar arası yolculuk atla yapılır: alp varılan kazığın yanında atının üstünde belirir.
func start_post_travel(post_id: String, health: float, flasks: int) -> void:
	start_travel("", health, flasks, true)
	travel_post = post_id


func set_flag(flag: String) -> void:
	var is_new := not flags.has(flag)
	flags[flag] = true
	if is_new:
		flag_set.emit(flag)


## Ruh kılıç taşıyor mu? Tepegöz'ü bu yetenekten önce yenmiş kayıtlarda da vardır.
func has_spirit_blade() -> bool:
	return has_flag(SPIRIT_BLADE) or has_flag(TALISMAN + "peri_yuzugu")


func clear_flag(flag: String) -> void:
	flags.erase(flag)


func has_flag(flag: String) -> bool:
	return flags.has(flag)


func weapon_level(id: String) -> int:
	return weapon_levels.get(id, 0)


func upgrade_weapon(id: String) -> void:
	weapon_levels[id] = weapon_level(id) + 1
	weapon_upgraded.emit(id)


func goods_count(id: String) -> int:
	return goods.get(id, 0)


## Sarf eşyası ekler; most sayıyı geçmez.
func add_goods(id: String, amount := 1, most := 99) -> void:
	goods[id] = mini(goods_count(id) + amount, most)
	goods_changed.emit()


## Eşyayı yuvaya koyar; oradaysa çıkarır, başka yuvadaysa taşır.
func toggle_quick(slot: int, id: String) -> void:
	var was := quick_slots.find(id)
	if was != -1:
		quick_slots[was] = quick_slots[slot] if was != slot else ""
	if was != slot:
		quick_slots[slot] = id
	goods_changed.emit()


## Kemerde yoksa ilk boş yuvaya koyar. Yer yoksa false.
func add_quick(id: String) -> bool:
	var free := quick_slots.find("")
	if id in quick_slots or free == -1:
		return false
	quick_slots[free] = id
	goods_changed.emit()
	return true


func take_goods(id: String) -> bool:
	if goods_count(id) <= 0:
		return false
	goods[id] -= 1
	goods_changed.emit()
	return true


func count_flags(prefix: String) -> int:
	return flags.keys().filter(func(flag: String) -> bool: return flag.begins_with(prefix)).size()


## Haritada parçaları açar.
func mark_seen(region_id: String, chunks: Array[int]) -> void:
	if not seen.has(region_id):
		seen[region_id] = {}
	for chunk in chunks:
		seen[region_id][chunk] = true


func _saved_seen() -> Dictionary:
	var saved := {}
	for id in seen:
		saved[id] = seen[id].keys()
	return saved


## Büyü davulla yapılır: davul bulunmadan öğrenilen büyü bekler.
func knows_drum() -> bool:
	return is_drum_waived or has_flag(SPELL + "davul")


func to_dict() -> Dictionary:
	return {
		"kut": kut,
		"difficulty": difficulty,
		"deaths": deaths,
		"death_floor": death_floor,
		"scar_floor": scar_floor,
		"asena_word": asena_word,
		"levels": levels.duplicate(),
		"weapon_slots": weapon_slots.duplicate(),
		"active_slot": active_slot,
		"armor": armor_id,
		"talisman_slots": talisman_slots.duplicate(),
		"spell_slots": spell_slots.duplicate(),
		"active_spell": active_spell,
		"drum_waived": is_drum_waived,
		"checkpoint_level": checkpoint_level,
		"checkpoint_tree": checkpoint_tree,
		"resume_level": resume_level,
		"dropped_amount": dropped_amount,
		"dropped_level": dropped_level,
		"dropped_x": dropped_position.x,
		"dropped_y": dropped_position.y,
		"flags": flags.keys(),
		"goods": goods.duplicate(),
		"quick_slots": quick_slots.duplicate(),
		"weapon_levels": weapon_levels.duplicate(),
		"seen": _saved_seen(),
	}


func from_dict(data: Dictionary) -> void:
	kut = int(data.get("kut", 0))
	difficulty = clampi(int(data.get("difficulty", Difficulty.HARD)), 0, RULES.size() - 1)
	deaths = maxi(int(data.get("deaths", 0)), 0)
	death_floor = int(data.get("death_floor", 0))
	scar_floor = float(data.get("scar_floor", 0.0))
	asena_word = str(data.get("asena_word", ""))
	travel_exit = ""
	travel_post = ""
	travel_mounted = false
	var saved_levels: Dictionary = data.get("levels", {})
	for attribute in ATTRIBUTES:
		levels[attribute] = int(saved_levels.get(String(attribute), 0))
	are_slots_unset = not data.has("weapon_slots")
	weapon_slots = ["", ""]
	var saved_slots: Array = data.get("weapon_slots", [data.get("weapon", ""), ""])
	for i in mini(saved_slots.size(), 2):
		weapon_slots[i] = str(saved_slots[i])
	active_slot = clampi(int(data.get("active_slot", 0)), 0, 1)
	armor_id = str(data.get("armor", ""))
	talisman_slots = ["", ""]
	var saved_talismans: Array = data.get("talisman_slots", [])
	for i in mini(saved_talismans.size(), 2):
		talisman_slots[i] = str(saved_talismans[i])
	spell_slots = ["", "", ""]
	var saved_spells: Array = data.get("spell_slots", [])
	for i in mini(saved_spells.size(), SPELL_SLOTS):
		spell_slots[i] = str(saved_spells[i])
	active_spell = clampi(int(data.get("active_spell", 0)), 0, SPELL_SLOTS - 1)
	checkpoint_level = str(data.get("checkpoint_level", ""))
	checkpoint_tree = str(data.get("checkpoint_tree", ""))
	resume_level = str(data.get("resume_level", ""))
	if REMOVED_TREES.has(checkpoint_tree):
		checkpoint_level = REMOVED_TREES[checkpoint_tree][0]
		checkpoint_tree = REMOVED_TREES[checkpoint_tree][1]
	dropped_amount = int(data.get("dropped_amount", 0))
	dropped_level = str(data.get("dropped_level", ""))
	flags.clear()
	weapon_levels.clear()
	var saved_levels_w: Dictionary = data.get("weapon_levels", {})
	for id in saved_levels_w:
		weapon_levels[str(id)] = int(saved_levels_w[id])
	seen.clear()
	var saved_seen: Dictionary = data.get("seen", {})
	for id in saved_seen:
		var chunks: Array[int] = []
		for chunk in saved_seen[id]:
			chunks.append(int(chunk)) # JSON sayıları ondalık okur
		mark_seen(str(id), chunks)
	goods.clear()
	var saved_goods: Dictionary = data.get("goods", {})
	for id in saved_goods:
		goods[str(id)] = int(saved_goods[id])
	is_belt_unset = not data.has("quick_slots")
	quick_slots = ["", "", "", ""]
	var saved_belt: Array = data.get("quick_slots", [])
	for i in mini(saved_belt.size(), QUICK_SLOTS):
		quick_slots[i] = str(saved_belt[i])
	goods_changed.emit()
	for flag in data.get("flags", []):
		set_flag(str(flag))
	if has_flag(UNITY) and not has_flag(ERLIK):
		set_flag(UNITY_SEEN)
		clear_flag(UNITY) # Birlik ancak Erlik yenilince kalıcıdır; savaş yarım kalmış
	is_drum_waived = bool(data.get("drum_waived", flags.keys().any(func(flag: String) -> bool: return flag.begins_with(SPELL))))
	if has_flag(WEAPON + "yay") and not goods.has("ok"):
		goods["ok"] = 16 # Eski kayıt: ok ağaçta doluyordu, sadak boş kalmasın
	dropped_position = Vector2(float(data.get("dropped_x", 0.0)), float(data.get("dropped_y", 0.0)))
	kut_changed.emit(kut)
