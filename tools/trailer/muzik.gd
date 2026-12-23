extends SceneTree
## Tanıtım müziği: sahnelerin yerleri build/tanitim/zaman.json içinden okunur (kurgu.js zaman), parça onlara göre yazılır.
## Çalıştırma: godot --headless --path . -s res://tools/trailer/muzik.gd -- <davul|kopuz_sol|kopuz_sag|hava>
## Çıktı build/tanitim/muzik_<kanal>.wav; kurgu.js kanalları sağa sola yayıp karıştırır.
## 120 vuruş/dk; oba sahnesinden sonra her bölge bir ölçünün (2 sn) başında başlar.

const Synth := preload("res://tools/audio/synth.gd")
const D := 73.42
const STEP := 0.125
const BAR := 2.0
const SCALE := {"d": 0, "f": 3, "g": 5, "a": 7, "c": 10, "D": 12, "F": 15, "G": 17, "A": 19, "C": 22}

## Bölgelerin ezgisi: ölçü başına 16 adım. İki kopuz da bunu çalar, sağdaki bir oktav pes ve daha seyrek.
const TUNES := {
	oba = ["d...d..f....d...", "d.dd.dd.f.dd.dd.", "g...f...d.......", "d.dd.dd.g.f.d.c."],
	at_gece = ["d..ad.a.D..cD...", "D..cF.D.c..ag.a."],
	orman = ["d.......f...g...", "D..D..c.a..a..g.", "a..g..f.g..f..d."],
	dag = ["d...a...g...f...", "D..c..a.g..f..d."],
	at_sabah = ["f..ac.a.D..cD...", "F..DF.G.F..Dc.D.", "F...D...c...a..."],
	karakus = ["D.DF.DG.F.DF.D.c", "A.AG.FG.F.FD.cD.", "D.FG.AC."],
}
const DRUMS := { ## X kalın, x ince, o çok pes
	oba = ["o.......X.......", "X..xx.x.X..xx.xx", "........X...X.xx", "X..xx.x.X.xxX.xx"],
	at_gece = ["X.xxX.xxX.xxX.xx", "X.xxX.xxX.xxXxXx"],
	orman = ["o.......o...X.x.", "X..x..x.X..x..x.", "X..x..x.X..xXxXx"],
	dag = ["o.......X...x.x.", "X..xX..xX..xXxXx"],
	at_sabah = ["X.xxX.xxX.xxX.xx", "X.xxX.xxX.xxXxXx", "o.......X...x.xx"],
	karakus = ["X.xxX.xxXxxxX.xx", "XxxxXxxxXxxxX.xx", "XxxxXXXX"],
}

var at: Dictionary
var end := 0.0
var s: RefCounted


func _initialize() -> void:
	quit.call_deferred()
	var channel: String = OS.get_cmdline_user_args()[0]
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://build/tanitim/zaman.json"))
	at = plan.at
	end = plan.end
	s = Synth.new(end, false, {davul = 5, kopuz_sol = 11, kopuz_sag = 29, hava = 3}[channel])
	match channel:
		"davul": _davul(plan.cuts)
		"kopuz_sol": _kopuz(1.0, 0.0)
		"kopuz_sag": _kopuz(0.5, 0.012)
		"hava": _hava()
	s.finish(-3.0)
	s.save("res://build/tanitim/muzik_%s.wav" % channel)
	print("%s %.2f" % [channel, end])


func _boom(time: float, level: float) -> void:
	s.drum(time, level, 34.0, 0.75)
	s.drum(time, level * 0.6, 58.0, 0.25)
	s.noise(time, 0.6, 240.0, 60.0, 0.8, level * 0.35, 0.002, 0.2)


func _davul(cuts: Array) -> void:
	# Hikâye: davul yalnızca olayda
	for id: String in ["on1", "on2", "on3"]: # Açılışın üç vuruşu
		_boom(at[id], 1.1)
		for i in 4:
			s.drum(at[id] + 0.5 + i * STEP, 0.35 + 0.12 * i, 72.0, 0.12)
	_boom(at.agac + 0.1, 0.8)
	_boom(at.agac + 2.9, 0.9) # Ağaç yere iner
	_boom(at.dusus + 0.68, 1.0) # Kut kopar
	for i in 2: # Kalp atışı Asena'dan Oba'ya yaklaşır
		s.drum(at.oba - 2.0 + i, 0.22 + 0.05 * i, 44.0, 0.2)
		s.drum(at.oba - 1.75 + i, 0.14 + 0.04 * i, 44.0, 0.2)
	for region: String in DRUMS:
		var bars: Array = DRUMS[region]
		_boom(at[region], 1.0)
		for bar in bars.size():
			for i in bars[bar].length():
				var time: float = at[region] + bar * BAR + i * STEP
				match bars[bar][i]:
					"X":
						s.drum(time, 0.8, 56.0, 0.2)
					"x":
						s.drum(time, 0.38, 80.0, 0.12)
					"o":
						s.drum(time, 0.7, 40.0, 0.4)
			if region in ["at_gece", "at_sabah", "karakus"] and bar < (2 if region == "at_sabah" else 9):
				for beat in 4:
					s.rattle(at[region] + bar * BAR + beat * 0.5 + 0.25, 0.4)
	for cut: Dictionary in cuts: # Her kesme bir vuruşa iner
		if cut.id != null and cut.start > at.oba and cut.start < at.tamu and not DRUMS.has(cut.id):
			s.drum(cut.start, 0.75, 46.0, 0.35)
	_boom(at.karakus3, 1.0)
	# Tamu: boşlukta kalp, sonra her mangalda örs
	_boom(at.tamu, 0.9)
	for i in 5:
		s.drum(at.tamu + i * 1.0 + 0.5, 0.3, 40.0, 0.25)
		s.drum(at.tamu + i * 1.0 + 0.72, 0.18, 40.0, 0.25)
	for i in 6:
		_anvil(at.otag + i * 0.5, 0.05 + 0.022 * i)
	for i in 8:
		s.drum(at.erlik - 1.0 + i * STEP, 0.12 + 0.07 * i, 70.0, 0.1)
	# Erlik
	_boom(at.erlik, 1.25)
	for i in 3:
		s.drum(at.erlik + 1.0 + i * 0.5, 0.7, 38.0, 0.4)
		_anvil(at.erlik + 1.0 + i * 0.5, 0.2)
	_boom(at.erlik + 2.0, 0.8)
	_boom(at.logo + 0.4, 1.1)
	s.drum(at.logo + 2.4, 0.3, 44.0, 0.4)
	s.drum(at.logo + 2.65, 0.2, 44.0, 0.4)
	s.squash(1.5)
	s.reverb(0.22, 1.7)


func _anvil(time: float, level: float) -> void:
	s.tone(time, 0.7, 880.0, 872.0, level, 0.002, 0.3, [[1.0, 1.0], [2.76, 0.6], [5.4, 0.35], [8.9, 0.15]])


func _note(letter: String) -> float:
	return D * 2.0 * pow(2.0, SCALE[letter] / 12.0)


## `octave` 1 ezgi kopuzu, 0.5 dem kopuzu; `late` iki çalgıcının arası.
func _kopuz(octave: float, late: float) -> void:
	var is_lead := octave == 1.0
	for i in 24: # Açılış: dörtnala tek tel
		s.pluck(at.on1 + i * STEP + late, _note("dddfdddgddfgaagfDDcDFDcD"[i]) * octave, 0.6 if i % 4 == 0 else 0.45, 0.6, 0.7, 0.992)
	# Ağaç: tek tel, uzak
	for note: Array in ([[1.1, "d"], [1.85, "f"], [2.5, "g"]] if is_lead else [[1.1, "d"], [3.4, "d"]]):
		s.pluck(at.agac + note[0] - 0.5, _note(note[1]) * octave, 0.5, 4.0, 0.35, 0.998)
	# Kopuş ve Asena: ezgi doğar
	for note: Array in ([[1.0, "D"], [1.75, "c"], [2.5, "D"], [3.0, "F"], [3.5, "D"], [4.0, "c"], [4.5, "a"]] if is_lead
			else [[0.68, "d"], [2.5, "f"], [4.0, "g"]]):
		s.pluck(at.dusus + note[0], _note(note[1]) * octave, 0.5, 3.0, 0.4, 0.998)
	for region: String in TUNES:
		var bars: Array = TUNES[region]
		var is_wide := region in ["at_gece", "at_sabah"]
		for bar in bars.size():
			var start: float = at[region] + bar * BAR
			var line: String = bars[bar]
			var is_sparse := line.count(".") >= 12
			for i in bars[bar].length():
				if line[i] == "." or (not is_lead and i % 2 == 1):
					continue
				var accent := 1.0 if i % 8 == 0 else 0.78
				s.pluck(start + i * STEP + late + s.rng.randf() * 0.006, _note(line[i]) * octave, 0.55 * accent,
						2.4 if is_sparse else 1.2 if is_wide else 0.7, 0.45 if is_sparse else 0.68, 0.997 if is_sparse or is_wide else 0.993)
			s.pluck(start, D, 0.55, 2.0, 0.4, 0.997)
			if not is_lead and not is_sparse: # Dem: dörtnala alt tel
				for beat in line.length() / 2:
					s.pluck(start + beat * 0.25 + late, D * (1.5 if beat % 4 == 3 else 1.0), 0.34, 0.5, 0.6, 0.99)
	# Tamu: pes, yarım sesle sürtüşen iki tel
	for i in 3:
		s.pluck(at.tamu + i * BAR + late, D * 0.5 * (pow(2.0, 1.0 / 12.0) if i == 1 else 1.0), 0.8, 2.6, 0.45, 0.998)
	for i in 5:
		var letter: String = ["d", "d", "f", "d", "c"][i]
		s.pluck(at.erlik + i * 0.5 + late, _note(letter) * 0.5, 0.85, 1.4, 0.7, 0.996)
	# Logo: ilk ezginin dönüşü
	s.pluck(at.logo + 0.4, D, 0.7, 4.5, 0.4, 0.998)
	for note: Array in ([[0.4, "D"], [1.15, "c"], [1.65, "a"], [2.4, "g"], [2.9, "f"], [3.4, "d"]] if is_lead else [[0.4, "d"], [2.4, "f"], [3.4, "d"]]):
		s.pluck(at.logo + note[0] + late, _note(note[1]) * octave, 0.55, 4.0, 0.4, 0.998)
	s.squash(1.15)
	s.reverb(0.4, 2.4)


## Hömey: pes ses, üstünde doğuşkanlarda gezen ıslık.
func _homey(from: float, to: float, root: float, harmonics: Array, level: float, whistle := 1.0, attack := 0.6, release := 0.6) -> void:
	var melody: Array[float] = []
	for harmonic: int in harmonics:
		melody.append_array([harmonic * root, harmonic * root])
	s.voice(from, to - from, [root], [[[300.0, 400.0, 310.0], 4.0, 0.8], [melody, 26.0, whistle]], level, attack, release, 0.005, 0.05)


## Bir sonraki bölgeye doğru yükselen yel
func _swell(to: float, duration: float, level: float) -> void:
	s.noise(to - duration, duration, 260.0, 2600.0, 1.6, level, duration * 0.96, 0.05)


func _hava() -> void:
	_homey(at.on1, at.agac, D * 1.059, [9, 12, 16], 0.42, 1.2, 0.05, 0.15)
	_swell(at.agac, 1.4, 0.18)
	s.noise(at.agac, at.oba - at.agac, 320.0, 420.0, 1.2, 0.05, 0.5, 30.0)
	_homey(at.agac + 0.6, at.dusus + 0.5, D, [8, 9, 8], 0.2, 0.35, 1.2, 0.5)
	_swell(at.dusus + 0.68, 0.6, 0.14)
	_homey(at.dusus + 0.68, at.oba, D, [12, 10, 12, 9], 0.26, 1.3, 0.4, 0.6)
	_swell(at.parry, 1.0, 0.12)
	_homey(at.parry, at.ruh, D, [8, 9], 0.3, 0.8, 0.1, 0.2)
	_homey(at.ruh, at.albasti2, D, [12, 16, 12], 0.24, 1.9, 0.3, 0.3) # Ruh: tiz ıslık
	_homey(at.albasti2, at.at_gece, D * 1.059, [9, 8, 9], 0.36, 0.7, 0.1, 0.2)
	_swell(at.at_gece, 0.9, 0.16)
	_homey(at.at_gece, at.orman, D, [8, 10, 12, 10], 0.3, 1.5, 0.2, 0.3)
	_homey(at.orman, at.yelbegen3, D, [6, 8], 0.22, 0.4, 0.4, 0.3)
	_homey(at.yelbegen3, at.dag, D * 0.891, [8, 9, 10, 12], 0.42, 0.8, 0.1, 0.3)
	_swell(at.dag, 0.7, 0.12)
	_homey(at.dag, at.tepegoz2, D, [9, 8], 0.2, 0.7, 0.4, 0.2)
	_homey(at.tepegoz2, at.at_sabah, D * 0.749, [8, 10, 12], 0.44, 0.7, 0.1, 0.3)
	_swell(at.at_sabah, 1.0, 0.18)
	_homey(at.at_sabah, at.kaz, D * 1.189, [8, 10, 12, 10, 12], 0.3, 1.6, 0.2, 0.4)
	_homey(at.kaz, at.karakus, D, [12, 10, 9, 12], 0.24, 1.7, 0.4, 0.4)
	_swell(at.karakus, 1.2, 0.2)
	_homey(at.karakus, at.karakus3, D, [12, 14, 12, 16], 0.42, 1.8, 0.1, 0.2)
	_swell(at.karakus3, 0.8, 0.2)
	_homey(at.karakus3, at.tamu, D, [16, 18, 16, 12], 0.46, 2.1, 0.1, 0.1)
	_homey(at.karakus3, at.tamu, D * 1.5, [6, 8, 6], 0.24, 0.6, 0.1, 0.1)
	# Tamu
	_homey(at.tamu + 0.3, at.erlik, D * 0.5, [9, 8, 9], 0.34, 0.3, 1.5, 0.1)
	_homey(at.otag, at.erlik, D * 0.53, [12, 13, 14], 0.26, 0.5, 2.5, 0.05)
	_swell(at.erlik, 2.0, 0.26)
	_homey(at.erlik, at.erlik + 2.4, D * 0.5, [16, 17, 16], 0.6, 0.9, 0.05, 0.6)
	_homey(at.logo + 0.4, end, D, [8, 9, 10, 12, 10, 8], 0.26, 1.1, 0.4, 2.0)
	s.reverb(0.5, 2.8)
