extends RefCounted
## Müzikler: kopuz, kam davulu, hömey. Hepsi re üstüne beş sesli bozkır dizisi (re fa sol la do).

const Synth := preload("res://tools/audio/synth.gd")
const PEAKS := {albasti = -12.0, albasti_ofke = -14.0, ana_menu = -10.0, yelbegen = -12.0, yelbegen_ofke = -14.0, tepegoz = -12.0, tepegoz_ofke = -15.0, bozkir = -16.0}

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
