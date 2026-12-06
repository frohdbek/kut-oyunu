extends RefCounted
## Sesleri örnek örnek üreten küçük sentezleyici. Her işlev tampona bir ses ekler (üst üste karışır).
## `loops` true ise sonu aşan ses başa sarar; böylece döngünün ek yeri duyulmaz.

const RATE := 32000

var samples := PackedFloat32Array()
var loops := false
var rng := RandomNumberGenerator.new()


func _init(seconds: float, is_loop := false, random_seed := 1) -> void:
	samples.resize(roundi(seconds * RATE))
	loops = is_loop
	rng.seed = random_seed


## Saf ton ve katları. `partials`: [oran, genlik] çiftleri; metal için tam sayı olmayan oranlar verilir.
func tone(at: float, duration: float, from: float, to: float, level: float,
		attack := 0.003, decay := 0.2, partials := [[1.0, 1.0]]) -> void:
	for partial: Array in partials:
		var ratio: float = partial[0]
		var gain: float = partial[1] * level
		var partial_decay := decay / sqrt(maxf(ratio, 1.0)) # Tiz katlar daha çabuk söner.
		var out := PackedFloat32Array()
		out.resize(roundi(duration * RATE))
		var angle := 0.0
		for i in out.size():
			var t := float(i) / RATE
			angle += TAU * ratio * lerpf(to, from, exp(-5.0 * t / duration)) / RATE
			out[i] = sin(angle) * gain * _envelope(t, duration, attack, partial_decay)
		mix(out, at)


## Süzülmüş gürültü: rüzgâr, savurma, adım, çatırtı. `q` büyüdükçe ses ıslığa yaklaşır.
func noise(at: float, duration: float, from: float, to: float, q: float, level: float,
		attack := 0.003, decay := 0.1) -> void:
	var out := PackedFloat32Array()
	out.resize(roundi(duration * RATE))
	var low := 0.0
	var band := 0.0
	var k := 1.0 / q
	for i in out.size():
		var t := float(i) / RATE
		var center := from * pow(to / from, t / duration)
		var g := tan(PI * center / RATE)
		var high := (rng.randf_range(-1.0, 1.0) - low - (g + k) * band) / (1.0 + g * (g + k))
		var v := g * high + band
		band = v + g * high
		low += 2.0 * g * v
		# Dar bant daha az enerji geçirir; çarpan, gürlüğü tonlarla denk tutar.
		var makeup := sqrt(RATE / (PI * center * k))
		out[i] = v * k * makeup * level * _envelope(t, duration, attack, decay)
	mix(out, at)


## Tel: gürültüyle dolu gecikme hattı (Karplus-Strong). Kopuzun bağırsak telleri için koyu ve kısa.
func pluck(at: float, frequency: float, level: float, duration := 1.2, brightness := 0.5,
		sustain := 0.994) -> void:
	var delay := float(RATE) / frequency - 0.5 # Yarım örnek, alttaki ortalama süzgecinin gecikmesi
	var size := int(delay) + 2
	var burst := PackedFloat32Array()
	burst.resize(size)
	var smooth := 0.0
	for i in size:
		smooth = lerpf(smooth, rng.randf_range(-1.0, 1.0), brightness)
		burst[i] = smooth
	# Tele ucuna yakın vurulur: uyarının gecikmiş hâli çıkarılınca tını incelir.
	var line := PackedFloat32Array()
	line.resize(size)
	for i in size:
		line[i] = burst[i] - 0.8 * burst[posmod(i - maxi(size / 6, 1), size)]
	var out := PackedFloat32Array()
	out.resize(roundi(duration * RATE))
	var whole := int(delay)
	var fraction := delay - whole
	var write := 0
	var previous := 0.0
	var body := 0.0
	for i in out.size():
		var a := line[(write + size - whole) % size]
		var b := line[(write + size - whole - 1) % size]
		var value := lerpf(a, b, fraction)
		line[write] = (value + previous) * 0.5 * sustain
		previous = value
		write = (write + 1) % size
		body = lerpf(body, value, 0.12) # Deri kaplı gövdenin tok sesi
		out[i] = (value * 0.6 + body * 0.9) * level * minf((out.size() - i) / 900.0, 1.0)
	mix(out, at)


## Kam davulu: geniş deri, düşen perde, tokmak sesi.
func drum(at: float, level: float, frequency := 62.0, decay := 0.28) -> void:
	tone(at, decay * 3.5, frequency * 1.7, frequency, level, 0.002, decay,
			[[1.0, 1.0], [1.59, 0.7], [2.14, 0.5], [2.65, 0.3], [3.9, 0.15]])
	noise(at, 0.05, 900.0, 300.0, 0.8, level * 0.5, 0.001, 0.015)


## Davulun içindeki demir çıngıraklar.
func rattle(at: float, level: float, duration := 0.16) -> void:
	for i in 4:
		var pitch := rng.randf_range(2600.0, 4200.0)
		tone(at + rng.randf() * duration * 0.4, duration, pitch, pitch, level * 0.22, 0.001, duration * 0.25,
				[[1.0, 1.0], [1.47, 0.6], [2.09, 0.35]])


## Ses telleri: pürüzlü darbeler ve ağız boşluğu rezonansları. Homurtu, çığlık, uluma ve hömey bununla yapılır.
## `pitch`: süreye eşit yayılan perde noktaları. `formants`: [noktalar, q, kazanç] üçlüleri.
func voice(at: float, duration: float, pitch: Array, formants: Array, level: float,
		attack := 0.05, release := 0.1, roughness := 0.0, breath := 0.05) -> void:
	var source := PackedFloat32Array()
	source.resize(roundi(duration * RATE))
	var out := PackedFloat32Array()
	out.resize(source.size())
	var phase := 0.0
	var jitter := 0.0
	var smooth := 0.0
	var frequency := 0.0
	for i in source.size():
		if i % 64 == 0:
			jitter = lerpf(jitter, rng.randf_range(-1.0, 1.0), 0.35)
			frequency = curve(pitch, float(i) / source.size()) * (1.0 + jitter * roughness)
		phase = fposmod(phase + frequency / RATE, 1.0)
		# Testere dişinin köşesi yumuşatılır ki düşük örnekleme hızında cızırdamasın.
		smooth = lerpf(smooth, 1.0 - 2.0 * phase, 0.45)
		source[i] = smooth + rng.randf_range(-breath, breath)
	for formant: Array in formants:
		var points: Array = formant[0]
		var k: float = 1.0 / float(formant[1])
		var gain: float = formant[2]
		var low := 0.0
		var band := 0.0
		var g := 0.0
		for i in source.size():
			if i % 16 == 0:
				g = tan(PI * curve(points, float(i) / source.size()) / RATE)
			var high := (source[i] - low - (g + k) * band) / (1.0 + g * (g + k))
			var v := g * high + band
			band = v + g * high
			low += 2.0 * g * v
			out[i] += v * k * gain
	for i in out.size():
		var t := float(i) / RATE
		out[i] *= level * minf(t / attack, 1.0) * minf((duration - t) / release, 1.0)
	mix(out, at)


func mix(layer: PackedFloat32Array, at: float) -> void:
	var start := roundi(at * RATE)
	for i in layer.size():
		var index := start + i
		if index >= samples.size():
			if not loops:
				return
			index %= samples.size()
		samples[index] += layer[i]


## Yankı. Döngülerde iki tur çalışır ki sondaki kuyruk başa taşınsın.
func reverb(amount: float, seconds: float) -> void:
	var wet := PackedFloat32Array()
	wet.resize(samples.size())
	var turns := 2 if loops else 1
	for delay: int in [949, 1187, 1361, 1523]:
		var feedback := pow(0.001, delay / (seconds * RATE))
		var line := PackedFloat32Array()
		line.resize(delay)
		var damped := 0.0
		var slot := 0
		for turn in turns:
			for i in samples.size():
				var value := line[slot]
				damped = lerpf(damped, value, 0.55)
				line[slot] = samples[i] + damped * feedback
				slot = slot + 1 if slot + 1 < delay else 0
				if turn == turns - 1:
					wet[i] += value * 0.25
	for i in samples.size():
		samples[i] += wet[i] * amount


## Tepeleri yumuşakça ezer; davul ve tel birlikte gür duyulsun diye finish()'ten önce kullanılır.
func squash(drive: float) -> void:
	var peak := 0.0001
	for value in samples:
		peak = maxf(peak, absf(value))
	for i in samples.size():
		samples[i] = tanh(samples[i] / peak * drive)


## En yüksek tepeyi `peak_db`ye getirir, doğru akım kaymasını siler.
func finish(peak_db: float) -> void:
	var average := 0.0
	if loops:
		for value in samples:
			average += value
		average /= samples.size()
	else:
		var fade := mini(RATE / 100, samples.size())
		for i in fade:
			samples[samples.size() - 1 - i] *= float(i) / fade
	var peak := 0.0001
	for value in samples:
		peak = maxf(peak, absf(value - average))
	var gain := db_to_linear(peak_db) / peak
	for i in samples.size():
		samples[i] = (samples[i] - average) * gain


## 16 bit tek kanallı WAV. Döngü noktası dosyaya yazılır; Godot içe aktarırken onu okur.
func save(path: String) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, roundi(clampf(samples[i], -1.0, 1.0) * 32767.0))
	file.store_buffer("RIFF".to_ascii_buffer())
	file.store_32(36 + (68 if loops else 0) + data.size())
	file.store_buffer("WAVEfmt ".to_ascii_buffer())
	file.store_32(16)
	file.store_16(1) # PCM
	file.store_16(1) # Tek kanal
	file.store_32(RATE)
	file.store_32(RATE * 2)
	file.store_16(2)
	file.store_16(16)
	if loops:
		file.store_buffer("smpl".to_ascii_buffer())
		for value: int in [60, 0, 0, 1000000000 / RATE, 60, 0, 0, 0, 1, 0, 0, 0, 0, samples.size() - 1, 0, 0]:
			file.store_32(value)
	file.store_buffer("data".to_ascii_buffer())
	file.store_32(data.size())
	file.store_buffer(data)
	return file.get_error()


## Eşit aralıklı noktalardan geçen değer, t 0–1.
static func curve(points: Array, t: float) -> float:
	var last := points.size() - 1
	if last == 0:
		return points[0]
	var place := clampf(t, 0.0, 1.0) * last
	var index := mini(int(place), last - 1)
	return lerpf(points[index], points[index + 1], smoothstep(0.0, 1.0, place - index))


func _envelope(t: float, duration: float, attack: float, decay: float) -> float:
	return (
		minf(t / attack, 1.0)
		* exp(-maxf(t - attack, 0.0) / decay)
		* clampf((duration - t) / 0.01, 0.0, 1.0)
	)
