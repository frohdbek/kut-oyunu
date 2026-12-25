extends RefCounted
## Müzikler: kopuz, kam davulu, hömey. Hepsi re üstüne beş sesli bozkır dizisi (re fa sol la do).

const Synth := preload("res://tools/audio/synth.gd")
const PEAKS := {albasti = -12.0, albasti_ofke = -14.0, ana_menu = -10.0, yelbegen = -12.0, yelbegen_ofke = -14.0, tepegoz = -12.0, tepegoz_ofke = -15.0, bozkir = -16.0,
		kara_kus = -12.0, kara_kus_ofke = -14.0, erlik = -12.0, erlik_ofke = -14.0,
		gun_batimi = -15.0, gun_batimi_dortnal = -14.0, domuz = -12.0, domuz_ofke = -14.0}

const LOW_D := 73.42
const BAR := 16 ## Bir ölçüdeki adım (on altılık) sayısı
const BOSS_BARS := 32
const BOSS_STEP := 3640.0 / Synth.RATE ## ~132 vuruş/dk; tam örnek sayısı ki katmanlar kaymasın

## Ezgilerde her karakter bir adımdır, "." sus. Harfler dizinin basamakları, büyük harf bir oktav tiz.
const SCALE := {"d": 0, "f": 3, "g": 5, "a": 7, "c": 10, "D": 12, "F": 15, "G": 17, "A": 19, "C": 22}
const BOSS_A := ["d.dd.dd.f.dd.dd.", "d.dd.dd.g.f.d.c.", "d.dd.dd.f.dd.dd.", "a.a.g.g.f.g.d..."]
const BOSS_B := ["D.DD.cD.a.aa.ga.", "g.gg.ag.f.ff.gf.", "D.DD.cD.F.DD.cD.", "a.c.a.g.f.g.d..."]
const BOSS_C := ["d.......d.......", "f.......g...f...", "d.......d.......", "c.......a...g..."]
const GIANT_BARS := 24
const GIANT_STEP := 4410.0 / Synth.RATE ## Albastı'dan ağır: dev yürüyüşü
const GIANT_A := ["d..d..f.d..d..c.", "d..d..g.f...d...", "d..d..f.d..d..c.", "a...g...f..g.d.."]
const GIANT_B := ["D..D..c.a..a..g.", "a..a..g.f..f..g.", "D..F..D.c..D..a.", "g..a..g.f...d..."]
const GIANT_C := ["d...............", "....f...g.......", "d...............", "....c...a...g..."]
## Tepegöz: mağarada ağır adım, tek gözün ağır bakışı. Çobanın kavalı gibi yükselen tiz çizgi.
const CAVE_BARS := 24
const CAVE_STEP := 4800.0 / Synth.RATE
const CAVE_A := ["d...d...f..d....", "d...d...g..f..d.", "d...d...f..d....", "c...a...g..f..d."]
const CAVE_B := ["D...c...a..g....", "a...g...f..g..a.", "D...F...D..c....", "a...g...f..d...."]
const CAVE_C := ["d...............", "........f.......", "d...............", "........c...d..."]
## Kara Kuş: kanat çırpışı gibi üçerli davul, açık göğün tiz kopuzu.
const SKY_BARS := 32
const SKY_STEP := 3780.0 / Synth.RATE
const SKY_A := ["D..F..G...F..D..", "c..D..a...g.....", "D..F..A...G..F..", "G..F..D........."]
const SKY_B := ["A..A..G..F..G...", "F..F..D..c..D...", "a..c..D..F..G..A", "G..F..D..c..a..."]
const SKY_C := ["D...............", "....F.....G.....", "A...............", "....G.....D....."]
## Erlik: örse inen çekiç, iki kopuzun sürtüşen yarım sesi, en dipte hömey.
const FORGE_BARS := 32
const FORGE_STEP := 4200.0 / Synth.RATE
const FORGE_A := ["d.....d.f...d...", "d.....d.g...f...", "d.....d.f...d...", "c.....a.g.f.d..."]
const FORGE_B := ["D...D.c.a...g...", "a...a.g.f...d...", "D...F.D.c...a...", "g.a.g.f.d......."]
const FORGE_C := ["d...............", "........f...d...", "d...............", "........c......."]
## Gün batımı: ılık, açık kopuz; dörtnalda üstüne toynak davulu ve tiz ikinci kopuz biner.
const SUNSET_BARS := 24
const SUNSET_STEP := 3900.0 / Synth.RATE
const SUNSET_A := ["d...a...g...f...", "g...a.......f...", "d...a...D...c...", "a.......g...d..."]
const SUNSET_B := ["D...c...a...c...", "D...F...D...c...", "a...c...a...g...", "f...g...d......."]
const SUNSET_C := ["D..D..F.D..c..a.", "a..c..D.c..a..g.", "D..F..G.F..D..c.", "a..g..f.g..d...."]
## Yaban domuzu: kısa, burnundan soluyan bas; eşelenen toprak gibi kırık davul.
const BOAR_BARS := 16
const BOAR_STEP := 3780.0 / Synth.RATE
const BOAR_A := ["d..dd...f..dd...", "d..dd...g.f.d...", "d..dd...f..dd...", "c.a.g.f.g...d..."]
const BOAR_B := ["D..Dc...a..ag...", "a..ag...f.g.a...", "D..Dc...a..cD...", "c.a.g.f.d......."]
const MENU := [
	"d.....f...g.....", "a.....g...f.d...", "D.....c...a.....", "g...f.....d.....",
	"d.....f...a.....", "c.....a...g.f...", "g.....f...d.....", "f.........d.....",
]

## Bozkır: ağır, açık kopuz ezgisi; iki telli kopuzun alt teli hep ses verir (dem).
const STEPPE := [
	"d...f...g...a...", "a.......g.f.d...", "d...f...a...c...", "a...g.......d...",
	"D.......c...a...", "g...a...g.f.....", "f...g...a.g.f...", "d...............",
	"a...c...D...c...", "a...g...f...g...", "a.......g.f.d...", "f...d...........",
]


func build(id: String) -> Synth:
	var synth: Synth = call(id)
	synth.finish(PEAKS[id])
	return synth


## Boss müziğinin temeli: dörtnala davul, kopuz, alttan hömey.
func albasti() -> Synth:
	var s := Synth.new(BOSS_BARS * BAR * BOSS_STEP, true, 21)
	for bar in BOSS_BARS:
		var start := bar * BAR * BOSS_STEP
		var section := bar / 8
		var is_calm := section == 2
		var line: String = [BOSS_A, BOSS_B, BOSS_C, BOSS_B][section][bar % 4]
		_drums(s, start, "X.....x.X......." if is_calm else "X..xx.x.X..xx.xx", 1.0)
		if bar % 4 == 3:
			_drums(s, start + 12 * BOSS_STEP, "xxxx", 0.9)
		_kopuz(s, start, line, 0.55, 1.6 if is_calm else 0.5)
		s.pluck(start, LOW_D, 0.6, 1.6, 0.4, 0.997) # Pes tel her ölçünün başında boş çınlar.
	for phrase in 8:
		var length := 4 * BAR * BOSS_STEP
		s.voice(phrase * length, length, [LOW_D],
				[[[300.0, 380.0, 300.0], 4.0, 0.8], [[590.0, 590.0, 880.0, 660.0, 590.0], 16.0, 0.5]],
				0.28, 0.5, 0.5, 0.004, 0.05)
	s.squash(1.5)
	s.reverb(0.18, 1.4)
	return s


## Faz 2'de temelin üstüne binen katman: tiz hömey ıslığı, sık davul, çıngırak.
func albasti_ofke() -> Synth:
	var s := Synth.new(BOSS_BARS * BAR * BOSS_STEP, true, 22)
	# Islık, pes re'nin 8–12. doğuşkanlarında gezer; gerçek hömey ezgisi de böyle kurulur.
	var whistles := [[8, 9, 10, 9, 8], [12, 10, 9, 10, 8], [8, 10, 12, 12, 10], [12, 10, 9, 8, 8]]
	for phrase in 8:
		var length := 4 * BAR * BOSS_STEP
		var melody: Array[float] = []
		for harmonic: int in whistles[phrase % 4]:
			melody.append_array([harmonic * LOW_D, harmonic * LOW_D])
		s.voice(phrase * length, length, [LOW_D], [[melody, 30.0, 2.2], [[420.0], 3.0, 0.6]],
				0.5, 0.2, 0.3, 0.006, 0.05)
	for bar in BOSS_BARS:
		var start := bar * BAR * BOSS_STEP
		_drums(s, start, "x.xxx.xxx.xxx.xx", 0.55, 98.0, 0.09)
		for step: int in [4, 12]:
			s.rattle(start + step * BOSS_STEP, 0.8)
		# Kopuzda tek ses üstüne tarama.
		var root := LOW_D * 4.0 * pow(2.0, [0, 3, 0, -2][bar % 4] / 12.0)
		for step in range(0, BAR, 2):
			s.pluck(start + step * BOSS_STEP, root, 0.3 if step % 4 else 0.42, 0.3, 0.8, 0.985)
	s.squash(1.3)
	s.reverb(0.2, 1.4)
	return s


## Yelbegen: yürüyen devin ağır davulu, iki katlı pes hömey, altta kısık kopuz.
func yelbegen() -> Synth:
	var s := Synth.new(GIANT_BARS * BAR * GIANT_STEP, true, 31)
	for bar in GIANT_BARS:
		var start := bar * BAR * GIANT_STEP
		var section := bar / 8
		var is_calm := section == 1 and bar % 8 < 4
		var line: String = (GIANT_C if is_calm else GIANT_B if section == 2 else GIANT_A)[bar % 4]
		_drums(s, start, "X.......X......." if is_calm else "X.....x.X..x..x.", 1.0, 46.0, 0.26, GIANT_STEP)
		if bar % 8 == 7:
			_drums(s, start + 10 * GIANT_STEP, "xxxxxx", 0.9, 58.0, 0.18, GIANT_STEP)
		_kopuz(s, start, line, 0.5, 2.0 if is_calm else 0.8, GIANT_STEP)
		s.pluck(start, LOW_D * 0.5, 0.7, 2.4, 0.5, 0.998)
	for phrase in GIANT_BARS / 2:
		var length := 2 * BAR * GIANT_STEP
		var root: float = LOW_D * [1.0, 1.0, 0.891, 1.0][phrase % 4]
		s.voice(phrase * length, length, [root], [[[280.0, 420.0, 300.0], 3.5, 1.0], [[520.0, 700.0, 560.0], 12.0, 0.4]],
				0.34, 0.3, 0.5, 0.01, 0.07)
	s.squash(1.6)
	s.reverb(0.2, 1.6)
	return s


## Faz 2: ay yutulunca binen katman. Sıklaşan davul, kemik çıngırak, tiz ıslık.
func yelbegen_ofke() -> Synth:
	var s := Synth.new(GIANT_BARS * BAR * GIANT_STEP, true, 32)
	for bar in GIANT_BARS:
		var start := bar * BAR * GIANT_STEP
		_drums(s, start, "x.xx.xx.x.xx.xxx", 0.6, 88.0, 0.1, GIANT_STEP)
		for step: int in [4, 12, 14]:
			s.rattle(start + step * GIANT_STEP, 0.8)
		var root := LOW_D * 4.0 * pow(2.0, [0, -2, 3, 0][bar % 4] / 12.0)
		for step in range(0, BAR, 2):
			s.pluck(start + step * GIANT_STEP, root, 0.4 if step % 8 == 0 else 0.26, 0.35, 0.8, 0.986)
	for phrase in GIANT_BARS / 4:
		var length := 4 * BAR * GIANT_STEP
		var melody: Array[float] = []
		for harmonic: int in [[8, 8, 9, 10, 12, 10], [12, 10, 9, 8, 9, 8]][phrase % 2]:
			melody.append_array([harmonic * LOW_D, harmonic * LOW_D])
		s.voice(phrase * length, length, [LOW_D], [[melody, 30.0, 2.0], [[420.0], 3.0, 0.6]], 0.45, 0.3, 0.4, 0.006, 0.05)
	s.squash(1.3)
	s.reverb(0.2, 1.4)
	return s


func tepegoz() -> Synth:
	var s := Synth.new(CAVE_BARS * BAR * CAVE_STEP, true, 41)
	for bar in CAVE_BARS:
		var start := bar * BAR * CAVE_STEP
		var section := bar / 8
		var is_calm := section == 1 and bar % 8 < 4
		var line: String = (CAVE_C if is_calm else CAVE_B if section == 2 else CAVE_A)[bar % 4]
		_drums(s, start, "X.......X......." if is_calm else "X...X...X...x.x.", 1.0, 42.0, 0.3, CAVE_STEP)
		_kopuz(s, start, line, 0.5, 2.2 if is_calm else 1.0, CAVE_STEP)
		s.pluck(start, LOW_D * 0.5, 0.75, 2.8, 0.45, 0.998)
	for phrase in CAVE_BARS / 2:
		var length := 2 * BAR * CAVE_STEP
		var root: float = LOW_D * [1.0, 0.891, 1.0, 0.749][phrase % 4]
		s.voice(phrase * length, length, [root], [[[260.0, 380.0, 280.0], 3.5, 1.0], [[480.0, 640.0, 520.0], 12.0, 0.4]],
				0.36, 0.3, 0.5, 0.012, 0.08)
	s.squash(1.6)
	s.reverb(0.35, 2.2)
	return s


## Faz 2: kör dev. Kalp atışı gibi davul, kemik çıngırak, dinleyen tiz ıslık.
func tepegoz_ofke() -> Synth:
	var s := Synth.new(CAVE_BARS * BAR * CAVE_STEP, true, 42)
	for bar in CAVE_BARS:
		var start := bar * BAR * CAVE_STEP
		_drums(s, start, "X.x.....X.x.....", 0.7, 70.0, 0.14, CAVE_STEP)
		for step: int in [6, 14]:
			s.rattle(start + step * CAVE_STEP, 0.7)
	for phrase in CAVE_BARS / 4:
		var length := 4 * BAR * CAVE_STEP
		var melody: Array[float] = []
		for harmonic: int in [[12, 12, 10, 9, 8, 9], [8, 9, 10, 12, 14, 12]][phrase % 2]:
			melody.append_array([harmonic * LOW_D, harmonic * LOW_D])
		s.voice(phrase * length, length, [LOW_D], [[melody, 30.0, 2.0], [[400.0], 3.0, 0.5]], 0.4, 0.3, 0.4, 0.006, 0.05)
	s.squash(1.3)
	s.reverb(0.3, 1.8)
	return s


func kara_kus() -> Synth:
	var s := Synth.new(SKY_BARS * BAR * SKY_STEP, true, 51)
	for bar in SKY_BARS:
		var start := bar * BAR * SKY_STEP
		var section := bar / 8
		var is_calm := section == 2
		var line: String = [SKY_A, SKY_B, SKY_C, SKY_B][section][bar % 4]
		_drums(s, start, "X.....x........." if is_calm else "X..x..X..x..x.x.", 0.95, 64.0, 0.16, SKY_STEP)
		if bar % 8 == 7:
			_drums(s, start + 8 * SKY_STEP, "xxxxxxxx", 0.8, 84.0, 0.1, SKY_STEP)
		_kopuz(s, start, line, 0.5, 2.0 if is_calm else 0.8, SKY_STEP)
		s.pluck(start, LOW_D, 0.55, 2.0, 0.4, 0.997)
		s.pluck(start + 8 * SKY_STEP, LOW_D * 1.5, 0.35, 1.6, 0.4, 0.997)
		# Kanat: iki ölçüde bir yükselip alçalan yel
		if bar % 2 == 0:
			s.noise(start, BAR * SKY_STEP * 1.6, 380.0, 900.0, 3.0, 0.1, 0.7, 1.2)
	for phrase in SKY_BARS / 4:
		var length := 4 * BAR * SKY_STEP
		var melody: Array[float] = []
		for harmonic: int in [[8, 9, 12, 10, 9], [12, 16, 12, 10, 8]][phrase % 2]:
			melody.append_array([harmonic * LOW_D, harmonic * LOW_D])
		s.voice(phrase * length, length, [LOW_D], [[[320.0, 420.0, 320.0], 4.0, 0.7], [melody, 26.0, 0.8]], 0.26, 0.6, 0.6, 0.005, 0.05)
	s.squash(1.45)
	s.reverb(0.3, 2.2)
	return s


## Fırtına formu: dolu gibi davul, keskin yel, tiz çığlık çizgisi.
func kara_kus_ofke() -> Synth:
	var s := Synth.new(SKY_BARS * BAR * SKY_STEP, true, 52)
	for bar in SKY_BARS:
		var start := bar * BAR * SKY_STEP
		_drums(s, start, "xxxxxxxxxxxxXxxx", 0.5, 104.0, 0.08, SKY_STEP)
		for step: int in [3, 9, 12]:
			s.rattle(start + step * SKY_STEP, 0.7)
		var root := LOW_D * 8.0 * pow(2.0, [0, 3, 5, -2][bar % 4] / 12.0)
		for step in range(0, BAR, 3):
			s.pluck(start + step * SKY_STEP, root, 0.34, 0.35, 0.85, 0.985)
		if bar % 4 == 2:
			s.noise(start, BAR * SKY_STEP * 1.9, 700.0, 2100.0, 5.0, 0.16, 0.9, 1.4)
	for phrase in SKY_BARS / 4:
		var length := 4 * BAR * SKY_STEP
		var melody: Array[float] = []
		for harmonic: int in [[12, 14, 16, 14, 12, 10], [16, 14, 12, 14, 16, 18]][phrase % 2]:
			melody.append_array([harmonic * LOW_D, harmonic * LOW_D])
		s.voice(phrase * length, length, [LOW_D], [[melody, 32.0, 2.1], [[440.0], 3.0, 0.5]], 0.42, 0.3, 0.4, 0.006, 0.05)
	s.squash(1.3)
	s.reverb(0.28, 2.0)
	return s


func erlik() -> Synth:
	var s := Synth.new(FORGE_BARS * BAR * FORGE_STEP, true, 61)
	for bar in FORGE_BARS:
		var start := bar * BAR * FORGE_STEP
		var section := bar / 8
		var is_calm := section == 2 and bar % 8 < 4
		var line: String = (FORGE_C if is_calm else FORGE_B if section % 2 == 1 else FORGE_A)[bar % 4]
		_drums(s, start, "X.......X......." if is_calm else "X..x..X.X..x.xx.", 1.0, 40.0, 0.32, FORGE_STEP)
		if not is_calm:
			_anvil(s, start + 4 * FORGE_STEP, 0.16)
			_anvil(s, start + 12 * FORGE_STEP, 0.22)
		_kopuz(s, start, line, 0.5, 2.2 if is_calm else 0.9, FORGE_STEP)
		s.pluck(start, LOW_D * 0.5, 0.8, 3.0, 0.5, 0.998)
		if bar % 4 == 3:
			s.pluck(start + 8 * FORGE_STEP, LOW_D * 0.5 * pow(2.0, 1.0 / 12.0), 0.5, 1.6, 0.5, 0.998)
	for phrase in FORGE_BARS / 2:
		var length := 2 * BAR * FORGE_STEP
		var root: float = LOW_D * [1.0, 1.0, 1.059, 0.891][phrase % 4]
		s.voice(phrase * length, length, [root * 0.5], [[[240.0, 360.0, 260.0], 3.5, 1.0], [[460.0, 600.0, 500.0], 12.0, 0.5]],
				0.4, 0.4, 0.6, 0.012, 0.08)
	s.squash(1.6)
	s.reverb(0.35, 2.4)
	return s


## Formlar ilerleyince: sıklaşan çekiç, zincir şıkırtısı, yükselen tiz hömey.
func erlik_ofke() -> Synth:
	var s := Synth.new(FORGE_BARS * BAR * FORGE_STEP, true, 62)
	for bar in FORGE_BARS:
		var start := bar * BAR * FORGE_STEP
		_drums(s, start, "x.xxx.x.x.xxx.xx", 0.6, 76.0, 0.11, FORGE_STEP)
		for step: int in [0, 6, 8, 14]:
			_anvil(s, start + step * FORGE_STEP, 0.12)
		for step: int in [2, 10]:
			s.rattle(start + step * FORGE_STEP, 0.9)
		var root := LOW_D * 4.0 * pow(2.0, [0, 1, 3, 1][bar % 4] / 12.0)
		for step in range(0, BAR, 2):
			s.pluck(start + step * FORGE_STEP, root, 0.4 if step % 8 == 0 else 0.24, 0.35, 0.8, 0.986)
	for phrase in FORGE_BARS / 4:
		var length := 4 * BAR * FORGE_STEP
		var melody: Array[float] = []
		for harmonic: int in [[8, 9, 10, 12, 10, 9], [12, 14, 16, 14, 12, 10]][phrase % 2]:
			melody.append_array([harmonic * LOW_D, harmonic * LOW_D])
		s.voice(phrase * length, length, [LOW_D], [[melody, 30.0, 2.1], [[400.0], 3.0, 0.6]], 0.45, 0.3, 0.4, 0.008, 0.06)
	s.squash(1.35)
	s.reverb(0.3, 2.0)
	return s


## Örse inen çekiç: tam sayı olmayan katlarıyla demir.
func _anvil(s: Synth, at: float, level: float) -> void:
	s.tone(at, 0.5, 880.0, 872.0, level, 0.002, 0.28, [[1.0, 1.0], [2.76, 0.6], [5.4, 0.35], [8.9, 0.15]])


## Ana menü: seyrek kopuz, uzun hömey, uzak davul.
func ana_menu() -> Synth:
	var step := 0.3
	var s := Synth.new(MENU.size() * BAR * step, true, 23)
	for bar in MENU.size():
		var start := bar * BAR * step
		for i in BAR:
			var letter: String = MENU[bar][i]
			if letter != ".":
				var at := start + i * step + s.rng.randf() * 0.02
				s.pluck(at, LOW_D * 2.0 * pow(2.0, SCALE[letter] / 12.0), 0.6, 3.0, 0.4, 0.998)
		s.pluck(start, LOW_D, 0.6, 4.0, 0.35, 0.998)
		if bar % 2 == 0:
			s.drum(start, 0.35, 48.0, 0.5)
			s.drum(start + 2 * step, 0.2, 48.0, 0.5)
	for phrase in MENU.size() / 2:
		var length := 2 * BAR * step
		var melody: Array[float] = []
		for harmonic: int in [8, 9, 10, 12, 10, 9, 8]:
			melody.append(harmonic * LOW_D)
		s.voice(phrase * length, length, [LOW_D], [[[300.0, 360.0, 300.0], 4.0, 0.7], [melody, 22.0, 0.9]],
				0.22, 2.0, 2.0, 0.004, 0.04)
	s.reverb(0.5, 2.4)
	return s



## Bozkır geçitleri: sakin kopuz, dem teli, uzak ve seyrek hömey; davul yok denecek kadar az.
func bozkir() -> Synth:
	var step := 0.34
	var s := Synth.new(STEPPE.size() * BAR * step, true, 31)
	for bar in STEPPE.size():
		var start := bar * BAR * step
		for i in BAR:
			var letter: String = STEPPE[bar][i]
			if letter != ".":
				var at := start + i * step + s.rng.randf() * 0.025
				var pitch := LOW_D * 2.0 * pow(2.0, SCALE[letter] / 12.0)
				s.pluck(at, pitch, 0.55, 2.6, 0.38, 0.997)
				# Kopuzcunun tırnağı: notadan hemen önce hafif bir süsleme
				if i % 8 == 0 and s.rng.randf() < 0.4:
					s.pluck(at - 0.07, pitch * pow(2.0, 2.0 / 12.0), 0.22, 0.4, 0.3, 0.99)
		# Dem: alt tel ve beşlisi ölçünün başında ve ortasında
		s.pluck(start, LOW_D, 0.42, 4.0, 0.3, 0.998)
		s.pluck(start + 8 * step, LOW_D * 1.5, 0.26, 3.0, 0.3, 0.998)
		if bar % 4 == 0:
			s.drum(start, 0.12, 46.0, 0.6)
	# Uzaktan gelen hömey, yalnızca ikinci yarıda
	var half := STEPPE.size() / 2 * BAR * step
	var melody: Array[float] = []
	for harmonic: int in [8, 9, 10, 9, 8, 6, 8]:
		melody.append(harmonic * LOW_D)
	s.voice(half, half, [LOW_D], [[[300.0, 340.0, 300.0], 4.0, 0.6], [melody, 24.0, 0.7]],
			0.12, 3.0, 3.0, 0.004, 0.04)
	s.reverb(0.55, 2.8)
	return s


func gun_batimi() -> Synth:
	var length := BAR * SUNSET_STEP
	var s := Synth.new(SUNSET_BARS * length, true, 61)
	for bar in SUNSET_BARS:
		var start := bar * length
		_kopuz(s, start, (SUNSET_B if bar / 4 % 3 == 2 else SUNSET_A)[bar % 4], 0.5, 2.4, SUNSET_STEP)
		s.pluck(start, LOW_D, 0.42, 3.6, 0.3, 0.998)
		s.pluck(start + 8 * SUNSET_STEP, LOW_D * 1.5, 0.26, 2.6, 0.3, 0.998)
	for half in 2: # Ilık hömey: uzaktan, ikinci sekizliklerde
		s.voice((half * 12 + 6) * length, 6 * length, [LOW_D], [[[300.0, 340.0, 300.0], 4.0, 0.6], [[590.0, 660.0, 880.0, 660.0], 20.0, 0.6]], 0.13, 2.0, 2.0, 0.004, 0.04)
	s.reverb(0.5, 2.6)
	return s


func gun_batimi_dortnal() -> Synth:
	var length := BAR * SUNSET_STEP
	var s := Synth.new(SUNSET_BARS * length, true, 62)
	for bar in SUNSET_BARS:
		var start := bar * length
		_drums(s, start, "X.xxX.xxX.xxX.xx", 0.75, 62.0, 0.15, SUNSET_STEP)
		if bar % 4 == 3:
			_drums(s, start + 8 * SUNSET_STEP, "..x.x.xx", 0.7, 78.0, 0.1, SUNSET_STEP)
		if bar % 12 >= 4:
			_kopuz(s, start, (SUNSET_B if bar % 12 < 8 else SUNSET_C)[bar % 4], 0.42, 0.9, SUNSET_STEP)
			for i in BAR:
				if i % 4 != 1:
					s.pluck(start + i * SUNSET_STEP, LOW_D * 2.0, 0.16, 0.25, 0.6, 0.985)
	s.reverb(0.25, 1.6)
	return s


func domuz() -> Synth:
	var length := BAR * BOAR_STEP
	var s := Synth.new(BOAR_BARS * length, true, 63)
	for bar in BOAR_BARS:
		var start := bar * length
		_drums(s, start, "X..xX...X..xX.x.", 1.0, 54.0, 0.2, BOAR_STEP)
		_kopuz(s, start, (BOAR_B if bar / 4 % 2 else BOAR_A)[bar % 4], 0.5, 0.55, BOAR_STEP)
		s.pluck(start, LOW_D, 0.6, 1.4, 0.4, 0.996)
	for phrase in 4:
		s.voice(phrase * 4 * length, 4 * length, [LOW_D, LOW_D * 0.97, LOW_D], [[[260.0, 340.0, 280.0], 3.0, 0.9]], 0.3, 0.4, 0.4, 0.02, 0.12)
	s.squash(1.5)
	s.reverb(0.18, 1.3)
	return s


func domuz_ofke() -> Synth:
	var length := BAR * BOAR_STEP
	var s := Synth.new(BOAR_BARS * length, true, 64)
	for bar in BOAR_BARS:
		var start := bar * length
		_drums(s, start, "x.xxx.xxx.xxx.xx", 0.7, 92.0, 0.09, BOAR_STEP)
		for i in BAR:
			if i % 3 == 0:
				s.pluck(start + i * BOAR_STEP, LOW_D * 2.0 * pow(2.0, (12.0 if bar % 4 < 2 else 10.0) / 12.0), 0.34, 0.3, 0.7, 0.988)
	s.reverb(0.2, 1.2)
	return s


func _drums(s: Synth, start: float, pattern: String, level: float, frequency := 58.0, decay := 0.18, step := BOSS_STEP) -> void:
	for i in pattern.length():
		match pattern[i]:
			"X":
				s.drum(start + i * step, level, frequency, decay)
			"x":
				s.drum(start + i * step, level * 0.5, frequency * 1.35, decay)


func _kopuz(s: Synth, start: float, line: String, level: float, length: float, step := BOSS_STEP) -> void:
	for i in line.length():
		if line[i] != ".":
			var accent := 1.0 if i % 8 == 0 else 0.75
			s.pluck(start + i * step, LOW_D * 2.0 * pow(2.0, SCALE[line[i]] / 12.0),
					level * accent, length, 0.65, 0.993)
