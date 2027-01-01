extends SceneTree
## Dördüncü videonun müziği. Kuralı: ruh bedenden çıkınca davul susar, kalp atışı ve tiz hömey kalır; beden dönünce davul vurur.
## Sahnelerin, ruhun dışarıda olduğu sürelerin ve darbelerin yeri build/tanitim/zaman4.json içindedir (kurgu4.js zaman).
## Çalıştırma: godot --headless --path . -s res://tools/trailer/muzik4.gd -- <davul|kopuz_sol|kopuz_sag|hava>

const Synth := preload("res://tools/audio/synth.gd")
const D := 73.42
const STEP := 0.125
const SCALE := {"d": 0, "e": 1, "f": 3, "g": 5, "a": 7, "b": 8, "c": 10, "D": 12, "E": 13, "F": 15, "G": 17, "A": 19, "C": 22}

const TUNES := { ## Her sahnenin ezgisi; adım 1/8 sn
	kalkan = "d.ddd.ddf.dde.ddd.ddd.ddg.f.e.d.d.ddd.ddf.a.g.f.d.ddd.dd",
	bozkir = "f..ac.a.D..cD...F..DF.G.F..Dc.D.F...D...c...a.g.d.......",
	firtina = "D.cD.F.D.cD.G.F.",
	al1 = "d.ed.ed.b.ae.de.", al2 = "d.ed.ed.f.ed.ed.b.ab.ab.a.ge.ed.d.ed.ed.b.cb.a..",
	kus = "D.DF.DG.F.DF.D.cA.G.F.D.", sicrayis = "D.ED.ED.F.ED.ED.", avuc = "F.EF.EF.G.FE.ED.",
	savus = "DDDD", cember = "FFFF", hortum = "GGGG", boz_kurt = "AAAAA",
}
const DRUMS := { ## X kalın, x ince, o çok pes
	kalkan = "X..xx.x.X..xx.xx", kemer = "o...x...o...x.x.", bedel = "o...o...o..oo.oo",
	bozkir = "X.xxX.xxX.xxX.xx", firtina = "X.xxX.xxXxxxXxXx", al1 = "X.xxx.xxX.xxx.xx", al2 = "X.xxX.xxX.xxXxxx",
	kus = "X.xxX.xxXxxxX.xx", sicrayis = "XxxxX.xxXxxxXxxx", avuc = "XxxxXxxxXxxxXxXx",
	savus = "XxXx", cember = "XxXx", hortum = "XxXx", boz_kurt = "XXXX",
}

var at: Dictionary
var hit: Dictionary
var spirit: Array
var starts: Array[float] = []
var end := 0.0
var s: RefCounted


func _initialize() -> void:
	quit.call_deferred()
	var channel: String = OS.get_cmdline_user_args()[0]
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://build/tanitim/zaman4.json"))
	at = plan.at
	hit = plan.hit
	spirit = plan.spirit
	end = plan.end
	for cut: Dictionary in plan.cuts:
		starts.append(cut.start)
	starts.append(end)
	s = Synth.new(end, false, {davul = 5, kopuz_sol = 11, kopuz_sag = 29, hava = 3}[channel])
	match channel:
		"davul": _davul()
		"kopuz_sol": _kopuz(1.0, 0.0)
		"kopuz_sag": _kopuz(0.5, 0.012)
		"hava": _hava()
	s.finish(-3.0)
	s.save("res://build/tanitim/muzik4_%s.wav" % channel)
	print("%s %.2f" % [channel, end])


func _is_out(time: float) -> bool:
	for span: Array in spirit:
		if time >= span[0] - 0.02 and time < span[1] - 0.03:
			return true
	return false


## Sahnenin bittiği yer
func _until(id: String) -> float:
	for start in starts:
		if start > at[id] + 0.01:
			return start
	return end


func _boom(time: float, level: float) -> void:
	s.drum(time, level, 34.0, 0.75)
	s.drum(time, level * 0.6, 58.0, 0.25)
	s.noise(time, 0.6, 240.0, 60.0, 0.8, level * 0.35, 0.002, 0.2)


func _heart(from: float, to: float, every: float, level: float, last_every := 0.0) -> void:
	var time := from
	while time < to - 0.1:
		var t := (time - from) / maxf(to - from, 0.01)
		s.drum(time, level * (1.0 + 0.5 * t), 42.0, 0.2)
		s.drum(time + 0.17, level * 0.6 * (1.0 + 0.5 * t), 42.0, 0.18)
		time += lerpf(every, last_every if last_every > 0.0 else every, t)


func _davul() -> void:
	for i in 6: # Çeneler açılırken hızlanan davul, sonra yutulma ve karından gelen kalp
		s.drum(0.05 + i * STEP, 0.3 + 0.08 * i, 74.0, 0.12)
	_boom(hit.yutma, 1.5)
	_heart(hit.yutma + 0.45, at.soz1, 0.5, 0.5)
	_boom(at.soz1, 1.3)
	for id: String in DRUMS:
		var line: String = DRUMS[id]
		var time: float = at[id]
		var i := 0
		while time < _until(id) - 0.01:
			if not _is_out(time):
				match line[i % line.length()]:
					"X": s.drum(time, 0.82, 56.0, 0.2)
					"x": s.drum(time, 0.38, 80.0, 0.12)
					"o": s.drum(time, 0.6, 40.0, 0.4)
				if id in ["bozkir", "al2", "kus"] and i % 4 == 2:
					s.rattle(time, 0.4)
			i += 1
			time += STEP
	for id: String in ["kalkan", "bozkir", "firtina", "al1", "kus", "sicrayis", "avuc", "savus", "cember", "hortum", "boz_kurt"]:
		_boom(at[id], 0.85)
	for span: Array in spirit: # Ruh dışarıdayken yalnızca kalp
		if span[0] < at.son1 - 0.05:
			_heart(span[0] + 0.1, span[1], 0.5, 0.42, 0.34)
	_heart(at.son1 + 0.25, at.son3, 0.5, 0.5, 0.25)
	_boom(hit.koparma1, 0.7)
	_boom(hit.bitirme, 1.2)
	_boom(hit.dugum, 0.5)
	_boom(at.soz2, 1.35)
	_boom(hit.koparma2, 1.0)
	for time: float in hit.yildirim:
		_boom(time, 0.75)
	_heart(hit.koklar, hit.dokunus, 0.5, 0.45, 0.3) # El alp'in tepesinde durur
	_boom(hit.dokunus, 0.8)
	_boom(hit.inis, 1.4) # Dev yere iner
	_boom(hit.koparma3, 1.5)
	for i in range(0, 12): # Bedene dönüşten son vuruşa koşan davul
		var time: float = hit.vurus - (i + 1) * STEP
		if time > hit.koparma3 + 0.55:
			s.drum(time, 0.75 - 0.045 * i, 62.0, 0.14)
	_boom(hit.vurus, 1.6)
	s.drum(hit.vurus + 0.02, 1.0, 28.0, 1.2)
	_boom(at.logo + 0.1, 0.9)
	_heart(at.logo + 2.0, at.logo + 4.6, 1.0, 0.28)
	s.squash(1.5)
	s.reverb(0.22, 1.7)


func _note(letter: String) -> float:
	return D * 2.0 * pow(2.0, SCALE[letter] / 12.0)


func _kopuz(octave: float, late: float) -> void:
	var is_lead := octave == 1.0
	for note: Array in ([[0.5, "d"], [0.875, "f"], [1.125, "e"]] if is_lead else [[0.5, "d"]]): # İlk söz
		s.pluck(at.soz1 + note[0], _note(note[1]) * octave, 0.5, 2.6, 0.4, 0.998)
	for id: String in TUNES:
		var line: String = TUNES[id]
		var is_wide := id == "bozkir"
		for i in line.length():
			var time: float = at[id] + i * STEP
			if time >= _until(id) - 0.01 or line[i] == "." or _is_out(time) or (not is_lead and i % 2 == 1):
				continue
			s.pluck(time + late + s.rng.randf() * 0.006, _note(line[i]) * octave, 0.55 * (1.0 if i % 8 == 0 else 0.78),
					1.8 if is_wide else 0.7, 0.6 if is_wide else 0.7, 0.997 if is_wide else 0.993)
			if not is_lead and i % 4 == 0:
				s.pluck(time, D, 0.5, 1.2, 0.5, 0.995)
	# Ruh yol açar: seyrek, yukarı çıkan tel; düğüm çözülünce parlar
	for note: Array in ([[0.5, "d"], [1.0, "a"], [1.5, "D"]] if is_lead else [[0.5, "d"]]):
		s.pluck(at.kemer + note[0], _note(note[1]) * octave, 0.42, 2.4, 0.4, 0.998)
	for i in 4:
		s.pluck(hit.dugum + i * 0.07, _note("daDF"[i]) * octave, 0.45, 2.2, 0.55, 0.998)
	for i in 3: # Kurtlar: yarım sesle sürtünen pes tel
		s.pluck(at.bedel + 0.5 + i * 0.75, D * (pow(2.0, 1.0 / 12.0) if i % 2 == 1 else 1.0), 0.6, 1.6, 0.45, 0.997)
	for note: Array in [[0.0, "d"], [0.25, "f"], [0.5, "a"]]: # Son vuruşa çıkış
		s.pluck(hit.vurus - 0.75 + note[0], _note(note[1]) * octave, 0.55, 0.6, 0.7, 0.993)
	s.pluck(at.logo + 0.1, D, 0.7, 4.5, 0.4, 0.998)
	for note: Array in ([[0.1, "D"], [0.85, "c"], [1.35, "a"], [2.1, "g"], [2.6, "f"], [3.1, "d"]] if is_lead else [[0.1, "d"], [2.1, "f"], [3.1, "d"]]):
		s.pluck(at.logo + note[0] + late, _note(note[1]) * octave, 0.55, 3.6, 0.4, 0.998)
	s.squash(1.15)
	s.reverb(0.4, 2.4)


func _homey(from: float, to: float, tone: float, harmonics: Array, level: float, whistle := 1.0, attack := 0.6, release := 0.6) -> void:
	if to - from < 0.15:
		return
	var melody: Array[float] = []
	for harmonic: int in harmonics:
		melody.append_array([harmonic * tone, harmonic * tone])
	s.voice(from, to - from, [tone], [[[300.0, 400.0, 310.0], 4.0, 0.8], [melody, 26.0, whistle]], level, minf(attack, (to - from) * 0.4), minf(release, (to - from) * 0.3), 0.005, 0.05)


func _swell(to: float, duration: float, level: float) -> void:
	s.noise(to - duration, duration, 260.0, 2600.0, 1.6, level, duration * 0.96, 0.05)


func _hava() -> void:
	for span: Array in spirit: # Ruhun sesi: tiz ıslık
		if span[0] < at.son1 - 0.05:
			_homey(span[0], span[1], D, [9, 12, 16, 15], 0.34, 2.2, 0.2, 0.15)
			_swell(span[1], minf(span[1] - span[0], 1.1), 0.14)
	_homey(0.0, hit.yutma, D, [8, 10], 0.34, 0.6, 0.03, 0.05)
	_swell(hit.yutma, 0.8, 0.22)
	_homey(at.kalkan, spirit[0][0], D, [8, 9], 0.24, 0.5, 0.05, 0.1)
	_swell(at.bozkir + 0.05, 0.7, 0.16)
	_homey(at.bozkir, at.firtina, D * 1.189, [8, 10, 12, 10, 12], 0.32, 1.6, 0.2, 0.2)
	_homey(at.firtina, at.sayim, D * 1.122, [12, 14, 12], 0.42, 1.8, 0.05, 0.05)
	_homey(at.sayim + 0.1, at.al1, D * 0.5, [16, 17], 0.3, 0.4, 0.8, 0.05) # El sayarken yalnızca pes bir dem
	_homey(at.al1, at.al2 + 0.3, D * 1.059, [9, 8], 0.38, 0.7, 0.05, 0.1)
	_homey(at.kus, at.sicrayis, D, [12, 14, 16], 0.42, 1.7, 0.05, 0.1)
	_homey(at.sicrayis, at.savus, D * 1.059, [12, 14, 16], 0.46, 1.8, 0.05, 0.05)
	_homey(at.savus, at.son1, D * 1.122, [14, 16, 18], 0.5, 2.0, 0.05, 0.03)
	_swell(at.son1, 1.6, 0.22)
	_homey(at.son1 + 0.2, at.son3, D, [8, 10, 12, 14, 16], 0.34, 2.3, 0.8, 0.02)
	_swell(at.son3, 1.8, 0.2)
	_homey(hit.vurus + 0.05, at.logo, D * 0.5, [16, 16], 0.4, 0.7, 0.03, 0.4)
	_homey(at.logo + 0.1, end, D, [8, 9, 10, 12, 10, 8], 0.26, 1.1, 0.4, 1.6)
	s.reverb(0.5, 2.8)
