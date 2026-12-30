extends RefCounted
## Kısa sesler. Her işlev bir Synth döndürür; adı dosya adıdır.
## Sonu _1, _2... olanlar aynı sesin çeşitleridir, oyun aralarından rastgele seçer.

const Synth := preload("res://tools/audio/synth.gd")
const METAL := [[1.0, 1.0], [1.51, 0.7], [2.27, 0.55], [3.13, 0.4], [4.36, 0.25]]

## Ses adı → en yüksek tepe, dB. Seslerin birbirine göre gürlüğü buradan ayarlanır.
const PEAKS := {
	abra_kalkar = -6.0, abra_dalar = -7.0, abra_solur = -10.0, abra_bakar = -8.0, eller_kabarir = -11.0, terazi_kalkar = -11.0, terazi_gicir = -15.0, zincir_kopar = -7.0,
	pinar_yuksel = -13.0, pinar_cekil = -14.0, pinar_bosal = -6.0, el_iner = -11.0, el_sayar_1 = -9.0, el_sayar_2 = -9.0, el_kapar = -6.0, koyun_1 = -15.0, koyun_2 = -15.0, sepet_ceker = -12.0,
	ay_isirik = -9.0, terazi_tin = -17.0, ata_sustu = -9.0, ata_titrer = -11.0, ay_donus = -14.0, ninni = -13.0, ninni_kesik = -9.0, sac_gerilme = -11.0, sac_kamci = -6.0, sac_cekil = -10.0, tirnak_surt = -13.0, al_soluk_1 = -14.0, al_soluk_2 = -14.0, al_gulus = -13.0, can_al = -11.0, can_koy = -9.0, besik_gicir = -19.0,
	domuz_alert = -7.0, domuz_uzak = -10.0, domuz_hirla = -8.0, ip_kopma = -9.0, yay_gicirti = -15.0, yay_catirti = -10.0, kut_goc = -7.0, uluma = -7.0, oba_varis = -7.0, varis_mezar_yolu = -8.0, varis_kurgan_yazisi = -8.0, varis_kara_orman = -7.0, varis_tepegoz_magarasi = -6.0, varis_ak_yazi = -8.0, varis_bayterek_dallari = -7.0, varis_yer_ucu = -7.0, varis_tamu = -6.0, topragin_alti = -8.0, domuz_stamp = -9.0, domuz_squeal = -8.0, domuz_dig = -8.0, domuz_death = -6.0, domuz_wave = -9.0, yilki_rumble = -9.0, straw_burst = -9.0, kor_hiss = -17.0,
	swing_light = -15.0, swing_heavy = -11.0, swing_claw = -12.0, swing_thrust = -14.0, bite = -10.0,
	sword_loosen = -7.0, sword_wake = -9.0, sword_free = -5.0, sword_kut = -6.0, head_thud = -7.0, sling_whirl = -13.0, sling_cast = -10.0, sling_stone_break = -13.0, sapanci_alert = -11.0, bow = -10.0, arrow_stick = -15.0, bow_draw = -15.0,
	hit_1 = -6.0, hit_2 = -6.0, hit_3 = -6.0, hit_heavy_1 = -4.0, hit_heavy_2 = -4.0, hit_axe_1 = -4.0, hit_axe_2 = -4.0,
	critical = -6.0, kill = -8.0, boss_kill = -3.0, heartbeat = -19.0, axe_ground = -10.0, equip = -15.0, execute = -3.0, body_fall = -9.0, block_1 = -7.0, block_2 = -7.0, parry = -5.0, guard_break = -5.0,
	step_earth_1 = -22.0, step_earth_2 = -22.0, step_earth_3 = -22.0,
	step_stone_1 = -21.0, step_stone_2 = -21.0, step_stone_3 = -21.0,
	hoof_1 = -13.0, hoof_2 = -13.0, hoof_3 = -13.0, hoof_stone_1 = -15.0, hoof_stone_2 = -15.0,
	hoof_walk_1 = -17.0, hoof_walk_2 = -17.0, hoof_walk_stone_1 = -18.0, hoof_walk_stone_2 = -18.0,
	horse_whistle = -10.0, horse_neigh = -7.0, horse_neigh_far = -15.0, horse_snort_1 = -11.0, horse_snort_2 = -11.0, horse_breath_1 = -17.0, horse_breath_2 = -17.0,
	jump = -19.0, land = -14.0, roll = -15.0, drink = -13.0, hurt = -9.0, charge = -16.0, player_death = -5.0,
	ocak_murmur_1 = -17.0, ocak_murmur_2 = -17.0, ocak_alert = -8.0, ocak_windup = -11.0, ocak_sweep = -7.0, ocak_scoop = -13.0, ocak_throw = -9.0, ocak_hurt_1 = -12.0, ocak_hurt_2 = -12.0, ocak_death = -7.0, ocak_calm = -11.0,
	golge_alert = -12.0, golge_windup = -17.0, golge_death = -10.0,
	okcu_alert = -13.0,
	kurt_alert = -11.0, kurt_windup = -14.0, kurt_death = -10.0,
	arcura_alert = -9.0, arcura_windup = -14.0, arcura_death = -9.0,
	kazanci_alert = -11.0, kazanci_windup = -16.0, kazanci_death = -10.0, broth_pour = -9.0, broth_sizzle = -17.0,
	trap_snap = -6.0, log_creak = -18.0, log_fall = -6.0, root_grow = -10.0, yarik_soluk_1 = -13.0, yarik_soluk_2 = -14.0, plank_crack = -10.0, dal_kirilma = -11.0,
	uzak_balta = -21.0, agac_devrilme = -8.0,
	stone_crack = -12.0, stone_shatter = -5.0, boulder_roll = -6.0,
	albasti_scream = -4.0, albasti_windup = -13.0, albasti_rise = -10.0, albasti_slam = -2.0,
	kemik_kirilma = -5.0, giysi_yirtik = -9.0, albasti_yarilma = -8.0, sac_kabarma = -8.0, yumak_cozulme = -9.0, can_kurtulur = -17.0,
	albasti_vanish = -11.0, albasti_summon = -8.0, albasti_death = -4.0, klon_vanish = -13.0, yarmak = -16.0, sigit = -9.0,
	kut = -18.0, kut_recover = -9.0, rest = -8.0, level_up = -8.0, asena = -15.0,
	unity_on = -8.0, unity_off = -13.0, kut_stretch = -8.0, kut_snap = -4.0, erlik_roar = -7.0, erlik_whip = -8.0,
	perde_gecis = -9.0, perde_dokun = -19.0,
	spirit_leave = -11.0, spirit_return = -14.0, kut_rip = -6.0, seal_untie = -9.0, seal_tie = -11.0,
	derin_soluk = -11.0, surukle = -9.0, orman_yer = -7.0, dev_adim = -7.0, yelbegen_roar = -3.0, yelbegen_windup = -12.0, yelbegen_bite = -8.0, yelbegen_pound = -3.0,
	yelbegen_devour = -6.0, yelbegen_gulp = -6.0, yelbegen_kneel = -5.0, yelbegen_death = -3.0,
	tepegoz_roar = -3.0, tepegoz_windup = -12.0, tepegoz_slam = -3.0, tepegoz_snatch = -8.0, tepegoz_scream = -4.0,
	ring_glance = -9.0, yutpa_gulp = -4.0, yutpa_spit = -6.0, tepegoz_blind = -3.0, tepegoz_wash = -12.0, tepegoz_kneel = -5.0, tepegoz_death = -3.0,
	gate = -8.0, arena_door = -7.0, title = -10.0, victory = -6.0,
	ui_move = -21.0, ui_select = -15.0, ui_back = -18.0, ui_tab = -17.0, ui_open = -16.0, intro_drum = -8.0, acilis_dogus = -13.0, acilis_dusus = -11.0,
	pot_break = -10.0, bone_break = -11.0, wood_break = -10.0, mushroom_pop = -14.0,
	feather_whistle = -10.0, kara_kus_cry = -4.0, yavru_cik = -12.0, thunder = -5.0,
	suyla_alert = -9.0, suyla_chime = -14.0, suyla_gaze = -10.0, suyla_ray = -8.0, suyla_death = -8.0,
	gok_dilli_alert = -8.0, dil_gather = -11.0, dil_lash = -8.0, gok_dilli_death = -8.0,
	pura_alert = -7.0, pura_stamp = -10.0, pura_death = -8.0, tiyin_chatter = -13.0, tiyin_death = -12.0, cone_burst = -13.0,
	kazanci_hook = -11.0, kazanci_clank = -7.0, kazanci_splash = -9.0, asci_chain = -13.0, asci_whirl = -7.0, asci_chop = -8.0,
	kulakli_draw = -14.0, kulakli_pound = -5.0, kulakli_click = -12.0,
	temir_alert = -8.0, temir_groan = -13.0, temir_stomp = -5.0, temir_chain = -13.0, temir_throw = -9.0, temir_clang = -5.0, temir_death = -6.0,
	aldaci_alert = -11.0, aldaci_point = -14.0, aldaci_send = -12.0, aldaci_gasp = -13.0, aldaci_scream = -6.0, aldaci_death = -10.0,
	yek_alert = -11.0, yek_hiss = -12.0, yek_click = -16.0, yek_death = -9.0,
	abirga_hiss = -11.0, tail_whip = -8.0, abirga_death = -9.0,
	birds_flush = -14.0, offering = -12.0, kam_davul = -6.0, kam_davul_orta = -5.0, kam_davul_kalin = -3.0,
	kam_alaz = -9.0, kam_yel = -7.0, kam_ayi = -6.0, kam_ayi_pence = -5.0, kam_kut = -10.0, kam_uluma = -7.0,
}


func build(id: String) -> Synth:
	var synth: Synth = call(id)
	synth.finish(PEAKS[id])
	return synth


# --- Azgın Ocak İyesi: yaşlı bir kadının kısık sesi, ardında çıtırdayan ocak [YORUM]

## Korların çıtırtısı: kuru, düzensiz, gittikçe seyrelen kıvılcımlar.
func _embers(s: Synth, at: float, duration: float, count: int, level: float) -> void:
	for i in count:
		var part := s.rng.randf()
		s.noise(at + part * duration, 0.02, 2400.0 + s.rng.randf() * 3200.0, 1500.0, 2.4, level * (0.35 + s.rng.randf() * 0.65) * (1.0 - part * 0.5), 0.0008, 0.009)


## Yaşlı kadının sesi: kısık, soluğu bol, titrek.
func _crone(s: Synth, at: float, duration: float, pitch: Array, mouth: Array, level: float, breath := 0.5) -> void:
	s.voice(at, duration, pitch, [[mouth, 5.0, 1.0], [[2500.0, 2900.0, 2400.0], 6.0, 0.45]], level, minf(duration * 0.25, 0.08), duration * 0.4, 0.1, breath)


func _ocak_murmur(random_seed: int, notes: Array) -> Synth:
	var s := Synth.new(1.9, false, random_seed)
	s.noise(0.0, 1.8, 320.0, 260.0, 0.7, 0.22, 0.4, 0.9)
	for i in notes.size():
		_crone(s, 0.15 + i * 0.36, 0.34, [notes[i], notes[i] * 1.06, notes[i] * 0.88], [520.0, 900.0, 640.0] if i % 2 else [780.0, 460.0], 0.6, 0.7)
	_embers(s, 0.0, 1.8, 16, 0.5)
	s.reverb(0.2, 0.6)
	return s


## Külün başında kendi kendine mırıldanır.
func ocak_murmur_1() -> Synth: return _ocak_murmur(301, [172.0, 186.0, 164.0, 150.0])
func ocak_murmur_2() -> Synth: return _ocak_murmur(302, [158.0, 150.0, 178.0])


## Külden doğrulur: alev içini çeker, kadın hırıltıyla bağırır.
func ocak_alert() -> Synth:
	var s := Synth.new(1.5, false, 303)
	s.noise(0.0, 0.34, 260.0, 1500.0, 0.8, 0.7, 0.2, 0.12)
	s.tone(0.26, 0.5, 92.0, 46.0, 0.9, 0.004, 0.18)
	s.noise(0.26, 0.8, 900.0, 320.0, 0.7, 1.0, 0.01, 0.3)
	_crone(s, 0.24, 0.85, [210.0, 380.0, 350.0, 220.0], [700.0, 1250.0, 900.0], 1.1, 0.45)
	_embers(s, 0.3, 1.0, 26, 0.6)
	s.reverb(0.3, 0.9)
	return s


## Savurmadan önce alev içine çekilir, ses yükselir.
func ocak_windup() -> Synth:
	var s := Synth.new(0.62, false, 304)
	s.noise(0.0, 0.58, 240.0, 1300.0, 1.1, 0.8, 0.4, 0.2)
	_crone(s, 0.02, 0.54, [150.0, 190.0, 290.0], [480.0, 760.0, 1200.0], 0.9, 0.6)
	_embers(s, 0.1, 0.45, 9, 0.5)
	return s


## Alevin savruluşu: tok bir parlama, ardından hışırtı.
func ocak_sweep() -> Synth:
	var s := Synth.new(0.95, false, 305)
	s.tone(0.0, 0.3, 130.0, 52.0, 1.0, 0.003, 0.1)
	s.noise(0.0, 0.42, 520.0, 1900.0, 0.8, 1.2, 0.03, 0.14)
	s.noise(0.12, 0.75, 1200.0, 380.0, 0.7, 0.6, 0.03, 0.28)
	_embers(s, 0.12, 0.75, 22, 0.7)
	s.squash(1.5)
	return s


## Külü avuçlar: kuru hışırtı.
func ocak_scoop() -> Synth:
	var s := Synth.new(0.8, false, 306)
	for i in 3:
		s.noise(i * 0.17, 0.2, 1500.0, 700.0, 1.1, 0.7, 0.05, 0.07)
	_crone(s, 0.2, 0.5, [170.0, 215.0], [560.0, 820.0], 0.55, 0.8)
	_embers(s, 0.1, 0.6, 10, 0.5)
	return s


## Yanan kül yere dökülür.
func ocak_throw() -> Synth:
	var s := Synth.new(1.1, false, 307)
	s.noise(0.0, 0.2, 700.0, 2000.0, 1.0, 0.8, 0.02, 0.07)
	s.tone(0.18, 0.2, 100.0, 58.0, 0.7, 0.003, 0.06)
	s.noise(0.18, 0.85, 2300.0, 900.0, 0.8, 0.7, 0.008, 0.3)
	_embers(s, 0.2, 0.85, 26, 0.8)
	return s


func _ocak_hurt(random_seed: int, pitch: float) -> Synth:
	var s := Synth.new(0.5, false, random_seed)
	_crone(s, 0.0, 0.32, [pitch, pitch * 1.25, pitch * 0.8], [900.0, 1300.0, 700.0], 1.0, 0.5)
	s.noise(0.0, 0.2, 1500.0, 500.0, 0.9, 0.5, 0.003, 0.06)
	_embers(s, 0.02, 0.4, 10, 0.6)
	return s


func ocak_hurt_1() -> Synth: return _ocak_hurt(308, 270.0)
func ocak_hurt_2() -> Synth: return _ocak_hurt(309, 235.0)


## Ocak söner: ses inerken üstüne su dökülmüş gibi uzun bir cızırtı, son korlar.
func ocak_death() -> Synth:
	var s := Synth.new(2.2, false, 310)
	_crone(s, 0.0, 1.2, [330.0, 290.0, 190.0, 110.0], [1150.0, 800.0, 460.0], 1.0, 0.6)
	s.noise(0.15, 1.8, 3200.0, 900.0, 0.8, 0.75, 0.05, 0.6)
	s.tone(0.1, 0.5, 80.0, 40.0, 0.7, 0.01, 0.16)
	_embers(s, 0.6, 1.5, 18, 0.5)
	s.reverb(0.35, 1.1)
	return s


## Saçı döküldü: ocak doyar, kadın içini çeker.
func ocak_calm() -> Synth:
	var s := Synth.new(1.7, false, 311)
	s.noise(0.0, 0.5, 2600.0, 1200.0, 0.8, 0.4, 0.02, 0.18)
	_crone(s, 0.35, 1.0, [205.0, 220.0, 165.0], [640.0, 520.0, 400.0], 0.8, 0.8)
	s.noise(0.3, 1.3, 380.0, 280.0, 0.7, 0.4, 0.3, 0.6)
	_embers(s, 0.3, 1.2, 12, 0.35)
	s.reverb(0.3, 0.9)
	return s


# --- Kırılan nesneler

## Çömlek: kuru bir çatlama, ardından dökülen kırıklar.
func pot_break() -> Synth:
	var s := Synth.new(0.55)
	s.noise(0.0, 0.07, 1800.0, 700.0, 1.2, 1.0, 0.001, 0.02)
	for i in 9:
		var at := 0.02 + i * 0.035 + fposmod(i * 0.37, 1.0) * 0.03
		var pitch := 900.0 + fposmod(i * 0.61, 1.0) * 1700.0
		s.tone(at, 0.09, pitch, pitch * 0.94, 0.34 - i * 0.03, 0.001, 0.02)
		s.noise(at, 0.05, 3200.0, 2000.0, 1.6, 0.3 - i * 0.025, 0.001, 0.012)
	return s


## Saplanan ok: tok bir vuruş, ardından titreyen sap.
func arrow_stick() -> Synth:
	var s := Synth.new(0.3)
	s.noise(0.0, 0.03, 2200.0, 700.0, 1.2, 0.9, 0.0006, 0.008)
	s.tone(0.0, 0.08, 230.0, 120.0, 0.9, 0.001, 0.02)
	s.tone(0.01, 0.24, 118.0, 112.0, 0.4, 0.002, 0.07)
	return s


## Kemik yığını: içi boş, tok tıkırtılar.
func bone_break() -> Synth:
	var s := Synth.new(0.5)
	for i in 8:
		var at := i * 0.04 + fposmod(i * 0.53, 1.0) * 0.03
		var pitch := 420.0 + fposmod(i * 0.71, 1.0) * 520.0
		s.tone(at, 0.07, pitch, pitch * 0.8, 0.5 - i * 0.05, 0.001, 0.016)
		s.noise(at, 0.03, 1500.0, 900.0, 1.5, 0.45 - i * 0.04, 0.001, 0.01)
	return s


## Çürük odun ve kuru dal: kısa çatırtılar.
func wood_break() -> Synth:
	var s := Synth.new(0.45)
	s.noise(0.0, 0.12, 900.0, 260.0, 1.2, 1.0, 0.001, 0.035)
	for i in 6:
		s.noise(0.02 + i * 0.045, 0.04, 2300.0 - i * 220.0, 900.0, 1.4, 0.7 - i * 0.09, 0.001, 0.011)
	return s


## Mantar: yumuşak bir patlama ve savrulan spor.
func mushroom_pop() -> Synth:
	var s := Synth.new(0.4)
	s.tone(0.0, 0.1, 260.0, 90.0, 0.9, 0.002, 0.035)
	s.noise(0.02, 0.36, 2600.0, 900.0, 0.9, 0.35, 0.02, 0.12)
	return s


# --- Silahlar

func swing_light() -> Synth:
	var s := Synth.new(0.2)
	s.noise(0.0, 0.2, 900.0, 2600.0, 1.4, 1.0, 0.06, 0.035)
	return s


func swing_heavy() -> Synth:
	var s := Synth.new(0.36)
	s.noise(0.0, 0.36, 350.0, 1500.0, 1.5, 1.0, 0.11, 0.06)
	s.noise(0.02, 0.3, 1400.0, 3000.0, 2.0, 0.35, 0.1, 0.04)
	return s


func swing_claw() -> Synth:
	var s := Synth.new(0.28)
	for i in 3:
		s.noise(i * 0.022, 0.2, 1500.0 + i * 300.0, 3800.0, 3.0, 1.0, 0.045, 0.035)
	return s


func swing_thrust() -> Synth:
	var s := Synth.new(0.18)
	s.noise(0.0, 0.18, 2400.0, 900.0, 2.2, 1.0, 0.03, 0.04)
	return s


## Bitirici vuruş: kemiğe inen darbe, kopan kopuz teli ve uzayan yankı.
func execute() -> Synth:
	var s := Synth.new(1.5)
	s.noise(0.0, 0.12, 4200.0, 500.0, 1.0, 1.0, 0.001, 0.035)
	s.drum(0.0, 1.0, 52.0, 0.35)
	s.drum(0.05, 0.6, 78.0, 0.18)
	s.pluck(0.02, 73.4, 0.9, 1.2, 0.9, 0.994)
	s.noise(0.05, 0.5, 900.0, 260.0, 1.5, 0.4, 0.02, 0.15)
	s.reverb(0.45, 1.3)
	return s


func hit_axe_1() -> Synth: return _chop(31, 1.0)
func hit_axe_2() -> Synth: return _chop(32, 0.9)


## Etli, tok bir yarma sesi; çatırdayan kemik, ardından kısa demir tınısı.
func _chop(random_seed: int, pitch: float) -> Synth:
	var s := Synth.new(0.7, false, random_seed)
	s.noise(0.0, 0.04, 3600.0 * pitch, 1500.0, 0.8, 1.5, 0.0006, 0.009)
	s.tone(0.0, 0.35, 150.0 * pitch, 48.0, 1.4, 0.001, 0.09)
	s.tone(0.004, 0.6, 78.0, 33.0, 1.6, 0.002, 0.16)
	s.noise(0.004, 0.16, 2300.0 * pitch, 300.0, 0.8, 1.2, 0.001, 0.03)
	for i in 3:
		s.noise(0.028 + i * 0.026 * s.rng.randf_range(0.8, 1.2), 0.04, 2600.0 * pitch - i * 500.0, 900.0, 2.6, 0.8 - i * 0.2, 0.001, 0.01)
	s.noise(0.05, 0.4, 380.0, 160.0, 1.3, 0.9, 0.012, 0.1)
	s.tone(0.0, 0.35, 410.0 * pitch, 400.0, 0.16, 0.001, 0.1, METAL)
	s.squash(1.8)
	return s


func axe_ground() -> Synth:
	var s := Synth.new(0.4)
	s.drum(0.0, 0.9, 58.0, 0.12)
	s.noise(0.0, 0.2, 1300.0, 300.0, 1.0, 0.8, 0.002, 0.05)
	s.tone(0.0, 0.25, 620.0, 610.0, 0.12, 0.001, 0.06, METAL)
	return s


## Vadiden gelen balta: uzak, boğuk, ardında tepelerin yankısı.
func uzak_balta() -> Synth:
	var s := Synth.new(1.4)
	for echo: Array in [[0.0, 1.0], [0.34, 0.32], [0.66, 0.14]]:
		s.drum(echo[0], 0.7 * echo[1], 170.0, 0.07)
		s.noise(echo[0], 0.12, 900.0, 300.0, 1.0, 0.5 * echo[1], 0.002, 0.04)
	return s


## Uzakta devrilen ulu ağaç: gıcırtı, sonra yere inişin gümbürtüsü.
func agac_devrilme() -> Synth:
	var s := Synth.new(4.2)
	for i in 9:
		s.noise(0.1 + i * 0.22 - i * i * 0.006, 0.16, 1500.0 - i * 90.0, 500.0, 2.0, 0.18 + i * 0.05, 0.005, 0.06)
	s.drum(2.35, 1.0, 44.0, 0.7)
	s.drum(2.5, 0.6, 36.0, 0.9)
	s.noise(2.3, 1.6, 700.0, 90.0, 1.0, 0.7, 0.02, 0.5)
	return s


func equip() -> Synth:
	var s := Synth.new(0.35)
	s.noise(0.0, 0.14, 700.0, 1800.0, 1.4, 0.7, 0.04, 0.04)
	s.tone(0.1, 0.24, 880.0, 870.0, 0.5, 0.001, 0.07, METAL)
	return s


func body_fall() -> Synth:
	var s := Synth.new(0.4)
	s.drum(0.0, 0.9, 66.0, 0.1)
	s.noise(0.0, 0.25, 700.0, 240.0, 1.0, 0.8, 0.003, 0.06)
	s.noise(0.09, 0.15, 900.0, 400.0, 1.2, 0.35, 0.003, 0.04)
	return s


func bite() -> Synth:
	var s := Synth.new(0.3)
	s.voice(0.0, 0.26, [150.0, 220.0, 110.0], [[[700.0, 1100.0, 500.0], 3.0, 1.0], [[1900.0], 4.0, 0.5]],
			1.0, 0.02, 0.1, 0.25, 0.5)
	s.noise(0.12, 0.05, 2600.0, 1400.0, 1.0, 0.6, 0.001, 0.012)
	return s


## Bağı çözülen kılıç kayanın içinde bir parmak kayar: taş gıcırtısı, ardından uzun çınlama.
func sword_loosen() -> Synth:
	var s := Synth.new(1.8)
	for i in 7:
		s.noise(i * 0.03, 0.05, 900.0 + i * 160.0, 500.0, 3.0, 0.5, 0.002, 0.018)
	s.drum(0.0, 0.8, 58.0, 0.2)
	for part: Array in METAL:
		s.tone(0.2, 1.5, 392.0 * part[0], 390.0 * part[0], 0.42 * part[1], 0.004, 0.55 / part[0])
	return s


## Uyanan demir: alçaktan yükselen titreşim, kayadan gelen uğultu.
func sword_wake() -> Synth:
	var s := Synth.new(1.4)
	s.tone(0.0, 1.3, 98.0, 196.0, 0.6, 0.6, 0.7)
	s.tone(0.0, 1.3, 147.0, 294.0, 0.4, 0.7, 0.7)
	s.tone(0.2, 1.1, 588.0, 784.0, 0.16, 0.7, 0.5)
	s.noise(0.0, 1.3, 120.0, 320.0, 1.2, 0.6, 0.7, 0.6)
	return s


## Kayadan sıyrılış: taş patlar, namlu boydan boya çınlar.
func sword_free() -> Synth:
	var s := Synth.new(2.4)
	s.drum(0.0, 1.0, 46.0, 0.4)
	s.noise(0.0, 0.3, 2200.0, 300.0, 0.9, 1.0, 0.001, 0.07)
	s.noise(0.04, 0.45, 2400.0, 6200.0, 3.0, 0.5, 0.12, 0.12)
	for part: Array in METAL:
		s.tone(0.1, 2.2, 523.0 * part[0], 521.0 * part[0], 0.5 * part[1], 0.003, 0.8 / part[0])
	return s


## Demir kuta geçer: üst üste açılan beşliler, sonda kısa bir davul.
func sword_kut() -> Synth:
	var s := Synth.new(2.6)
	for i in 5:
		var pitch: float = [196.0, 294.0, 392.0, 588.0, 784.0][i]
		s.tone(i * 0.09, 2.3 - i * 0.2, pitch, pitch * 1.003, 0.42 - i * 0.05, 0.05, 0.75)
	s.noise(0.0, 1.0, 1200.0, 5200.0, 2.5, 0.25, 0.25, 0.3)
	s.drum(0.0, 0.9, 52.0, 0.35)
	s.drum(0.42, 0.5, 60.0, 0.25)
	return s


## Koca başın yere vuruşu.
func head_thud() -> Synth:
	var s := Synth.new(0.7)
	s.drum(0.0, 1.0, 50.0, 0.22)
	s.noise(0.0, 0.12, 700.0, 180.0, 1.0, 0.9, 0.001, 0.035)
	s.noise(0.03, 0.2, 500.0, 900.0, 3.0, 0.3, 0.02, 0.05)
	return s


## Baş üstünde dönen sapan: her turda bir uğultu, gittikçe sıklaşır.
func sling_whirl() -> Synth:
	var s := Synth.new(0.95)
	var at := 0.04
	var gap := 0.24
	while at < 0.8:
		var hurry := at / 0.8
		s.noise(at, 0.2, 320.0 + hurry * 260.0, 900.0 + hurry * 700.0, 2.6, 0.55 + hurry * 0.45, 0.06, 0.035)
		at += gap
		gap *= 0.8
	return s


## Taş gözden çıkar: kayış şaklar, taş vınlar.
func sling_cast() -> Synth:
	var s := Synth.new(0.4)
	s.noise(0.0, 0.05, 3400.0, 1600.0, 1.6, 0.9, 0.001, 0.01)
	s.noise(0.01, 0.35, 1500.0, 600.0, 4.0, 0.7, 0.01, 0.1)
	s.tone(0.0, 0.1, 190.0, 90.0, 0.6, 0.001, 0.03)
	return s


## Un ufak olan taş.
func sling_stone_break() -> Synth:
	var s := Synth.new(0.35)
	s.noise(0.0, 0.05, 1800.0, 600.0, 1.1, 1.0, 0.0006, 0.012)
	s.tone(0.0, 0.1, 210.0, 90.0, 0.8, 0.001, 0.025)
	for i in 5:
		s.noise(0.05 + i * 0.045, 0.03, 2600.0 - i * 200.0, 1500.0, 5.0, 0.4 - i * 0.06, 0.001, 0.007)
	return s


## Çobanın kursaktan gelen sürü çağrısı: kısa, kırık iki hece.
func sapanci_alert() -> Synth:
	var s := Synth.new(0.7)
	s.voice(0.0, 0.2, [150.0, 210.0, 190.0], [[[520.0, 700.0], 4.0, 1.0], [[1150.0], 5.0, 0.5]], 0.9, 0.03, 0.08, 0.12, 0.15)
	s.voice(0.24, 0.4, [230.0, 185.0, 120.0], [[[760.0, 640.0, 420.0], 4.0, 1.0], [[1250.0, 1000.0], 5.0, 0.45]], 1.0, 0.04, 0.2, 0.15, 0.2)
	s.noise(0.0, 0.6, 900.0, 500.0, 1.5, 0.15, 0.04, 0.25)
	return s


func bow() -> Synth:
	var s := Synth.new(0.4)
	s.pluck(0.0, 130.0, 0.9, 0.35, 0.7, 0.95)
	s.noise(0.0, 0.25, 3200.0, 1200.0, 2.0, 0.25, 0.004, 0.06)
	return s


## Gerilen yayın gıcırtısı: giderek sıklaşan küçük kopuşlar.
func bow_draw() -> Synth:
	var s := Synth.new(0.5)
	var at := 0.0
	while at < 0.45:
		s.noise(at, 0.02, 700.0 + at * 900.0, 600.0, 6.0, 0.6 + at, 0.001, 0.005)
		at += lerpf(0.035, 0.012, at / 0.45) * s.rng.randf_range(0.7, 1.3)
	return s


# Vuruşlar dört kattan kurulur: deriyi yaran tıkırtı, gövdenin tok sesi, göğüste duyulan alçak darbe ve kuyruk.
# Ağırlık arttıkça alçak darbe derinleşir, kuyruk uzar.

func hit_1() -> Synth: return _cut(11, 1.0)
func hit_2() -> Synth: return _cut(12, 0.9)
func hit_3() -> Synth: return _cut(13, 1.12)


func _cut(random_seed: int, pitch: float) -> Synth:
	var s := Synth.new(0.3, false, random_seed)
	s.noise(0.0, 0.03, 5200.0 * pitch, 2600.0, 0.8, 1.1, 0.0006, 0.005)
	s.tone(0.0, 0.18, 230.0 * pitch, 85.0, 0.9, 0.001, 0.04)
	s.tone(0.004, 0.2, 105.0, 52.0, 0.8, 0.002, 0.055)
	s.noise(0.006, 0.12, 1500.0 * pitch, 480.0, 1.0, 0.9, 0.002, 0.026)
	s.noise(0.03, 0.2, 720.0 * pitch, 300.0, 2.2, 0.45, 0.012, 0.05)
	s.squash(1.3)
	return s


func hit_heavy_1() -> Synth: return _gash(21, 1.0)
func hit_heavy_2() -> Synth: return _gash(22, 0.88)


## Derin yarık: iki aşamalı yırtılma ve kılıcın kısa tınısı.
func _gash(random_seed: int, pitch: float) -> Synth:
	var s := Synth.new(0.62, false, random_seed)
	s.noise(0.0, 0.035, 4600.0 * pitch, 2000.0, 0.8, 1.3, 0.0006, 0.007)
	s.tone(0.0, 0.3, 190.0 * pitch, 60.0, 1.1, 0.001, 0.07)
	s.tone(0.003, 0.5, 92.0, 37.0, 1.4, 0.002, 0.13)
	s.noise(0.004, 0.2, 1400.0 * pitch, 340.0, 0.8, 1.1, 0.002, 0.04)
	for i in 4:
		s.noise(0.035 + i * 0.022 * s.rng.randf_range(0.8, 1.2), 0.05, 1900.0 * pitch - i * 280.0, 600.0, 1.8, 0.55 - i * 0.1, 0.002, 0.014)
	s.noise(0.06, 0.4, 420.0, 190.0, 1.6, 0.6, 0.02, 0.1)
	s.tone(0.0, 0.5, 1240.0 * pitch, 1225.0, 0.07, 0.001, 0.12, METAL)
	s.squash(1.7)
	return s


## Kritik vuruşun üstüne binen kat: kopan kopuz teli, göğse inen davul ve uzayan yankı.
func critical() -> Synth:
	var s := Synth.new(1.0)
	s.noise(0.0, 0.03, 6500.0, 3000.0, 0.8, 0.8, 0.0006, 0.006)
	s.drum(0.0, 1.0, 46.0, 0.24)
	s.pluck(0.008, 110.0, 0.6, 0.8, 0.95, 0.99)
	s.pluck(0.02, 146.8, 0.35, 0.8, 0.95, 0.988)
	s.noise(0.02, 0.4, 2600.0, 500.0, 1.6, 0.35, 0.004, 0.09)
	s.reverb(0.35, 0.9)
	return s


## Öldüren vuruş: çatlayan kemik ve bedenden kopan son soluk.
func kill() -> Synth:
	var s := Synth.new(0.95)
	for i in 5:
		s.noise(0.004 + i * 0.017 * s.rng.randf_range(0.7, 1.3), 0.03, 3400.0 - i * 420.0, 1300.0, 2.4, 0.9 - i * 0.13, 0.0008, 0.007)
	s.drum(0.0, 0.9, 50.0, 0.17)
	s.voice(0.05, 0.75, [130.0, 92.0, 58.0], [[[700.0, 420.0, 260.0], 4.0, 0.7], [[1500.0, 900.0], 5.0, 0.3]], 0.5, 0.05, 0.5, 0.2, 1.4)
	s.noise(0.06, 0.8, 1700.0, 380.0, 1.3, 0.3, 0.06, 0.22)
	s.reverb(0.3, 0.9)
	return s


## Boss'u bitiren vuruş: yarılan gök, peş peşe çöken davul ve sönen hömey.
func boss_kill() -> Synth:
	var s := Synth.new(3.4)
	s.noise(0.0, 0.05, 6000.0, 2200.0, 0.8, 1.2, 0.0006, 0.01)
	s.noise(0.003, 0.7, 1600.0, 180.0, 0.8, 1.0, 0.003, 0.14)
	s.drum(0.0, 1.5, 38.0, 0.55)
	s.drum(0.34, 0.7, 44.0, 0.4)
	s.drum(0.78, 0.4, 40.0, 0.45)
	s.tone(0.0, 1.8, 880.0, 868.0, 0.16, 0.001, 0.5, METAL)
	s.pluck(0.01, 73.4, 0.8, 2.2, 0.9, 0.996)
	s.voice(0.25, 2.9, [98.0, 82.0, 61.0, 49.0], [[[480.0, 300.0], 5.0, 0.8], [[1470.0, 980.0, 590.0], 14.0, 0.7]], 1.0, 0.3, 1.9, 0.02, 0.15)
	s.reverb(0.5, 2.2)
	return s


## Canı azalan alp'in kalbi: güm-güm.
func heartbeat() -> Synth:
	var s := Synth.new(0.5)
	s.tone(0.0, 0.2, 78.0, 46.0, 1.0, 0.008, 0.05)
	s.tone(0.17, 0.26, 66.0, 40.0, 0.7, 0.01, 0.06)
	s.noise(0.0, 0.06, 220.0, 120.0, 1.0, 0.18, 0.004, 0.02)
	return s


func block_1() -> Synth: return _clank(41, 1.0)
func block_2() -> Synth: return _clank(42, 0.91)


## Kalkan: demirin tınısı, altında tahtanın tok sesi.
func _clank(random_seed: int, pitch: float) -> Synth:
	var s := Synth.new(0.48, false, random_seed)
	s.noise(0.0, 0.04, 3800.0, 1600.0, 0.8, 1.1, 0.0006, 0.008)
	s.tone(0.0, 0.42, 540.0 * pitch, 520.0 * pitch, 0.45, 0.001, 0.08, METAL)
	s.tone(0.0, 0.22, 210.0 * pitch, 120.0, 0.9, 0.001, 0.045)
	s.tone(0.004, 0.28, 98.0, 58.0, 0.8, 0.002, 0.07)
	s.noise(0.01, 0.1, 900.0, 500.0, 2.0, 0.4, 0.002, 0.025)
	return s


## Peri yüzüğü kılıcı sektirir: ince, büyülü bir çınlama, altında boğuk deri.
func ring_glance() -> Synth:
	var s := Synth.new(0.9, false, 77)
	s.noise(0.0, 0.03, 6000.0, 3000.0, 0.6, 1.0, 0.0005, 0.006)
	s.tone(0.0, 0.8, 1520.0, 1490.0, 0.45, 0.0008, 0.22, METAL)
	s.tone(0.03, 0.7, 2280.0, 2300.0, 0.25, 0.002, 0.2)
	s.tone(0.0, 0.12, 140.0, 80.0, 0.7, 0.002, 0.03)
	return s


## Yutpa yutar: ıslak, derin bir yudum, ardından boğuk gurultu.
func yutpa_gulp() -> Synth:
	var s := Synth.new(1.0, false, 81)
	s.tone(0.0, 0.25, 180.0, 60.0, 0.9, 0.01, 0.1)
	s.noise(0.0, 0.2, 900.0, 300.0, 1.5, 0.7, 0.01, 0.08)
	s.tone(0.3, 0.6, 70.0, 50.0, 0.6, 0.05, 0.25)
	s.noise(0.3, 0.6, 400.0, 200.0, 2.0, 0.4, 0.05, 0.2)
	return s


## Yutpa tükürür: ıslak patlama.
func yutpa_spit() -> Synth:
	var s := Synth.new(0.6, false, 82)
	s.noise(0.0, 0.25, 2400.0, 600.0, 0.8, 1.0, 0.003, 0.08)
	s.tone(0.0, 0.2, 120.0, 220.0, 0.6, 0.005, 0.08)
	return s


## Parry: çan gibi açılan çelik, altında tek bir derin vuruş. Öteki her sesten tiz ve uzundur.
func parry() -> Synth:
	var s := Synth.new(1.5)
	s.noise(0.0, 0.04, 7200.0, 3800.0, 0.8, 1.1, 0.0005, 0.007)
	s.tone(0.0, 1.3, 1180.0, 1172.0, 0.6, 0.0008, 0.34, METAL)
	s.tone(0.0, 1.2, 1770.0, 1762.0, 0.36, 0.0008, 0.26)
	s.tone(0.002, 1.3, 2360.0, 2376.0, 0.2, 0.004, 0.3)
	s.tone(0.0, 0.2, 260.0, 95.0, 0.9, 0.001, 0.05)
	s.tone(0.003, 0.5, 88.0, 42.0, 1.1, 0.002, 0.13)
	s.noise(0.02, 0.5, 5200.0, 7800.0, 3.0, 0.12, 0.05, 0.14)
	s.reverb(0.34, 1.1)
	return s


func guard_break() -> Synth:
	var s := Synth.new(0.7)
	s.tone(0.0, 0.5, 330.0, 240.0, 0.6, 0.001, 0.12, METAL)
	s.tone(0.0, 0.5, 130.0, 48.0, 1.3, 0.001, 0.12)
	for i in 5:
		s.noise(0.02 + i * 0.035, 0.08, 2400.0 - i * 250.0, 700.0, 1.2, 0.8 - i * 0.1, 0.001, 0.02)
	return s


# --- Oyuncu

func step_earth_1() -> Synth: return _step(1, 900.0, 0.05)
func step_earth_2() -> Synth: return _step(2, 760.0, 0.06)
func step_earth_3() -> Synth: return _step(3, 1050.0, 0.045)
func step_stone_1() -> Synth: return _step(4, 2100.0, 0.02)
func step_stone_2() -> Synth: return _step(5, 1800.0, 0.024)
func step_stone_3() -> Synth: return _step(6, 2400.0, 0.018)
func hoof_1() -> Synth: return _hoof(7, 640.0)
func hoof_2() -> Synth: return _hoof(8, 560.0)
func hoof_3() -> Synth: return _hoof(15, 600.0)
func hoof_stone_1() -> Synth: return _hoof_stone(9, 1700.0)
func hoof_stone_2() -> Synth: return _hoof_stone(10, 1500.0)
func hoof_walk_1() -> Synth: return _hoof_walk(11, 600.0, false)
func hoof_walk_2() -> Synth: return _hoof_walk(12, 520.0, false)
func hoof_walk_stone_1() -> Synth: return _hoof_walk(13, 1600.0, true)
func hoof_walk_stone_2() -> Synth: return _hoof_walk(14, 1400.0, true)


## Atı çağıran ıslık: iki parmakla, yükselip inen iki uzun nota [YORUM].
func horse_whistle() -> Synth:
	var s := Synth.new(0.9, false, 91)
	s.tone(0.0, 0.3, 1750.0, 2350.0, 0.7, 0.02, 0.25)
	s.tone(0.34, 0.5, 2350.0, 1550.0, 0.8, 0.015, 0.35)
	s.noise(0.0, 0.84, 2400.0, 1800.0, 6.0, 0.12, 0.02, 0.4)
	return s


## Kişneme: göğüsten gelen bir solukla açılır, tizleşir, titreyerek iner, burun solutmasıyla kapanır.
func horse_neigh() -> Synth: return _neigh(92, 1.0, 1.7)
func horse_neigh_far() -> Synth:
	var s := _neigh(97, 0.94, 2.6)
	s.reverb(0.9, 2.2)
	return s


func _neigh(random_seed: int, pitch: float, seconds: float) -> Synth:
	var s := Synth.new(seconds, false, random_seed)
	var notes := []
	for i in 46: # Titreme: indikçe yavaşlar ve genişler
		var t := i / 45.0
		var line := lerpf(430.0, 880.0, smoothstep(0.0, 0.16, t)) if t < 0.2 else lerpf(880.0, 260.0, pow((t - 0.2) / 0.8, 1.15))
		notes.append(line * pitch * (1.0 + (0.02 + 0.11 * smoothstep(0.15, 0.6, t)) * sin(i * 2.45)))
	s.noise(0.0, 0.16, 500.0, 1200.0, 0.8, 0.35, 0.03, 0.08)
	s.voice(0.05, 1.35, notes, [[[760.0, 1150.0, 1050.0, 800.0, 560.0], 3.2, 1.0], [[1900.0, 2500.0, 2300.0, 1700.0], 4.5, 0.55], [[330.0, 420.0, 360.0, 260.0], 2.2, 0.8]], 0.95, 0.05, 0.3, 0.09, 0.16)
	s.voice(0.12, 1.2, notes.map(func(note: float) -> float: return note * 0.5), [[[300.0, 380.0, 260.0], 1.8, 1.0]], 0.4, 0.12, 0.35, 0.05, 0.1) # Göğüs
	_flutter(s, 1.28, 0.34, 0.55)
	s.reverb(0.22, 0.9)
	return s


## Dudak ve burun çırpıntısı: iri, kesik kesik hava.
func _flutter(s: Synth, at: float, duration: float, level: float) -> void:
	var beats := int(duration * 27.0)
	for i in beats:
		var fade := sin(PI * (i + 1.0) / (beats + 1.0))
		s.noise(at + i / 27.0, 0.05, 420.0 - i * 9.0, 200.0, 0.8, level * fade, 0.004, 0.017)
		s.tone(at + i / 27.0, 0.045, 105.0, 80.0, level * fade * 0.8, 0.004, 0.016)
	s.noise(at, duration, 1500.0, 700.0, 0.7, level * 0.3, 0.05, duration * 0.4)


## Burun solutması: iri göğüsten gelen hava, dudakların çırpıntısı.
func horse_snort_1() -> Synth: return _snort(93, 0.42)
func horse_snort_2() -> Synth: return _snort(98, 0.6)


func _snort(random_seed: int, duration: float) -> Synth:
	var s := Synth.new(duration + 0.35, false, random_seed)
	s.noise(0.0, 0.18, 260.0, 520.0, 0.7, 0.5, 0.06, 0.08)
	_flutter(s, 0.12, duration, 1.0)
	return s


## Dörtnaldaki soluk: adıma uyan, körük gibi iki nefes.
func horse_breath_1() -> Synth: return _horse_breath(94, 1.0)
func horse_breath_2() -> Synth: return _horse_breath(99, 0.88)


func _horse_breath(random_seed: int, pitch: float) -> Synth:
	var s := Synth.new(1.05, false, random_seed)
	for i in 2:
		s.noise(i * 0.54, 0.2, 620.0 * pitch, 900.0 * pitch, 0.9, 0.35, 0.05, 0.08)
		s.noise(0.21 + i * 0.54, 0.3, 480.0 * pitch, 210.0 * pitch, 0.7, 1.0, 0.02, 0.11)
		s.tone(0.21 + i * 0.54, 0.24, 118.0 * pitch, 84.0, 0.35, 0.02, 0.09)
	return s


func _step(random_seed: int, frequency: float, decay: float) -> Synth:
	var s := Synth.new(0.16, false, random_seed)
	s.noise(0.0, 0.14, frequency, frequency * 0.5, 0.9, 1.0, 0.003, decay)
	s.tone(0.0, 0.08, 120.0, 70.0, 0.5, 0.002, 0.02)
	s.noise(0.045, 0.1, frequency * 1.4, frequency, 1.2, 0.4, 0.004, decay * 0.7)
	return s


func jump() -> Synth:
	var s := Synth.new(0.22)
	s.noise(0.0, 0.2, 500.0, 1100.0, 1.2, 1.0, 0.03, 0.05)
	return s


func land() -> Synth:
	var s := Synth.new(0.24)
	s.tone(0.0, 0.16, 130.0, 55.0, 1.0, 0.001, 0.04)
	s.noise(0.0, 0.2, 900.0, 350.0, 0.8, 1.0, 0.002, 0.04)
	return s


func roll() -> Synth:
	var s := Synth.new(0.45)
	s.noise(0.0, 0.42, 450.0, 900.0, 1.0, 1.0, 0.1, 0.1)
	for at: float in [0.06, 0.17, 0.27]:
		s.noise(at, 0.1, 1300.0, 600.0, 1.2, 0.6, 0.004, 0.025)
	return s


func drink() -> Synth:
	var s := Synth.new(0.62)
	for i in 3:
		s.tone(i * 0.17, 0.13, 170.0 + i * 25.0, 420.0 + i * 40.0, 1.0, 0.02, 0.05, [[1.0, 1.0], [2.0, 0.3]])
		s.noise(i * 0.17, 0.1, 700.0, 1200.0, 3.0, 0.3, 0.01, 0.03)
	return s


func hurt() -> Synth:
	var s := Synth.new(0.36)
	s.voice(0.0, 0.32, [175.0, 160.0, 110.0],
			[[[750.0, 520.0], 5.0, 1.0], [[1250.0, 950.0], 6.0, 0.6], [[2500.0], 6.0, 0.2]],
			1.0, 0.012, 0.18, 0.06, 0.2)
	return s


## Ağır saldırı şarj olurken yükselen uğultu.
func charge() -> Synth:
	var s := Synth.new(0.75)
	s.voice(0.0, 0.72, [110.0, 147.0, 220.0], [[[400.0, 900.0, 1760.0], 8.0, 1.0]], 1.0, 0.3, 0.08, 0.01, 0.2)
	return s


func player_death() -> Synth:
	var s := Synth.new(3.2)
	s.drum(0.0, 0.7, 52.0, 0.5)
	s.drum(0.55, 0.45, 52.0, 0.5)
	s.voice(0.1, 2.9, [73.4, 73.4, 69.3, 55.0],
			[[[420.0, 300.0], 5.0, 1.0], [[1180.0, 880.0, 590.0], 16.0, 1.0]], 1.8, 0.5, 1.6, 0.01, 0.08)
	s.reverb(0.5, 2.0)
	return s


# --- Düşmanlar

func golge_alert() -> Synth:
	var s := Synth.new(0.9)
	s.voice(0.0, 0.85, [82.0, 105.0, 74.0], [[[380.0, 620.0, 340.0], 5.0, 1.0], [[1000.0, 800.0], 6.0, 0.4]],
			1.0, 0.12, 0.4, 0.12, 0.5)
	return s


func golge_windup() -> Synth:
	var s := Synth.new(0.4)
	s.voice(0.0, 0.38, [70.0, 95.0], [[[350.0, 600.0], 4.0, 1.0]], 1.0, 0.08, 0.1, 0.12, 0.7)
	return s


func golge_death() -> Synth:
	var s := Synth.new(1.1)
	s.voice(0.0, 0.7, [120.0, 90.0, 50.0], [[[600.0, 320.0], 4.0, 1.0], [[1200.0, 700.0], 6.0, 0.4]],
			1.0, 0.02, 0.5, 0.15, 0.5)
	s.noise(0.15, 0.95, 700.0, 3200.0, 1.6, 0.12, 0.25, 0.25) # Dağılan gölge
	return s


func okcu_alert() -> Synth:
	var s := Synth.new(0.6)
	for i in 3:
		s.voice(i * 0.15, 0.16, [210.0 + i * 25.0, 150.0], [[[900.0, 1300.0], 6.0, 1.0], [[2300.0], 6.0, 0.4]],
				1.0, 0.01, 0.07, 0.2, 0.3)
	return s


func kurt_alert() -> Synth:
	var s := Synth.new(0.95)
	_growl(s, 0.0, 0.6)
	s.voice(0.55, 0.22, [190.0, 320.0, 160.0], [[[700.0, 1200.0, 600.0], 3.0, 1.0], [[2100.0], 4.0, 0.4]],
			1.8, 0.01, 0.1, 0.2, 0.4)
	return s


func kurt_windup() -> Synth:
	var s := Synth.new(0.45)
	_growl(s, 0.0, 0.42)
	return s


func kurt_death() -> Synth:
	var s := Synth.new(0.7)
	s.voice(0.0, 0.6, [420.0, 640.0, 360.0, 220.0], [[[900.0, 1300.0, 700.0], 4.0, 1.0], [[2400.0], 5.0, 0.3]],
			1.0, 0.015, 0.3, 0.05, 0.15)
	return s


func _growl(s: Synth, at: float, duration: float) -> void:
	s.voice(at, duration, [52.0, 66.0, 58.0], [[[420.0, 560.0], 2.5, 1.0], [[1500.0], 3.0, 0.5]],
			1.0, 0.08, 0.12, 0.35, 0.9)


## Kütüğün çatırdayarak doğrulması ve kovuktan gelen uğultu.
func arcura_alert() -> Synth:
	var s := Synth.new(1.2)
	_creak(s, 0.0, 0.6, 1.0)
	s.voice(0.2, 0.95, [58.0, 74.0, 52.0], [[[260.0, 480.0, 240.0], 6.0, 1.0], [[900.0, 700.0], 8.0, 0.4]], 1.6, 0.2, 0.4, 0.06, 0.4)
	return s


func arcura_windup() -> Synth:
	var s := Synth.new(0.55)
	_creak(s, 0.0, 0.5, 1.0)
	return s


func arcura_death() -> Synth:
	var s := Synth.new(1.3)
	s.voice(0.0, 1.0, [90.0, 60.0, 38.0], [[[480.0, 220.0], 5.0, 1.0], [[1000.0, 600.0], 7.0, 0.4]], 1.4, 0.03, 0.6, 0.08, 0.4)
	for i in 9:
		s.noise(0.05 + i * 0.08 + s.rng.randf() * 0.04, 0.07, s.rng.randf_range(500.0, 1600.0), 400.0, 2.5, 0.7 - i * 0.05, 0.001, 0.016)
	return s


## Kazancı: öksüren, hırıldayan ihtiyar.
func kazanci_alert() -> Synth:
	var s := Synth.new(1.0)
	s.voice(0.0, 0.25, [150.0, 120.0], [[[520.0, 700.0], 4.0, 1.0], [[1500.0, 1200.0], 5.0, 0.5]],
			1.0, 0.01, 0.08, 0.35, 0.35)
	s.voice(0.32, 0.55, [135.0, 160.0, 95.0], [[[600.0, 820.0, 420.0], 4.0, 1.0], [[1400.0, 1000.0], 6.0, 0.4]],
			0.9, 0.04, 0.25, 0.3, 0.3)
	return s


func kazanci_windup() -> Synth:
	var s := Synth.new(0.45)
	s.voice(0.0, 0.42, [110.0, 140.0], [[[480.0, 760.0], 4.0, 1.0]], 1.0, 0.1, 0.1, 0.4, 0.5)
	return s


func kazanci_death() -> Synth:
	var s := Synth.new(1.3)
	s.voice(0.0, 0.8, [160.0, 120.0, 70.0], [[[700.0, 420.0], 4.0, 1.0], [[1300.0, 800.0], 6.0, 0.4]],
			1.0, 0.02, 0.5, 0.35, 0.4)
	s.tone(0.6, 0.7, 210.0, 205.0, 0.35, 0.002, 0.5, METAL) # Yere düşen kazan
	s.noise(0.2, 1.0, 700.0, 3200.0, 1.6, 0.12, 0.25, 0.25)
	return s


## Kazandan dökülen kaynar çorba: şıpırtı ve cızırtı.
func broth_pour() -> Synth:
	var s := Synth.new(1.2, false, 71)
	s.noise(0.0, 1.1, 500.0, 260.0, 1.2, 0.8, 0.04, 0.6)
	s.noise(0.05, 1.1, 3500.0, 5200.0, 2.0, 0.35, 0.1, 0.8)
	for i in 9:
		var at := 0.05 + s.rng.randf() * 0.8
		var pitch := s.rng.randf_range(300.0, 700.0)
		s.tone(at, 0.06, pitch, pitch * 1.8, 0.25, 0.002, 0.03)
	return s


func broth_sizzle() -> Synth:
	var s := Synth.new(0.8, false, 72)
	s.noise(0.0, 0.8, 4200.0, 3800.0, 1.5, 1.0, 0.05, 0.5)
	for i in 6:
		var pitch := s.rng.randf_range(400.0, 900.0)
		s.tone(s.rng.randf() * 0.6, 0.05, pitch, pitch * 1.6, 0.3, 0.002, 0.03)
	return s


## Gerilen odun: sıklaşıp seyrelen küçük kopuşlar.
func _creak(s: Synth, at: float, duration: float, level: float) -> void:
	var t := 0.0
	while t < duration:
		var pitch := lerpf(320.0, 620.0, sin(t / duration * PI))
		s.noise(at + t, 0.03, pitch * s.rng.randf_range(0.9, 1.1), pitch, 7.0, level * s.rng.randf_range(0.5, 1.0), 0.001, 0.009)
		t += lerpf(0.04, 0.014, sin(t / duration * PI))


# --- Tuzaklar

func trap_snap() -> Synth:
	var s := Synth.new(0.5)
	s.tone(0.0, 0.45, 740.0, 720.0, 0.5, 0.001, 0.08, METAL)
	s.noise(0.0, 0.05, 3200.0, 1200.0, 0.8, 0.9, 0.001, 0.012)
	s.tone(0.0, 0.15, 200.0, 80.0, 0.8, 0.001, 0.04)
	s.tone(0.07, 0.3, 980.0, 970.0, 0.15, 0.001, 0.05, METAL)
	return s


func log_creak() -> Synth:
	var s := Synth.new(0.9)
	_creak(s, 0.0, 0.45, 0.6)
	s.noise(0.3, 0.6, 220.0, 500.0, 1.2, 0.5, 0.25, 0.12)
	return s


func log_fall() -> Synth:
	var s := Synth.new(0.9)
	s.drum(0.0, 1.0, 62.0, 0.16)
	s.noise(0.0, 0.2, 900.0, 260.0, 1.0, 0.8, 0.001, 0.05)
	s.drum(0.2, 0.35, 74.0, 0.1)
	_creak(s, 0.25, 0.3, 0.25)
	return s


func root_grow() -> Synth:
	var s := Synth.new(1.6)
	_creak(s, 0.0, 1.1, 0.8)
	_creak(s, 0.2, 0.8, 0.5)
	s.noise(0.0, 1.2, 180.0, 520.0, 1.4, 0.6, 0.5, 0.2)
	s.drum(1.1, 0.5, 58.0, 0.12)
	return s


## Otağın ardındaki yarık: dipten gelen uzun soluk, üstünde gerilen köklerin çıtırtısı.
func yarik_soluk_1() -> Synth: return _rift_sigh(71, 1.0, [0.15, 0.55, 0.62, 1.9])
func yarik_soluk_2() -> Synth: return _rift_sigh(72, 0.86, [0.4, 1.3, 1.42, 2.3])


func _rift_sigh(random_seed: int, pitch: float, cracks: Array) -> Synth:
	var s := Synth.new(3.6, false, random_seed)
	s.noise(0.0, 1.3, 240.0 * pitch, 560.0 * pitch, 1.5, 0.55, 0.7, 0.3) # Alır
	s.noise(1.35, 1.7, 520.0 * pitch, 170.0 * pitch, 1.3, 0.9, 0.3, 0.7) # Verir
	s.tone(1.35, 1.6, 74.0 * pitch, 52.0 * pitch, 0.3, 0.3, 0.6)
	_creak(s, 0.1, 0.7, 0.3)
	for at: float in cracks:
		s.noise(at, 0.06, 1700.0 * pitch, 600.0, 1.6, 0.5, 0.001, 0.016)
		s.tone(at, 0.07, 300.0 * pitch, 150.0, 0.3, 0.001, 0.02)
	s.reverb(0.4, 2.0)
	return s


func plank_crack() -> Synth:
	var s := Synth.new(0.6)
	for at: float in [0.0, 0.13, 0.2, 0.42]:
		s.noise(at, 0.09, 1500.0, 500.0, 1.4, 0.9, 0.001, 0.02)
		s.tone(at, 0.08, 260.0, 140.0, 0.5, 0.001, 0.02)
	return s


## Ormanın içinde kırılan kuru dal: tek çatırtı, ardında ağaçların boğuk yankısı.
func dal_kirilma() -> Synth:
	var s := Synth.new(1.5)
	s.noise(0.0, 0.05, 2600.0, 900.0, 1.6, 1.0, 0.001, 0.02)
	s.tone(0.0, 0.09, 420.0, 170.0, 0.6, 0.001, 0.03)
	s.noise(0.07, 0.04, 1800.0, 700.0, 1.4, 0.5, 0.001, 0.02)
	for i in 4:
		s.noise(0.19 + i * 0.14, 0.12, 700.0 - i * 110.0, 260.0, 1.2, 0.2 / (i + 1.0), 0.01, 0.08)
	return s


# --- Albastı

func albasti_scream() -> Synth:
	var s := Synth.new(2.6)
	for detune: float in [1.0, 1.06, 1.49]:
		s.voice(0.0, 1.7, [310.0 * detune, 720.0 * detune, 820.0 * detune, 690.0 * detune, 280.0 * detune],
				[[[800.0, 1400.0, 1500.0, 900.0], 3.0, 1.0], [[2600.0, 3100.0], 5.0, 0.8]],
				0.6, 0.12, 0.7, 0.07, 0.35)
	s.drum(0.0, 0.25, 42.0, 0.6)
	s.reverb(0.6, 2.0)
	return s


func albasti_windup() -> Synth:
	var s := Synth.new(0.5)
	s.voice(0.0, 0.46, [260.0, 390.0], [[[900.0, 1700.0], 4.0, 1.0], [[2900.0], 6.0, 0.5]],
			1.0, 0.2, 0.08, 0.12, 0.9)
	return s


func albasti_rise() -> Synth:
	var s := Synth.new(0.9)
	s.noise(0.0, 0.85, 250.0, 2200.0, 2.0, 0.6, 0.4, 0.2)
	s.voice(0.0, 0.8, [180.0, 520.0], [[[700.0, 1800.0], 5.0, 1.0]], 1.0, 0.3, 0.2, 0.06, 0.6)
	return s


func albasti_slam() -> Synth:
	var s := Synth.new(1.3)
	s.drum(0.0, 1.4, 40.0, 0.32)
	s.noise(0.0, 0.7, 1300.0, 180.0, 0.7, 1.6, 0.001, 0.14)
	for i in 7:
		s.noise(0.08 + i * 0.06 + s.rng.randf() * 0.03, 0.08, 1500.0, 700.0, 2.0, 0.5 - i * 0.05, 0.001, 0.02)
	s.squash(2.0)
	s.reverb(0.35, 1.2)
	return s


func albasti_vanish() -> Synth:
	var s := Synth.new(0.6)
	s.noise(0.0, 0.28, 600.0, 3600.0, 3.0, 1.0, 0.2, 0.05)
	s.noise(0.25, 0.3, 3600.0, 500.0, 3.0, 1.0, 0.02, 0.1)
	return s


## Dönüşüm: eklem yerinden çıkar. Islak bir çıtırtı, tok kırılma, ardından ufak kıymıklar.
func kemik_kirilma() -> Synth:
	var s := Synth.new(0.7)
	for i in 4:
		s.noise(i * 0.028, 0.03, 2600.0 - i * 300.0, 1100.0, 1.6, 0.5 + i * 0.12, 0.001, 0.008)
	s.noise(0.12, 0.09, 1900.0, 420.0, 1.1, 1.3, 0.001, 0.022)
	s.tone(0.12, 0.13, 210.0, 92.0, 1.0, 0.001, 0.035)
	s.tone(0.125, 0.06, 760.0, 560.0, 0.5, 0.001, 0.014)
	for i in 5:
		s.noise(0.2 + i * 0.045 + fposmod(i * 0.61, 1.0) * 0.03, 0.03, 1500.0 - i * 130.0, 700.0, 1.6, 0.34 - i * 0.05, 0.001, 0.009)
	s.squash(1.8)
	s.reverb(0.22, 0.7)
	return s


func giysi_yirtik() -> Synth:
	var s := Synth.new(0.8)
	for i in 14:
		s.noise(i * 0.026 + fposmod(i * 0.37, 1.0) * 0.012, 0.05, 1500.0 + i * 160.0, 900.0 + i * 90.0, 1.0, 0.5 + 0.4 * sin(i * 0.7), 0.002, 0.016)
	s.noise(0.36, 0.3, 2600.0, 500.0, 1.0, 0.5, 0.004, 0.07)
	return s


## Bedeni kendi kendine kırılırken boğazından çıkan inilti; kesik kesik yükselir.
func albasti_yarilma() -> Synth:
	var s := Synth.new(2.1)
	for detune: float in [1.0, 1.06]:
		s.voice(0.0, 0.55, [150.0 * detune, 190.0 * detune, 140.0 * detune], [[[600.0, 900.0], 4.0, 1.0], [[2300.0], 6.0, 0.3]], 0.9, 0.08, 0.2, 0.09, 0.6)
		s.voice(0.62, 0.5, [190.0 * detune, 260.0 * detune, 170.0 * detune], [[[700.0, 1100.0], 4.0, 1.0], [[2500.0], 6.0, 0.4]], 0.9, 0.04, 0.2, 0.11, 0.6)
		s.voice(1.2, 0.7, [240.0 * detune, 380.0 * detune, 150.0 * detune], [[[800.0, 1400.0, 700.0], 4.0, 1.0], [[2800.0], 6.0, 0.5]], 0.9, 0.04, 0.3, 0.13, 0.6)
	s.reverb(0.4, 1.4)
	return s


## Saç kabarır: ipek gibi yükselen hışırtı, altında ağır bir uğultu; sonunda gergin urgan sesi.
func sac_kabarma() -> Synth:
	var s := Synth.new(2.2)
	s.noise(0.0, 1.7, 300.0, 2600.0, 1.4, 0.7, 0.9, 0.3)
	s.voice(0.1, 1.7, [62.0, 74.0, 98.0], [[[300.0, 700.0], 5.0, 1.0], [[1500.0, 2400.0], 9.0, 0.6]], 1.0, 0.5, 0.4, 0.02, 0.2)
	for i in 9:
		s.noise(0.25 + i * 0.15, 0.09, 900.0 + i * 130.0, 1500.0 + i * 150.0, 5.0, 0.3 + i * 0.03, 0.02, 0.03)
	s.reverb(0.5, 1.6)
	return s


## Yumak çözülür: gevşeyen teller, altında sönen tek bir ninni sesi.
func yumak_cozulme() -> Synth:
	var s := Synth.new(4.0)
	for i in 16:
		s.noise(0.2 + i * 0.17 - i * i * 0.002, 0.14, 2100.0 - i * 90.0, 700.0, 2.4, 0.34 - i * 0.012, 0.02, 0.05)
	s.voice(0.7, 2.6, [294.0, 330.0, 294.0, 262.0, 220.0], [[[600.0, 800.0, 500.0], 6.0, 1.0], [[2400.0], 8.0, 0.2]], 0.5, 0.4, 1.2, 0.03, 0.25)
	s.reverb(0.6, 2.2)
	return s


## Bir can saçtan kurtulur: ince, uzak bir çınlama.
func can_kurtulur() -> Synth:
	var s := Synth.new(1.3)
	s.tone(0.0, 1.1, 880.0, 884.0, 0.6, 0.004, 0.32)
	s.tone(0.03, 0.9, 1320.0, 1326.0, 0.3, 0.004, 0.22)
	s.noise(0.0, 0.5, 1800.0, 4200.0, 2.0, 0.12, 0.1, 0.12)
	s.reverb(0.5, 1.6)
	return s


func albasti_summon() -> Synth:
	var s := Synth.new(1.6)
	for i in 3:
		var ratio := 1.0 + i * 0.5
		s.voice(i * 0.2, 1.0, [147.0 * ratio, 139.0 * ratio],
				[[[500.0, 1100.0, 600.0], 8.0, 1.0], [[2300.0], 8.0, 0.4]], 0.7, 0.25, 0.4, 0.04, 0.7)
	s.reverb(0.6, 1.6)
	return s


func albasti_death() -> Synth:
	var s := Synth.new(3.6)
	for detune: float in [1.0, 1.335]:
		s.voice(0.0, 2.6, [780.0 * detune, 640.0 * detune, 400.0 * detune, 150.0 * detune, 70.0 * detune],
				[[[1500.0, 1000.0, 500.0], 3.0, 1.0], [[3000.0, 1800.0], 5.0, 0.6]], 0.7, 0.03, 1.4, 0.08, 0.4)
	s.noise(0.6, 2.4, 500.0, 4200.0, 1.5, 0.15, 0.8, 0.6)
	s.drum(0.0, 0.3, 42.0, 0.6)
	s.reverb(0.6, 2.4)
	return s


## Bakır yarmak: iki kısa, ince çınlama.
func yarmak() -> Synth:
	var s := Synth.new(0.3)
	for hit: Array in [[0.0, 2650.0, 0.6], [0.05, 3480.0, 0.45]]:
		s.tone(hit[0], 0.22, hit[1], hit[1] * 0.995, hit[2], 0.002, 0.2)
	return s


## Suyla: birbirine değen ay ve güneş kırıkları; cam gibi, soğuk.
func suyla_alert() -> Synth:
	var s := Synth.new(1.6, false, 81)
	for i in 6:
		s.tone(0.02 + i * 0.07, 1.0, 880.0 * (1.0 + i * 0.26), 870.0 * (1.0 + i * 0.26), 0.5 - i * 0.05)
	s.voice(0.1, 0.8, [210.0, 280.0, 190.0], [[[700.0, 1100.0, 600.0], 4.0, 1.0], [[2400.0], 6.0, 0.4]], 0.5, 0.08, 0.5, 0.1, 0.3)
	s.reverb(0.35, 1.4)
	return s


func suyla_chime() -> Synth:
	var s := Synth.new(0.7, false, 82)
	for i in 4:
		s.tone(i * 0.05, 0.4, 1320.0 + i * 410.0, 1300.0 + i * 410.0, 0.5)
	s.noise(0.0, 0.3, 5200.0, 7000.0, 3.0, 0.2, 0.05, 0.15)
	return s


## Göz doluyor: yükselen ince ses, bitince vuruş gelir.
func suyla_gaze() -> Synth:
	var s := Synth.new(1.0, false, 83)
	s.tone(0.0, 0.95, 320.0, 1480.0, 0.6)
	s.tone(0.0, 0.95, 484.0, 2230.0, 0.35)
	s.noise(0.3, 0.65, 2400.0, 6800.0, 2.4, 0.25, 0.5, 0.1)
	return s


func suyla_ray() -> Synth:
	var s := Synth.new(0.9, false, 84)
	s.noise(0.0, 0.35, 6000.0, 700.0, 1.0, 1.0, 0.002, 0.13)
	s.tone(0.0, 0.5, 1480.0, 240.0, 0.7)
	s.drum(0.0, 0.7, 90.0, 0.16)
	s.reverb(0.25, 0.8)
	return s


## Kırıklar yere saçılır.
func suyla_death() -> Synth:
	var s := Synth.new(1.6, false, 85)
	s.noise(0.0, 0.2, 5200.0, 2600.0, 1.4, 1.0, 0.001, 0.07)
	for i in 14:
		s.tone(0.04 + i * 0.055 * (1.0 + i * 0.03), 0.3, 1100.0 + (i * 677) % 1900, 1080.0 + (i * 677) % 1900, 0.5 - i * 0.03)
	s.reverb(0.3, 1.2)
	return s


## Gök Dilli: demir miğferin içinden gelen boğuk böğürme, ıslak dil.
func gok_dilli_alert() -> Synth:
	var s := Synth.new(1.4, false, 86)
	s.voice(0.0, 1.0, [62.0, 92.0, 80.0, 50.0], [[[380.0, 620.0, 420.0], 4.0, 1.0], [[1300.0, 1700.0], 6.0, 0.4]], 1.0, 0.05, 0.6, 0.25, 0.5)
	s.noise(0.1, 0.5, 1700.0, 700.0, 2.6, 0.35, 0.05, 0.2)
	s.reverb(0.25, 1.0)
	return s


func dil_gather() -> Synth:
	var s := Synth.new(0.7, false, 87)
	for i in 7:
		s.noise(0.02 + i * 0.075, 0.07, 500.0 + i * 90.0, 1500.0 + i * 120.0, 3.2, 0.8, 0.01, 0.03)
	s.voice(0.0, 0.6, [70.0, 118.0], [[[300.0, 720.0], 4.0, 1.0]], 0.5, 0.15, 0.1, 0.3, 0.5)
	return s


func dil_lash() -> Synth:
	var s := Synth.new(0.6, false, 88)
	s.noise(0.0, 0.18, 500.0, 3600.0, 1.4, 1.0, 0.02, 0.07)
	s.noise(0.11, 0.2, 2600.0, 420.0, 1.6, 0.9, 0.002, 0.06)
	s.drum(0.11, 0.6, 110.0, 0.09)
	return s


func gok_dilli_death() -> Synth:
	var s := Synth.new(1.6, false, 89)
	s.voice(0.0, 0.8, [104.0, 78.0, 42.0], [[[520.0, 380.0, 260.0], 4.0, 1.0]], 1.0, 0.03, 0.6, 0.3, 0.7)
	for at: float in [0.55, 0.72, 0.8]:
		s.drum(at, 0.8, 70.0, 0.18)
		s.noise(at, 0.3, 2100.0, 900.0, 3.0, 0.4, 0.001, 0.1)
	return s


## Puranın sesi: koç melemesiyle gök gürlemesi arası.
func pura_alert() -> Synth:
	var s := Synth.new(1.5, false, 12)
	s.voice(0.0, 0.7, [150.0, 172.0, 160.0, 118.0], [[[620.0, 760.0, 520.0], 4.0, 1.0], [[1500.0, 1300.0], 6.0, 0.5]], 0.9, 0.04, 0.7, 0.1, 0.22)
	for i in 4:
		s.noise(0.1 + i * 0.17, 0.6, 190.0 - i * 14.0, 70.0, 0.9, 0.9 - i * 0.15, 0.03, 0.26)
	s.reverb(0.3, 1.2)
	return s


## Toynağın dala iki vuruşu, arasında çatırdayan kıvılcım.
func pura_stamp() -> Synth:
	var s := Synth.new(0.9, false, 13)
	for at: float in [0.18, 0.5]:
		s.drum(at, 0.9, 74.0, 0.14)
		s.noise(at, 0.16, 900.0, 300.0, 1.2, 0.5, 0.002, 0.06)
		s.noise(at + 0.02, 0.2, 5200.0, 3000.0, 3.0, 0.22, 0.002, 0.08)
	return s


func pura_death() -> Synth:
	var s := Synth.new(1.6, false, 14)
	s.voice(0.0, 0.9, [165.0, 140.0, 104.0, 78.0], [[[600.0, 480.0, 360.0], 4.0, 1.0]], 0.9, 0.04, 0.8, 0.12, 0.35)
	s.noise(0.3, 1.0, 160.0, 60.0, 0.9, 0.7, 0.05, 0.4)
	s.drum(0.55, 0.7, 58.0, 0.24)
	return s


## Sincabın çıtırtısı: hızlanan diş tıkırtısı.
## Aşçılar: demir kepçe, kaynar çorba, savrulan kazan, tahtaya inen satır.
func kazanci_hook() -> Synth:
	var s := Synth.new(0.5, false, 71)
	s.noise(0.0, 0.16, 500.0, 1700.0, 1.6, 1.0, 0.02, 0.07)
	s.noise(0.2, 0.2, 1500.0, 420.0, 1.8, 0.8, 0.03, 0.09)
	s.tone(0.0, 0.3, 610.0, 590.0, 0.2)
	return s


func kazanci_clank() -> Synth:
	var s := Synth.new(0.6, false, 72)
	_anvil(s, 0.0, 330.0, 0.8, 0.3)
	s.drum(0.0, 0.8, 92.0, 0.16)
	return s


func kazanci_splash() -> Synth:
	var s := Synth.new(0.9, false, 73)
	s.noise(0.0, 0.3, 700.0, 2200.0, 1.0, 1.0, 0.03, 0.14)
	s.noise(0.12, 0.7, 5200.0, 3000.0, 1.4, 0.5, 0.06, 0.3)
	for i in 6:
		s.tone(0.1 + i * 0.05, 0.05, 420.0 + (i * 5 % 4) * 120.0, 760.0, 0.3)
	return s


func asci_chain() -> Synth:
	var s := Synth.new(0.7, false, 74)
	for i in 8:
		var at := i * 0.08
		s.tone(at, 0.05, 900.0 + (i * 7 % 5) * 130.0, 840.0, 0.4)
	s.noise(0.0, 0.65, 180.0, 300.0, 2.0, 0.8, 0.2, 0.2)
	return s


func asci_whirl() -> Synth:
	var s := Synth.new(0.8, false, 75)
	for turn in 2:
		s.noise(turn * 0.21, 0.24, 260.0, 900.0, 1.2, 1.0, 0.07, 0.1)
		_anvil(s, turn * 0.21 + 0.03, 175.0, 0.25, 0.3)
	return s


func asci_chop() -> Synth:
	var s := Synth.new(0.45, false, 76)
	s.noise(0.0, 0.08, 2400.0, 900.0, 1.3, 1.0, 0.004, 0.03)
	s.drum(0.05, 1.0, 120.0, 0.12)
	s.tone(0.05, 0.2, 1240.0, 1220.0, 0.2)
	return s


## Kulaklı: yarasa gibi şaklayan dil, yere inen kemik.
func kulakli_click() -> Synth:
	var s := Synth.new(0.65, false, 61)
	for i in 7:
		var at := 0.02 + i * 0.075 - i * i * 0.004
		s.tone(at, 0.025, 1500.0 + i * 90.0, 700.0, 0.8)
		s.noise(at, 0.02, 3600.0, 1800.0, 3.0, 0.7, 0.001, 0.008)
	return s


func kulakli_draw() -> Synth:
	var s := Synth.new(0.7, false, 62)
	s.voice(0.0, 0.66, [58.0, 92.0], [[[260.0, 520.0], 4.0, 1.0], [[1200.0], 6.0, 0.3]], 1.0, 0.25, 0.1, 0.3, 0.8)
	return s


func kulakli_pound() -> Synth:
	var s := Synth.new(1.0, false, 63)
	s.drum(0.0, 1.2, 40.0, 0.4)
	s.noise(0.0, 0.06, 1900.0, 700.0, 1.4, 0.8, 0.001, 0.02)
	s.noise(0.03, 0.8, 420.0, 130.0, 1.2, 0.8, 0.01, 0.35)
	return s


## Temir Kan: örse inen çekiç, sürtünen levha, zincir. İçinde konuşan bir ağız yoktur.
func _anvil(s: Synth, at: float, pitch: float, level: float, ring: float) -> void:
	for part: Array in METAL:
		s.tone(at, ring * part[1], pitch * part[0], pitch * part[0] * 0.995, level * part[1])
	s.noise(at, 0.05, 3200.0, 900.0, 1.2, level, 0.001, 0.02)


func temir_alert() -> Synth:
	var s := Synth.new(1.6, false, 51)
	_anvil(s, 0.0, 196.0, 0.8, 0.9)
	_anvil(s, 0.34, 147.0, 1.0, 1.1)
	s.drum(0.34, 1.0, 44.0, 0.4)
	s.noise(0.5, 0.9, 260.0, 120.0, 2.0, 0.5, 0.2, 0.5)
	return s


func temir_groan() -> Synth:
	var s := Synth.new(0.7, false, 52)
	for i in 5:
		s.noise(i * 0.11, 0.13, 900.0 - i * 90.0, 420.0, 6.0, 0.8, 0.02, 0.06)
	s.tone(0.0, 0.6, 78.0, 58.0, 0.6)
	return s


func temir_stomp() -> Synth:
	var s := Synth.new(1.0, false, 53)
	s.drum(0.0, 1.2, 36.0, 0.45)
	_anvil(s, 0.0, 110.0, 0.5, 0.4)
	s.noise(0.02, 0.5, 700.0, 160.0, 1.0, 0.7, 0.003, 0.22)
	return s


func temir_chain() -> Synth:
	var s := Synth.new(0.95, false, 54)
	for i in 14:
		var at := i * 0.062 + (i % 3) * 0.008
		s.tone(at, 0.05, 1500.0 + (i * 7 % 5) * 210.0, 1300.0, 0.45)
		s.noise(at, 0.03, 4200.0, 2200.0, 2.0, 0.5, 0.001, 0.012)
	for turn in 3: # Başının üstünde dönen ağırlık
		s.noise(turn * 0.3, 0.28, 240.0, 520.0, 1.6, 0.7, 0.12, 0.1)
	return s


func temir_throw() -> Synth:
	var s := Synth.new(0.7, false, 55)
	s.noise(0.0, 0.4, 300.0, 1100.0, 1.2, 1.0, 0.04, 0.2)
	for i in 9:
		s.tone(0.03 + i * 0.045, 0.05, 1700.0 - i * 60.0, 1400.0, 0.4)
	return s


func temir_clang() -> Synth:
	var s := Synth.new(0.9, false, 56)
	_anvil(s, 0.0, 233.0, 1.0, 0.6)
	s.drum(0.0, 0.9, 58.0, 0.2)
	return s


func temir_death() -> Synth:
	var s := Synth.new(2.2, false, 57)
	for i in 6: # Levhalar birer birer yere düşer
		_anvil(s, [0.0, 0.22, 0.5, 0.66, 0.95, 1.3][i], [220.0, 165.0, 247.0, 139.0, 185.0, 98.0][i], 1.0 - i * 0.1, 0.5 + i * 0.1)
	s.drum(1.3, 1.3, 34.0, 0.6)
	return s


## Aldaçı: kirli, gevşemiş bir davula tek vuruş, ardında soluksuz bir ağız.
func aldaci_alert() -> Synth:
	var s := Synth.new(1.4, false, 41)
	s.drum(0.0, 0.9, 41.0, 0.5)
	s.rattle(0.02, 0.35, 0.3)
	s.voice(0.2, 1.1, [104.0, 98.0, 110.0], [[[300.0, 260.0], 9.0, 1.0], [[1900.0, 1500.0], 9.0, 0.35]], 0.7, 0.35, 0.5, 0.05, 0.8)
	return s


func aldaci_point() -> Synth:
	var s := Synth.new(0.8, false, 42)
	s.voice(0.0, 0.75, [92.0, 124.0], [[[280.0, 640.0], 8.0, 1.0], [[2100.0], 8.0, 0.3]], 0.8, 0.3, 0.12, 0.06, 0.9)
	return s


func aldaci_send() -> Synth:
	var s := Synth.new(0.9, false, 43)
	s.noise(0.0, 0.8, 900.0, 300.0, 1.6, 0.8, 0.03, 0.4)
	s.voice(0.0, 0.7, [230.0, 150.0], [[[820.0, 420.0], 7.0, 1.0]], 0.7, 0.02, 0.4, 0.14, 0.6)
	return s


func aldaci_gasp() -> Synth:
	var s := Synth.new(0.7, false, 44)
	s.noise(0.0, 0.66, 500.0, 2600.0, 2.0, 1.0, 0.45, 0.08)
	return s


func aldaci_scream() -> Synth:
	var s := Synth.new(1.2, false, 45)
	for i in 4: # Örtünün içindekiler birlikte bağırır
		s.voice(i * 0.03, 0.8, [310.0 + i * 74.0, 390.0 + i * 61.0, 190.0 + i * 40.0], [[[900.0 + i * 160.0, 1300.0], 5.0, 1.0], [[2600.0], 6.0, 0.5]], 0.5, 0.01, 0.4, 0.2, 0.6)
	s.drum(0.0, 0.8, 46.0, 0.4)
	s.reverb(0.35, 1.2)
	return s


func aldaci_death() -> Synth:
	var s := Synth.new(1.4, false, 46)
	s.voice(0.0, 0.9, [170.0, 96.0], [[[600.0, 240.0], 8.0, 1.0]], 0.9, 0.02, 0.6, 0.08, 0.9)
	s.noise(0.3, 0.9, 800.0, 200.0, 1.4, 0.5, 0.1, 0.5) # Boşalan örtü
	return s


## Yek: tırnakların taşa seri tıkırtısı, boğazdan gelen kuru bir hırıltı.
func yek_alert() -> Synth:
	var s := Synth.new(0.9, false, 31)
	for i in 11:
		var at := 0.02 + i * 0.045 + (i % 3) * 0.012
		s.noise(at, 0.03, 2600.0 - (i % 4) * 300.0, 900.0, 2.4, 0.7, 0.001, 0.014)
	s.voice(0.28, 0.55, [96.0, 150.0, 70.0], [[[520.0, 900.0, 420.0], 4.0, 1.0], [[2200.0, 1500.0], 6.0, 0.5]], 0.9, 0.04, 0.3, 0.35, 0.9)
	return s


func yek_hiss() -> Synth:
	var s := Synth.new(0.55, false, 32)
	s.noise(0.0, 0.5, 1200.0, 3600.0, 1.4, 0.9, 0.22, 0.2)
	s.voice(0.05, 0.42, [70.0, 118.0], [[[460.0, 980.0], 4.0, 1.0]], 0.6, 0.12, 0.12, 0.4, 0.9)
	return s


func yek_click() -> Synth:
	var s := Synth.new(0.25, false, 33)
	for i in 4:
		s.noise(0.005 + i * 0.028, 0.03, 2400.0, 700.0, 2.2, 0.9, 0.001, 0.012)
	return s


func yek_death() -> Synth:
	var s := Synth.new(1.0, false, 34)
	s.voice(0.0, 0.55, [260.0, 340.0, 110.0], [[[900.0, 1500.0, 500.0], 4.0, 1.0], [[2700.0], 6.0, 0.5]], 1.0, 0.01, 0.35, 0.4, 0.8)
	for i in 7:
		s.noise(0.45 + i * 0.05 * (1.0 + i * 0.12), 0.03, 2200.0, 600.0, 2.0, 0.6 - i * 0.07, 0.001, 0.014)
	return s


func tiyin_chatter() -> Synth:
	var s := Synth.new(0.7, false, 15)
	for i in 9:
		s.tone(0.02 + i * 0.062, 0.04, 2100.0 + (i % 3) * 260.0, 1300.0, 0.7)
		s.noise(0.02 + i * 0.062, 0.03, 4200.0, 2600.0, 2.0, 0.5, 0.001, 0.015)
	return s


func tiyin_death() -> Synth:
	var s := Synth.new(0.8, false, 16)
	s.tone(0.0, 0.4, 2300.0, 620.0, 0.7)
	s.noise(0.1, 0.5, 2600.0, 500.0, 1.2, 0.6, 0.02, 0.2)
	return s


func cone_burst() -> Synth:
	var s := Synth.new(0.5, false, 17)
	s.noise(0.0, 0.14, 1700.0, 500.0, 1.0, 1.0, 0.001, 0.05)
	for i in 5:
		s.noise(0.05 + i * 0.05, 0.05, 4600.0, 3000.0, 3.0, 0.4, 0.001, 0.02)
	return s


## Yılanın tıslaması: kuru kabuk hışırtısıyla başlar, yükselir.
func abirga_hiss() -> Synth:
	var s := Synth.new(1.1, false, 18)
	s.noise(0.0, 0.3, 1500.0, 2200.0, 1.4, 0.4, 0.05, 0.12)
	s.noise(0.15, 0.85, 3800.0, 6200.0, 1.8, 0.9, 0.25, 0.3)
	return s


## Abırga'nın kuyruğu: havayı yaran uğultu, dala inen tok kabuk sesi.
func tail_whip() -> Synth:
	var s := Synth.new(0.55, false, 23)
	s.noise(0.0, 0.12, 700.0, 2600.0, 1.6, 0.7, 0.01, 0.05)
	s.noise(0.07, 0.05, 3200.0, 900.0, 1.0, 1.0, 0.001, 0.03)
	s.drum(0.08, 0.32, 88.0, 0.5)
	s.noise(0.1, 0.25, 900.0, 400.0, 1.4, 0.35, 0.002, 0.12)
	return s


func abirga_death() -> Synth:
	var s := Synth.new(1.4, false, 19)
	s.noise(0.0, 1.0, 5600.0, 1200.0, 1.6, 0.9, 0.03, 0.45)
	s.voice(0.0, 0.8, [120.0, 96.0, 70.0], [[[420.0, 300.0], 4.0, 0.8]], 0.5, 0.05, 0.9, 0.05, 0.3)
	s.drum(0.8, 0.6, 60.0, 0.2)
	return s


## Sıgıtçının ağıdı: yükselip kırılan kadın sesi, ardında ikinci bir ses.
func sigit() -> Synth:
	var s := Synth.new(1.7)
	s.voice(0.0, 1.4, [430.0, 640.0, 700.0, 660.0, 590.0, 610.0, 470.0, 380.0], [[[820.0, 980.0, 700.0], 5.0, 1.0], [[2100.0, 1700.0], 7.0, 0.5]], 0.8, 0.08, 0.6, 0.12, 0.25)
	s.voice(0.12, 1.4, [322.0, 480.0, 520.0, 500.0, 440.0, 350.0, 280.0], [[[640.0, 760.0, 520.0], 5.0, 0.8]], 0.4, 0.15, 0.7, 0.1, 0.4)
	return s


func klon_vanish() -> Synth:
	var s := Synth.new(0.5)
	s.noise(0.0, 0.45, 900.0, 3800.0, 2.5, 1.0, 0.03, 0.12)
	return s


# --- Dünya

# --- Yelbegen

## Yedi boğaz: hafifçe kayan perdelerden aynı kükreme.
func yelbegen_roar() -> Synth:
	var s := Synth.new(2.2)
	_throats(s, 0.0, 1.7, [62.0, 88.0, 54.0], 1.0)
	s.noise(0.05, 1.5, 700.0, 260.0, 1.2, 0.5, 0.2, 0.4)
	s.reverb(0.4, 1.8)
	return s


func yelbegen_windup() -> Synth:
	var s := Synth.new(0.8)
	_throats(s, 0.0, 0.6, [52.0, 66.0], 0.7)
	s.noise(0.0, 0.6, 300.0, 1300.0, 1.6, 0.4, 0.3, 0.1)
	return s


func yelbegen_bite() -> Synth:
	var s := Synth.new(0.5)
	s.noise(0.0, 0.16, 500.0, 1900.0, 1.2, 0.6, 0.06, 0.04)
	for i in 5:
		s.noise(0.1 + i * 0.022, 0.04, 2600.0 - i * 240.0, 900.0, 1.5, 0.8, 0.001, 0.01)
		s.tone(0.1 + i * 0.022, 0.06, 240.0 - i * 18.0, 120.0, 0.5, 0.001, 0.015)
	return s


func yelbegen_pound() -> Synth:
	var s := Synth.new(1.5)
	s.drum(0.0, 1.0, 40.0, 0.3)
	s.noise(0.0, 0.3, 1100.0, 200.0, 0.9, 0.9, 0.001, 0.08)
	s.noise(0.08, 1.0, 320.0, 130.0, 1.0, 0.5, 0.05, 0.3)
	_creak(s, 0.12, 0.3, 0.3)
	s.reverb(0.3, 1.4)
	return s


## Ayı içine çeken uzun soluk.
func yelbegen_devour() -> Synth:
	var s := Synth.new(3.6)
	s.noise(0.0, 3.3, 240.0, 2400.0, 2.2, 0.8, 2.6, 0.2)
	_throats(s, 0.0, 3.2, [48.0, 58.0, 78.0], 0.6)
	s.reverb(0.4, 2.0)
	return s


## Karanlıkta yedi boğazın birlikte aldığı soluk.
func derin_soluk() -> Synth:
	var s := Synth.new(3.4)
	_throats(s, 0.5, 2.2, [41.0, 47.0, 58.0], 0.45)
	for i in 7:
		s.noise(0.1 + i * 0.27, 0.7, 260.0 + i * 40.0, 620.0, 1.6, 0.35, 0.3, 0.25)
	s.reverb(0.5, 2.4)
	return s


## Ağır bir gövde köklerini kopararak sürüklenir.
func surukle() -> Synth:
	var s := Synth.new(1.6)
	s.noise(0.0, 1.0, 380.0, 170.0, 1.0, 0.9, 0.05, 0.25)
	for i in 8:
		s.noise(0.06 + i * 0.11, 0.05, 1500.0 - i * 110.0, 600.0, 1.6, 0.55, 0.002, 0.02)
	_creak(s, 0.1, 0.5, 0.4)
	s.drum(0.95, 0.8, 48.0, 0.22)
	s.reverb(0.35, 1.4)
	return s


## Ağaçların ardında çatırdayan odun, kapanan çeneler, yutkunma: yalnızca duyulur.
func orman_yer() -> Synth:
	var s := Synth.new(3.4)
	for i in 6:
		var at := 0.1 + i * 0.44
		for k in 4:
			s.noise(at + k * 0.03, 0.05, 1300.0 - k * 170.0, 480.0, 1.3, 0.8 - k * 0.12, 0.002, 0.02)
		s.drum(at + 0.02, 0.55, 62.0 - i * 2.0, 0.14)
		if i % 2 == 1:
			s.tone(at + 0.22, 0.22, 150.0, 58.0, 0.5, 0.02, 0.08)
	_throats(s, 0.2, 2.6, [44.0, 57.0], 0.3)
	s.reverb(0.45, 1.8)
	return s


## Koşan devin tek adımı: toprağın altından gelen gümbürtü.
func dev_adim() -> Synth:
	var s := Synth.new(0.8)
	s.drum(0.0, 1.0, 42.0, 0.22)
	s.noise(0.0, 0.2, 480.0, 140.0, 1.0, 0.7, 0.002, 0.07)
	s.noise(0.05, 0.3, 1400.0, 700.0, 1.4, 0.12, 0.02, 0.1)
	return s


func yelbegen_gulp() -> Synth:
	var s := Synth.new(1.3)
	s.tone(0.0, 0.3, 190.0, 60.0, 0.9, 0.02, 0.1)
	s.drum(0.2, 1.0, 44.0, 0.35)
	s.noise(0.0, 0.25, 900.0, 250.0, 2.0, 0.6, 0.03, 0.06)
	s.reverb(0.5, 1.6)
	return s


func yelbegen_kneel() -> Synth:
	var s := Synth.new(1.6)
	_throats(s, 0.0, 0.9, [74.0, 46.0], 0.8)
	s.drum(0.3, 1.0, 46.0, 0.25)
	s.drum(0.52, 0.7, 52.0, 0.2)
	s.noise(0.3, 0.6, 500.0, 180.0, 1.0, 0.5, 0.01, 0.2)
	return s


func yelbegen_death() -> Synth:
	var s := Synth.new(3.4)
	_throats(s, 0.0, 2.4, [84.0, 60.0, 36.0], 1.0)
	for i in 7:
		s.drum(1.0 + i * 0.2, 0.8 - i * 0.08, 60.0 - i * 3.0, 0.16)
	s.reverb(0.5, 2.4)
	return s


func _throats(s: Synth, at: float, duration: float, pitch: Array, level: float) -> void:
	for i in 4:
		var bent := pitch.map(func(value: float) -> float: return value * (1.0 + (i - 1.5) * 0.07))
		s.voice(at + i * 0.03, duration - i * 0.03, bent, [[[420.0 + i * 70.0, 640.0, 360.0], 3.0, 1.0], [[1250.0, 900.0], 5.0, 0.4]],
				level * 0.5, duration * 0.15, duration * 0.35, 0.03, 0.12)


# --- Tepegöz

## Tek boğazlı dev: Yelbegen'den alçak ve dolu, mağarada yankılanır.
func tepegoz_roar() -> Synth:
	var s := Synth.new(2.4)
	s.voice(0.0, 1.9, [62.0, 78.0, 70.0, 52.0], [[[360.0, 560.0, 420.0], 4.0, 1.0], [[900.0, 1200.0, 800.0], 6.0, 0.5]],
			1.0, 0.08, 0.6, 0.22, 0.25)
	s.noise(0.0, 1.8, 200.0, 120.0, 0.9, 0.4, 0.1, 0.9)
	s.reverb(0.4, 1.8)
	return s


func tepegoz_windup() -> Synth:
	var s := Synth.new(0.7)
	s.voice(0.0, 0.65, [58.0, 74.0], [[[320.0, 520.0], 4.0, 1.0]], 1.0, 0.1, 0.2, 0.3, 0.4)
	return s


func tepegoz_slam() -> Synth:
	var s := Synth.new(1.6, false, 51)
	s.drum(0.0, 1.0, 34.0, 0.5)
	s.noise(0.0, 1.0, 900.0, 120.0, 0.7, 0.8, 0.002, 0.35)
	for i in 8:
		s.noise(0.12 + i * 0.07 + s.rng.randf() * 0.05, 0.08, s.rng.randf_range(600.0, 1800.0), 400.0, 2.0, 0.4 - i * 0.04, 0.001, 0.03)
	s.reverb(0.35, 1.4)
	return s


func tepegoz_snatch() -> Synth:
	var s := Synth.new(0.9)
	s.noise(0.0, 0.35, 400.0, 2200.0, 1.5, 0.7, 0.01, 0.15)
	s.voice(0.1, 0.6, [90.0, 70.0], [[[400.0, 300.0], 4.0, 1.0]], 0.8, 0.02, 0.3, 0.3, 0.3)
	return s


## Göz yaralandı: tiz, kırılan çığlık.
func tepegoz_scream() -> Synth:
	var s := Synth.new(1.8)
	s.voice(0.0, 1.4, [140.0, 220.0, 180.0, 110.0], [[[700.0, 1100.0, 900.0, 500.0], 4.0, 1.0], [[1600.0, 2200.0], 6.0, 0.5]],
			1.0, 0.03, 0.5, 0.35, 0.3)
	s.reverb(0.4, 1.6)
	return s


## Kızgın şiş gözde: cızırtı ve uzun çığlık.
func tepegoz_blind() -> Synth:
	var s := Synth.new(3.0, false, 52)
	s.noise(0.0, 1.2, 4000.0, 3000.0, 1.4, 0.9, 0.005, 0.7)
	s.voice(0.05, 2.4, [180.0, 260.0, 200.0, 90.0], [[[800.0, 1200.0, 900.0, 400.0], 4.0, 1.0], [[1800.0, 2400.0, 1200.0], 6.0, 0.5]],
			1.0, 0.02, 0.9, 0.4, 0.35)
	s.reverb(0.45, 2.0)
	return s


func tepegoz_wash() -> Synth:
	var s := Synth.new(1.4, false, 53)
	s.noise(0.0, 1.3, 900.0, 500.0, 1.0, 0.7, 0.1, 0.6)
	for i in 6:
		var pitch := s.rng.randf_range(260.0, 520.0)
		s.tone(0.1 + i * 0.18, 0.08, pitch, pitch * 1.7, 0.3, 0.002, 0.04)
	s.voice(0.2, 1.0, [70.0, 60.0], [[[340.0, 280.0], 4.0, 1.0]], 0.5, 0.2, 0.4, 0.3, 0.5)
	return s


func tepegoz_kneel() -> Synth:
	var s := Synth.new(2.0)
	s.drum(0.0, 0.9, 38.0, 0.4)
	s.noise(0.0, 0.8, 700.0, 150.0, 0.8, 0.6, 0.003, 0.3)
	# "Gözüm, yalnız gözüm": alçak, kırık inilti
	s.voice(0.5, 1.4, [96.0, 110.0, 80.0, 72.0], [[[500.0, 700.0, 450.0], 4.0, 1.0]], 0.7, 0.1, 0.6, 0.3, 0.3)
	s.reverb(0.4, 1.6)
	return s


func tepegoz_death() -> Synth:
	var s := Synth.new(3.2, false, 54)
	s.voice(0.0, 1.6, [120.0, 80.0, 50.0], [[[600.0, 320.0], 4.0, 1.0], [[1200.0, 700.0], 6.0, 0.4]], 1.0, 0.02, 0.8, 0.3, 0.3)
	s.drum(1.3, 1.0, 30.0, 0.6)
	s.noise(1.3, 1.6, 600.0, 100.0, 0.7, 0.7, 0.003, 0.6)
	s.reverb(0.45, 2.0)
	return s


func kut() -> Synth:
	var s := Synth.new(0.5)
	s.tone(0.0, 0.4, 587.3, 587.3, 0.7, 0.01, 0.1, [[1.0, 1.0], [2.0, 0.3]])
	s.tone(0.07, 0.4, 880.0, 880.0, 1.0, 0.01, 0.12, [[1.0, 1.0], [2.0, 0.3]])
	return s


func kut_recover() -> Synth:
	var s := Synth.new(1.6)
	var notes: Array[float] = [293.7, 440.0, 587.3, 880.0]
	for i in notes.size():
		s.tone(i * 0.09, 1.0, notes[i], notes[i], 0.6, 0.015, 0.3, [[1.0, 1.0], [2.0, 0.35], [3.0, 0.15]])
	s.noise(0.0, 0.7, 800.0, 4000.0, 2.0, 0.1, 0.3, 0.15)
	s.reverb(0.4, 1.2)
	return s


## Kopuzun tellerine ağır ağır dokunuş, altında alçak bir hömey.
func rest() -> Synth:
	var s := Synth.new(3.6)
	for note: Array in [[0.0, 73.4], [0.16, 110.0], [0.32, 146.8], [0.48, 174.6], [0.72, 220.0]]:
		s.pluck(note[0], note[1], 0.8, 2.8, 0.45, 0.998)
	s.voice(0.2, 3.0, [73.4], [[[320.0], 4.0, 0.6], [[590.0, 880.0, 660.0], 18.0, 0.9]], 0.4, 0.9, 1.4, 0.004, 0.04)
	s.reverb(0.4, 1.8)
	return s


func level_up() -> Synth:
	var s := Synth.new(1.8)
	for note: Array in [[0.0, 146.8], [0.1, 220.0], [0.2, 293.7], [0.3, 440.0]]:
		s.pluck(note[0], note[1], 0.8, 1.4, 0.7, 0.997)
	s.drum(0.0, 0.8, 60.0, 0.25)
	s.rattle(0.3, 0.8, 0.5)
	s.reverb(0.35, 1.2)
	return s


func asena() -> Synth:
	var s := Synth.new(2.4)
	s.voice(0.0, 2.0, [220.0, 392.0, 440.0, 432.0, 330.0], [[[500.0, 760.0, 800.0, 560.0], 4.0, 1.0]],
			1.0, 0.35, 0.9, 0.004, 0.06)
	s.reverb(0.9, 2.2)
	return s


## Ruhun bedenden çıkışı: içe çekilen nefes ve yükselen hömey.
func spirit_leave() -> Synth:
	var s := Synth.new(1.3)
	s.noise(0.0, 0.7, 300.0, 2600.0, 2.2, 0.7, 0.4, 0.15)
	s.voice(0.05, 1.1, [110.0, 146.8], [[[420.0], 4.0, 0.5], [[880.0, 1320.0], 18.0, 1.0]], 0.7, 0.3, 0.5, 0.004, 0.04)
	s.reverb(0.6, 1.4)
	return s


func spirit_return() -> Synth:
	var s := Synth.new(0.6)
	s.noise(0.0, 0.35, 2600.0, 320.0, 2.0, 0.8, 0.04, 0.12)
	s.drum(0.12, 0.7, 64.0, 0.16)
	s.reverb(0.3, 0.6)
	return s


## Ruh perdeden geçer: hava içe çekilir, zar üç halkada çınlayarak açılır.
func perde_gecis() -> Synth:
	var s := Synth.new(1.9, false, 432)
	s.noise(0.0, 0.5, 500.0, 3400.0, 2.4, 0.5, 0.12, 0.3)
	s.voice(0.0, 0.9, [146.8, 220.0, 196.0], [[[500.0, 900.0], 5.0, 0.5], [[1500.0, 2300.0], 18.0, 1.0]], 0.5, 0.12, 0.6, 0.004, 0.05)
	for i in 3:
		s.pluck(0.06 + i * 0.17, [587.0, 880.0, 1174.0][i], 0.6 - i * 0.12, 1.3, 0.35)
	s.reverb(0.6, 1.7)
	return s


func perde_dokun() -> Synth:
	var s := Synth.new(0.8, false, 433)
	s.tone(0.0, 0.6, 220.0, 196.0, 0.6, 0.01, 0.4, [[1.0, 1.0], [2.7, 0.4], [4.1, 0.2]])
	s.reverb(0.4, 0.8)
	return s


## Erlik'in boğazdan gelen derin sesi.
func erlik_roar() -> Synth:
	var s := Synth.new(1.9)
	s.voice(0.0, 1.5, [61.7, 73.4, 55.0], [[[260.0, 420.0, 200.0], 5.0, 1.0], [[900.0, 1300.0, 700.0], 9.0, 0.7]], 0.9, 0.12, 0.6, 0.02, 0.2)
	s.voice(0.05, 1.3, [41.2, 36.7], [[[180.0], 4.0, 1.0]], 0.7, 0.1, 0.5, 0.01, 0.15)
	s.drum(0.0, 0.8, 44.0, 0.35)
	s.reverb(0.5, 1.5)
	return s


## Kara yılan kamçı: tıslama ve şaklama.
func erlik_whip() -> Synth:
	var s := Synth.new(0.8)
	s.noise(0.0, 0.14, 800.0, 5200.0, 3.0, 0.6, 0.08, 0.03)
	s.noise(0.12, 0.1, 6000.0, 1400.0, 1.2, 1.0, 0.001, 0.03)
	s.noise(0.16, 0.5, 7000.0, 5000.0, 4.0, 0.25, 0.03, 0.2)
	s.reverb(0.3, 0.6)
	return s


## Kut bedenle birleşir: yükselen hömey ve çan gibi tel.
func unity_on() -> Synth:
	var s := Synth.new(1.4)
	s.drum(0.0, 0.7, 62.0, 0.18)
	s.voice(0.0, 1.1, [146.8, 220.0], [[[500.0], 4.0, 0.6], [[1100.0, 1760.0], 20.0, 1.1]], 0.6, 0.08, 0.6, 0.004, 0.03)
	s.pluck(0.04, 293.7, 0.5, 0.5, 0.8, 0.994)
	s.pluck(0.12, 440.0, 0.4, 0.4, 0.8, 0.994)
	s.reverb(0.5, 1.3)
	return s


func unity_off() -> Synth:
	var s := Synth.new(0.8)
	s.noise(0.0, 0.4, 2000.0, 260.0, 2.0, 0.5, 0.02, 0.2)
	s.pluck(0.0, 220.0, 0.5, 0.5, 0.6, 0.99)
	s.reverb(0.3, 0.7)
	return s


## Erlik kutu çeker: gittikçe gerilen kiriş.
func kut_stretch() -> Synth:
	var s := Synth.new(2.6)
	s.voice(0.0, 2.5, [73.4, 98.0, 164.8, 233.1], [[[300.0, 900.0], 5.0, 1.0], [[900.0, 2400.0], 16.0, 0.8]], 0.7, 0.4, 0.2, 0.006, 0.12)
	s.noise(0.0, 2.5, 200.0, 2800.0, 4.0, 0.35, 1.8, 0.3)
	s.reverb(0.4, 1.0)
	return s


## Bırakılan lastik: kut bedene çarpar.
func kut_snap() -> Synth:
	var s := Synth.new(1.8)
	s.pluck(0.0, 73.4, 1.0, 0.9, 0.95, 0.98)
	s.noise(0.0, 0.16, 5200.0, 500.0, 1.4, 0.9, 0.004, 0.06)
	s.drum(0.1, 1.2, 48.0, 0.4)
	s.drum(0.1, 0.7, 92.0, 0.2)
	s.voice(0.12, 1.3, [146.8, 293.7], [[[1100.0, 1900.0], 20.0, 1.0]], 0.5, 0.02, 0.9, 0.004, 0.02)
	s.reverb(0.6, 1.6)
	return s


## Kutun bedenden sökülmesi: kopan tel, ağır vuruş ve uzaklaşan çığlık.
func kut_rip() -> Synth:
	var s := Synth.new(1.1)
	s.pluck(0.0, 98.0, 1.0, 0.8, 0.9, 0.985)
	s.drum(0.0, 0.9, 58.0, 0.2)
	s.noise(0.0, 0.3, 3200.0, 700.0, 1.6, 0.7, 0.01, 0.08)
	s.voice(0.04, 0.9, [392.0, 587.0, 220.0], [[[700.0, 1200.0, 500.0], 4.0, 1.0]], 0.4, 0.05, 0.4, 0.01, 0.1)
	s.reverb(0.5, 1.2)
	return s


func seal_untie() -> Synth:
	var s := Synth.new(2.2)
	for note: Array in [[0.0, 220.0], [0.12, 293.7], [0.24, 349.2], [0.4, 440.0]]:
		s.pluck(note[0], note[1], 0.7, 1.6, 0.6, 0.997)
	s.noise(0.1, 1.2, 600.0, 3600.0, 2.0, 0.25, 0.4, 0.3)
	s.reverb(0.6, 1.8)
	return s


## Geri bağlanan düğüm: çözülüşün inen hâli.
func seal_tie() -> Synth:
	var s := Synth.new(1.4)
	for note: Array in [[0.0, 349.2], [0.1, 293.7], [0.2, 220.0]]:
		s.pluck(note[0], note[1], 0.7, 1.0, 0.5, 0.994)
	s.noise(0.0, 0.5, 2800.0, 500.0, 2.0, 0.2, 0.05, 0.15)
	s.reverb(0.5, 1.2)
	return s


func gate() -> Synth:
	var s := Synth.new(1.2)
	var at := 0.0
	while at < 0.9:
		s.noise(at, 0.07, s.rng.randf_range(250.0, 600.0), 250.0, 2.0, s.rng.randf_range(0.5, 1.0), 0.002, 0.03)
		at += s.rng.randf_range(0.02, 0.05)
	s.drum(0.92, 1.0, 55.0, 0.08)
	return s


func arena_door() -> Synth:
	var s := Synth.new(1.4)
	s.noise(0.0, 1.1, 180.0, 900.0, 1.5, 1.0, 0.5, 0.2)
	s.drum(0.05, 1.0, 48.0, 0.35)
	s.reverb(0.4, 1.4)
	return s


func title() -> Synth:
	var s := Synth.new(3.2)
	s.drum(0.0, 0.8, 50.0, 0.45)
	s.rattle(0.0, 0.4, 0.4)
	for note: Array in [[0.25, 146.8], [0.5, 174.6], [0.75, 110.0]]:
		s.pluck(note[0], note[1], 0.7, 2.3, 0.5, 0.998)
	s.reverb(0.5, 1.8)
	return s


func victory() -> Synth:
	var s := Synth.new(5.5)
	for at: float in [0.0, 0.3, 0.6, 1.2]:
		s.drum(at, 0.9, 52.0, 0.4)
	s.rattle(1.2, 0.8, 0.8)
	for note: Array in [
		[1.2, 146.8], [1.25, 220.0], [1.5, 261.6], [1.8, 293.7], [2.4, 220.0], [2.45, 146.8], [2.5, 73.4],
	]:
		s.pluck(note[0], note[1], 0.7, 2.6, 0.6, 0.998)
	s.voice(1.2, 4.0, [73.4], [[[330.0], 4.0, 0.7], [[587.0, 880.0, 734.0, 587.0], 18.0, 1.1]],
			0.7, 0.6, 2.0, 0.004, 0.04)
	s.reverb(0.45, 2.0)
	return s


# --- Menü

func ui_move() -> Synth:
	var s := Synth.new(0.12)
	s.pluck(0.0, 293.7, 1.0, 0.12, 0.5, 0.96)
	return s


func ui_select() -> Synth:
	var s := Synth.new(0.4)
	s.pluck(0.0, 146.8, 0.8, 0.4, 0.6, 0.985)
	s.pluck(0.03, 220.0, 0.8, 0.36, 0.6, 0.985)
	return s


## Geri: inen iki tel, yumuşak.
func ui_back() -> Synth:
	var s := Synth.new(0.35)
	s.pluck(0.0, 220.0, 0.7, 0.3, 0.4, 0.98)
	s.pluck(0.05, 146.8, 0.8, 0.3, 0.35, 0.98)
	return s


## Sekme: davulun kenarına tokmak ve tek tel.
func ui_tab() -> Synth:
	var s := Synth.new(0.3)
	s.drum(0.0, 0.5, 180.0, 0.05)
	s.pluck(0.01, 392.0, 0.5, 0.2, 0.6, 0.97)
	return s


## Heybe ve menü açılışı: deri hışırtısı ve çıngırak.
func ui_open() -> Synth:
	var s := Synth.new(0.4)
	s.noise(0.0, 0.14, 500.0, 1400.0, 0.9, 0.6, 0.02, 0.06)
	s.rattle(0.04, 0.25, 0.12)
	s.pluck(0.06, 293.7, 0.5, 0.3, 0.45, 0.985)
	return s


## Açılış sahnesinin her karesinde vuran uzak kam davulu.
func intro_drum() -> Synth:
	var s := Synth.new(2.2)
	s.drum(0.0, 1.0, 48.0, 0.5)
	s.rattle(0.02, 0.2, 0.3)
	s.reverb(0.6, 1.8)
	return s


## Dallarda doğan kutlar: her biri açılırken ince bir çan; sıraları intro.gd `_kut` ile aynıdır.
func acilis_dogus() -> Synth:
	var s := Synth.new(7.0, false, 71)
	var scale := [293.7, 329.6, 392.0, 440.0, 523.3, 587.3, 659.3, 784.0]
	for i in 22:
		var at := 0.5 + fposmod(i * 0.618, 1.0) * 2.6
		var pitch: float = scale[(i * 5) % scale.size()]
		s.tone(at, 2.2, pitch, pitch, 0.13, 0.12, 0.55, [[1.0, 1.0], [2.0, 0.35], [3.0, 0.12]])
	s.tone(0.0, 6.4, 73.4, 73.4, 0.35, 1.6, 2.4, [[1.0, 1.0], [2.0, 0.6], [3.0, 0.25]])
	s.tone(0.6, 5.6, 110.0, 110.0, 0.2, 1.8, 2.2, [[1.0, 1.0], [2.0, 0.4]])
	s.noise(0.0, 6.4, 900.0, 2200.0, 1.2, 0.08, 2.6, 2.2) # Yapraklar
	s.reverb(0.7, 2.6)
	return s


## Çürüyen kök, düşen kutlar: inen notalar seyrekleşir, kök çıtırdar, sonuncusu tek başına söner.
func acilis_dusus() -> Synth:
	var s := Synth.new(9.0, false, 72)
	var scale := [784.0, 659.3, 587.3, 523.3, 440.0, 392.0, 329.6, 293.7]
	for i in 16:
		var at := 0.3 + pow(i / 15.0, 0.85) * 5.0
		var pitch: float = scale[(i * 3) % scale.size()]
		s.tone(at, 1.6, pitch, pitch * 0.62, 0.13 - i * 0.004, 0.06, 0.6, [[1.0, 1.0], [2.0, 0.3]])
	s.tone(0.0, 8.0, 65.4, 49.0, 0.45, 2.0, 2.0, [[1.0, 1.0], [2.0, 0.7], [3.0, 0.4], [4.0, 0.2]])
	for at: float in [1.6, 2.5, 3.1, 3.9, 4.6, 5.5]:
		_creak(s, at, 0.6, 0.35)
		s.noise(at + 0.3, 0.06, 1500.0, 500.0, 1.6, 0.4, 0.001, 0.016)
	s.tone(6.1, 1.7, 293.7, 146.8, 0.4, 0.05, 0.7, [[1.0, 1.0], [2.0, 0.25]])
	s.reverb(0.7, 2.6)
	return s


# --- Mağara

## Sarkıt kopmadan önce: taşın içinden gelen kuru çıtırtılar ve dökülen çakıl.
func stone_crack() -> Synth:
	var s := Synth.new(0.7)
	for at: float in [0.0, 0.11, 0.17, 0.33, 0.41]:
		s.noise(at, 0.05, 2600.0, 900.0, 2.2, 0.9, 0.001, 0.015)
		s.tone(at, 0.04, 420.0, 190.0, 0.35, 0.001, 0.012)
	var at := 0.1
	while at < 0.6:
		s.noise(at, 0.03, s.rng.randf_range(1800.0, 4200.0), 1500.0, 3.0, s.rng.randf_range(0.15, 0.4), 0.001, 0.01)
		at += s.rng.randf_range(0.02, 0.06)
	return s


## Sarkıt yere çakılır, parçalanır.
func stone_shatter() -> Synth:
	var s := Synth.new(1.2)
	s.drum(0.0, 1.0, 70.0, 0.22)
	s.noise(0.0, 0.25, 1600.0, 380.0, 1.2, 1.0, 0.001, 0.08)
	var at := 0.03
	while at < 0.7:
		s.noise(at, 0.05, s.rng.randf_range(1200.0, 3600.0), 900.0, 2.5, s.rng.randf_range(0.2, 0.6) * (1.0 - at), 0.001, 0.02)
		at += s.rng.randf_range(0.015, 0.05)
	s.reverb(0.35, 1.0)
	return s


## Kaya tıkacı yerinden oynayıp yuvarlanır.
func boulder_roll() -> Synth:
	var s := Synth.new(2.0)
	s.noise(0.0, 1.5, 90.0, 260.0, 1.2, 1.0, 0.3, 0.4)
	var at := 0.0
	while at < 1.4:
		s.drum(at, s.rng.randf_range(0.25, 0.5), s.rng.randf_range(45.0, 70.0), 0.12)
		at += s.rng.randf_range(0.12, 0.22)
	s.drum(1.5, 1.0, 52.0, 0.3)
	s.reverb(0.4, 1.4)
	return s


## Toynak: dörtnalın üç vuruşu, sonuncusu en ağırı; ardından at havadadır. Gövdenin ağırlığı pes tokmaktan gelir.
func _hoof(random_seed: int, frequency: float) -> Synth:
	var s := Synth.new(0.5, false, random_seed)
	var at := 0.0
	for weight: float in [0.62, 0.72, 1.0]:
		_hoof_fall(s, at, weight, frequency * s.rng.randf_range(0.9, 1.1), 0.0)
		at += 0.1 + s.rng.randf_range(-0.012, 0.012)
	return s


## Tek toynak: tabanın tokluğu, ardından savrulan toprak; taşta nalsız tırnağın çınlaması.
func _hoof_fall(s: Synth, at: float, weight: float, frequency: float, stone: float) -> void:
	s.tone(at, 0.2, 128.0, 46.0, weight, 0.002, 0.055, [[1.0, 1.0], [1.7, 0.4]])
	s.noise(at, 0.09, frequency, frequency * 0.35, 0.8, weight * 0.75, 0.002, 0.026)
	s.noise(at + 0.018, 0.16, 1900.0, 1000.0, 0.7, weight * 0.16, 0.012, 0.045)
	if stone > 0.0:
		s.tone(at, 0.07, 1250.0, 980.0, stone * weight, 0.001, 0.018, [[1.0, 1.0], [2.3, 0.5]])
		s.noise(at, 0.04, 3400.0, 1700.0, 1.6, stone * weight, 0.001, 0.01)


func _hoof_stone(random_seed: int, frequency: float) -> Synth:
	var s := Synth.new(0.5, false, random_seed)
	var at := 0.0
	for weight: float in [0.62, 0.72, 1.0]:
		_hoof_fall(s, at, weight, frequency * 0.6, 0.55)
		at += 0.1 + s.rng.randf_range(-0.012, 0.012)
	return s


## Adımda toynak: tek, tok vuruş.
func _hoof_walk(random_seed: int, frequency: float, stone: bool) -> Synth:
	var s := Synth.new(0.24, false, random_seed)
	_hoof_fall(s, 0.0, 0.9, frequency * (0.6 if stone else 1.0), 0.45 if stone else 0.0)
	return s


# --- Bozkır

## Otların arasından havalanan toygar bölüğü: hızlı, kuru kanat çırpışları.
func birds_flush() -> Synth:
	var s := Synth.new(0.9, false, 41)
	for i in 26:
		var at := i * 0.028 + s.rng.randf() * 0.02
		s.noise(at, 0.035, 1600.0, 900.0, 1.2, 0.5 * (1.0 - i / 30.0), 0.001, 0.02)
	for i in 3:
		s.tone(0.05 + i * 0.12, 0.05, 4200.0, 3600.0, 0.05, 0.002, 0.03)
	return s


## Uçan tüyün ıslığı: tizden pese kayan ince ses.
func feather_whistle() -> Synth:
	var s := Synth.new(0.45, false, 7)
	s.tone(0.0, 0.34, 3100.0, 1500.0, 0.7, 0.012, 0.12, [[1.0, 1.0], [1.52, 0.35]])
	s.noise(0.0, 0.4, 5200.0, 1800.0, 6.0, 0.6, 0.01, 0.12)
	return s


## Kara Kuş'un çığlığı: yırtılan iki ses, ardında kanadın yeli.
func yavru_cik() -> Synth:
	var s := Synth.new(0.9, false, 29)
	for i in 3:
		var at := i * 0.19
		s.tone(at, 0.16, 2500.0 + i * 180.0, 3300.0 - i * 250.0, 0.7, 0.01, 0.07, [[1.0, 1.0], [2.02, 0.35]])
		s.noise(at, 0.1, 4200.0, 3000.0, 3.0, 0.25, 0.005, 0.05)
	s.reverb(0.25, 0.8)
	return s


func kara_kus_cry() -> Synth:
	var s := Synth.new(2.2, false, 23)
	for i in 2:
		var at := i * 0.42
		s.tone(at, 0.75, 1750.0 - i * 260.0, 820.0, 0.8, 0.02, 0.35, [[1.0, 1.0], [1.49, 0.7], [2.03, 0.45], [3.1, 0.25]])
		s.noise(at, 0.8, 3000.0, 1100.0, 4.0, 0.7, 0.02, 0.3)
	s.noise(0.2, 1.4, 260.0, 120.0, 1.0, 0.8, 0.3, 0.5)
	s.reverb(0.4, 1.6)
	return s


## Gök gürültüsü: yakın bir çatlama ve uzayan gürleme.
func thunder() -> Synth:
	var s := Synth.new(3.0, false, 31)
	s.noise(0.0, 0.3, 2600.0, 300.0, 0.8, 0.8, 0.002, 0.07)
	for i in 7:
		s.noise(0.06 + i * 0.22 + s.rng.randf() * 0.1, 0.7, 170.0 - i * 10.0, 60.0, 0.8, 1.0 - i * 0.12, 0.03, 0.3)
	s.reverb(0.35, 1.8)
	return s


## Adak: taşın taşa değişi ya da saçının dökülüşü, ardından kopuzun tek, yumuşak teli.
func offering() -> Synth:
	var s := Synth.new(2.0)
	s.noise(0.0, 0.12, 900.0, 400.0, 2.0, 0.6, 0.002, 0.08)
	s.noise(0.05, 0.4, 3000.0, 1200.0, 1.5, 0.25, 0.05, 0.3)
	s.pluck(0.18, 146.8, 0.6, 1.6, 0.5, 0.997)
	s.pluck(0.3, 220.0, 0.5, 1.4, 0.45, 0.997)
	s.reverb(0.5, 1.6)
	return s


## Kam davulu: tek derin vuruş, kasnağın çıngırakları. Basılı tutulunca her vuruş kalınlaşır.
func kam_davul() -> Synth: return _kam_drum(1.0, 0.0)
func kam_davul_orta() -> Synth: return _kam_drum(0.84, 0.35)
func kam_davul_kalin() -> Synth: return _kam_drum(0.66, 1.0)


func _kam_drum(pitch: float, weight: float) -> Synth:
	var s := Synth.new(1.3 + weight * 0.8)
	s.drum(0.0, 1.0, 66.0 * pitch, 0.4 + weight * 0.25)
	s.noise(0.0, 0.05, 900.0 * pitch, 300.0, 1.2, 0.5, 0.001, 0.03)
	for i in 6:
		s.noise(0.02 + i * 0.03, 0.08, 5200.0, 3800.0, 2.0, 0.22, 0.002, 0.05)
	if weight > 0.0: # Dem: vuruşlar ilerledikçe gırtlak sesi girer
		s.voice(0.06, 0.9 + weight * 0.6, [65.4 * pitch], [[[320.0], 4.0, 0.6], [[700.0, 980.0], 14.0, 0.6]], 0.35 * weight, 0.12, 0.6, 0.003, 0.03)
	s.reverb(0.35 + weight * 0.25, 1.3 + weight * 0.5)
	return s


## Alazlama: sürtünen tokmak, tutuşan yağlı paçavra, sonra çember sönene kadar çıtırdayan ateş.
func kam_alaz() -> Synth:
	var s := Synth.new(4.4, false, 41)
	s.noise(0.0, 0.16, 3200.0, 1800.0, 2.5, 0.5, 0.01, 0.1)
	s.noise(0.1, 0.5, 420.0, 2600.0, 0.9, 1.0, 0.04, 0.3)
	s.drum(0.12, 0.6, 58.0, 0.3)
	s.noise(0.3, 3.6, 520.0, 380.0, 0.6, 0.34, 0.3, 2.6)
	s.noise(0.3, 3.4, 1700.0, 1300.0, 0.8, 0.16, 0.3, 2.4)
	for i in 46:
		var at := 0.35 + s.rng.randf() * 3.5
		s.noise(at, 0.02, 2600.0 + s.rng.randf() * 3000.0, 1800.0, 2.5, (0.2 + s.rng.randf() * 0.45) * (1.0 - at * 0.17), 0.001, 0.012)
	s.reverb(0.2, 0.7)
	return s


## Aba Töz: ayının göğsünden gelen kalın homurtu, altında tek davul.
func kam_ayi() -> Synth:
	var s := Synth.new(1.9)
	s.drum(0.0, 0.8, 52.0, 0.4)
	s.voice(0.1, 1.3, [44.0, 58.0, 50.0, 38.0], [[[300.0, 480.0, 340.0], 2.2, 1.0], [[900.0, 1200.0, 800.0], 3.0, 0.45]], 1.0, 0.12, 0.4, 0.4, 0.95)
	s.noise(0.15, 1.1, 260.0, 160.0, 1.0, 0.35, 0.15, 0.5)
	s.reverb(0.35, 1.2)
	return s


## Ayının pençesi: kısa böğürtü, savrulan kol, yırtılan et.
func kam_ayi_pence() -> Synth:
	var s := Synth.new(0.9)
	s.voice(0.0, 0.5, [70.0, 92.0, 56.0], [[[420.0, 700.0, 380.0], 2.4, 1.0], [[1300.0], 3.0, 0.5]], 1.0, 0.02, 0.2, 0.4, 0.9)
	s.noise(0.02, 0.2, 500.0, 1900.0, 1.4, 0.6, 0.03, 0.1)
	s.noise(0.14, 0.14, 2400.0, 700.0, 1.0, 0.8, 0.002, 0.07)
	s.reverb(0.2, 0.7)
	return s


## Kut Çekme: ters çalınan ıslık; ses sondan başa kabarır ve eline varınca kesilir.
func kam_kut() -> Synth:
	var s := Synth.new(1.9)
	for part in 3:
		s.tone(part * 0.16, 1.2, 620.0 + part * 210.0, 1240.0 + part * 330.0, 0.34 - part * 0.07, 1.1, 0.05)
	s.noise(0.1, 1.15, 900.0, 3400.0, 3.0, 0.4, 1.0, 0.05)
	s.voice(0.2, 1.1, [98.0, 147.0], [[[420.0], 4.0, 0.5], [[900.0, 1500.0], 18.0, 0.9]], 0.4, 0.9, 0.1, 0.004, 0.05)
	s.reverb(0.5, 1.3)
	return s


## Yel Soluğu: derin soluk alış, ardından yükselip uzaklaşan yel uğultusu.
func kam_yel() -> Synth:
	var s := Synth.new(2.3)
	s.noise(0.0, 0.4, 1800.0, 700.0, 1.6, 0.35, 0.3, 0.08)
	s.voice(0.4, 0.5, [98.0, 82.0], [[[400.0, 300.0], 4.0, 0.6], [[900.0, 1300.0], 10.0, 0.4]], 0.4, 0.05, 0.2, 0.01, 0.5)
	s.noise(0.4, 1.3, 260.0, 1900.0, 2.4, 1.0, 0.25, 0.6)
	s.noise(0.5, 1.3, 520.0, 2900.0, 5.0, 0.6, 0.3, 0.6)
	s.reverb(0.4, 1.3)
	return s


## Böri Çağrısı: alp'in uluması, ardından ona cevap veren kurt.
func kam_uluma() -> Synth:
	var s := Synth.new(3.0)
	s.voice(0.0, 1.3, [130.0, 247.0, 262.0, 255.0, 196.0], [[[420.0, 700.0, 740.0, 500.0], 4.0, 1.0], [[1500.0], 5.0, 0.3]], 0.9, 0.25, 0.5, 0.01, 0.12)
	s.voice(0.7, 1.7, [247.0, 440.0, 466.0, 455.0, 349.0], [[[520.0, 820.0, 860.0, 600.0], 4.0, 1.0]], 0.6, 0.35, 0.8, 0.004, 0.06)
	s.reverb(0.8, 2.0)
	return s


# --- Yaban domuzu ve gün batımı

func domuz_alert() -> Synth:
	var s := Synth.new(1.7, false, 51)
	s.voice(0.0, 1.2, [92.0, 120.0, 108.0, 74.0], [[[480.0, 620.0, 400.0], 3.0, 1.0], [[1250.0, 1500.0, 1000.0], 5.0, 0.5]], 1.0, 0.05, 0.8, 0.16, 0.5)
	s.noise(0.05, 1.2, 420.0, 160.0, 0.8, 0.7, 0.04, 0.5)
	s.drum(0.02, 0.6, 54.0, 0.3)
	s.reverb(0.25, 1.3)
	return s


## Çatlak yay gerilir: boynuz ve ağaç birbirine sürtünür.
func yay_gicirti() -> Synth:
	var s := Synth.new(0.7, false, 61)
	for i in 11:
		s.noise(0.03 + i * 0.045 + (i % 3) * 0.008, 0.05, 900.0 + i * 70.0, 700.0 + i * 60.0, 6.0, 0.35 + i * 0.05, 0.002, 0.014)
	s.tone(0.05, 0.5, 170.0, 240.0, 0.16, 0.12, 0.14, [[1.0, 1.0], [2.7, 0.5]])
	return s


## Kıymık atar: kuru, ince bir çatırtı.
func yay_catirti() -> Synth:
	var s := Synth.new(0.5, false, 62)
	for hit: Array in [[0.0, 1.0], [0.035, 0.6], [0.09, 0.4], [0.17, 0.2]]:
		s.noise(hit[0], 0.04, 3200.0, 1400.0, 1.6, hit[1], 0.001, 0.012)
	s.pluck(0.0, 146.8, 0.5, 0.3, 0.6, 0.97)
	return s


## Obanın kutları göğe çekilir: üst üste binen ince sesler yükselir, altında derin bir soluk.
func kut_goc() -> Synth:
	var s := Synth.new(10.5, false, 63)
	var scale := [220.0, 261.6, 293.7, 329.6, 392.0, 440.0, 523.3, 587.3, 659.3]
	for i in 26:
		var at := pow(i / 25.0, 0.62) * 7.0
		var pitch: float = scale[(i * 5) % scale.size()]
		s.tone(at, 2.4, pitch, pitch * 1.5, 0.13, 0.35, 0.8, [[1.0, 1.0], [2.0, 0.3], [3.0, 0.1]])
	s.voice(0.4, 8.0, [73.4, 73.4, 82.4, 98.0], [[[420.0, 520.0], 4.0, 0.7], [[1100.0, 1760.0], 16.0, 0.8]], 0.5, 1.8, 2.4, 0.004, 0.05)
	s.noise(0.0, 9.0, 260.0, 1500.0, 1.2, 0.22, 4.0, 2.4)
	s.reverb(0.8, 2.4)
	return s


## Asena'nın uluması, gece bozkırında.
func uluma() -> Synth:
	var s := Synth.new(4.2, false, 64)
	s.voice(0.0, 3.0, [233.0, 392.0, 440.0, 440.0, 432.0, 415.0, 311.0], [[[520.0, 800.0, 840.0, 820.0, 560.0], 4.0, 1.0], [[1500.0, 1700.0], 6.0, 0.2]], 1.0, 0.3, 1.1, 0.005, 0.07)
	s.reverb(0.9, 2.6)
	return s


## Yanmış obaya varış: kül üstünde yel, uzakta çöken direk, tek bir kopuz teli.
func oba_varis() -> Synth:
	var s := Synth.new(9.0, false, 65)
	s.noise(0.0, 8.5, 240.0, 420.0, 0.8, 0.4, 2.2, 3.0)
	s.drum(2.1, 0.7, 46.0, 0.6)
	s.noise(2.05, 0.7, 900.0, 200.0, 1.0, 0.35, 0.01, 0.25)
	for note: Array in [[0.7, 73.4], [3.6, 110.0], [4.4, 98.0], [6.4, 73.4]]:
		s.pluck(note[0], note[1], 0.75, 2.4, 0.35)
	s.reverb(0.6, 2.2)
	return s


## Çöken yolun dibi: üstte kaya yerinden oynar, toz akar.
func topragin_alti() -> Synth:
	var s := Synth.new(2.4, false, 66)
	s.noise(0.0, 2.2, 90.0, 240.0, 0.9, 0.9, 0.7, 0.8)
	for i in 8:
		s.noise(0.2 + i * 0.21, 0.08, 1300.0 + (i * 311) % 700, 500.0, 1.8, 0.18 + i * 0.03, 0.002, 0.03)
	s.drum(1.5, 0.7, 40.0, 0.5)
	s.reverb(0.3, 1.2)
	return s


## Uzaktan gelen ağırlık: toprağın içinden duyulan bir vuruş, ardında boğuk soluk.
func domuz_uzak() -> Synth:
	var s := Synth.new(1.8, false, 58)
	s.drum(0.0, 1.0, 38.0, 0.42)
	s.noise(0.0, 0.5, 180.0, 60.0, 0.7, 0.6, 0.004, 0.2)
	s.voice(0.5, 0.9, [58.0, 66.0, 52.0], [[[240.0, 320.0, 210.0], 2.4, 1.0]], 0.32, 0.2, 0.4, 0.2, 0.7)
	s.reverb(0.5, 1.9)
	return s


## Doğrulurken hırıltı: göğsün dibinden başlar, dişlerin arasından biter.
func domuz_hirla() -> Synth:
	var s := Synth.new(3.0, false, 59)
	var notes := []
	for i in 40:
		notes.append(48.0 + 20.0 * smoothstep(0.1, 0.8, i / 39.0) + (3.0 if i % 2 else -3.0))
	s.voice(0.0, 2.6, notes, [[[210.0, 300.0, 520.0, 430.0], 2.6, 1.0], [[700.0, 900.0, 1500.0, 1200.0], 4.0, 0.45]], 1.0, 0.5, 0.6, 0.2, 0.55)
	s.noise(0.2, 2.4, 240.0, 520.0, 0.8, 0.35, 0.7, 1.1)
	s.reverb(0.3, 1.5)
	return s


## Kıl ip gerilir, telleri tek tek atar, kopar.
func ip_kopma() -> Synth:
	var s := Synth.new(0.8, false, 60)
	for i in 5:
		s.noise(i * 0.07, 0.03, 2600.0 + i * 260.0, 1500.0, 2.0, 0.3 + i * 0.06, 0.001, 0.01)
	s.tone(0.0, 0.36, 210.0, 340.0, 0.2, 0.1, 0.2, [[1.0, 1.0], [2.0, 0.5]])
	s.pluck(0.38, 98.0, 0.9, 0.4, 0.7, 0.97)
	s.noise(0.38, 0.1, 1700.0, 500.0, 0.9, 1.0, 0.001, 0.03)
	return s


## Toynağın toprağı eşelemesi, üstünde kısa burun sesi.
func domuz_stamp() -> Synth:
	var s := Synth.new(0.9, false, 52)
	for at: float in [0.06, 0.42]:
		s.noise(at, 0.24, 700.0, 240.0, 0.9, 0.8, 0.02, 0.09)
		s.drum(at + 0.12, 0.7, 62.0, 0.13)
	s.voice(0.16, 0.34, [84.0, 104.0, 78.0], [[[420.0, 560.0], 3.0, 1.0]], 0.7, 0.02, 0.2, 0.2, 0.6)
	return s


func domuz_squeal() -> Synth:
	var s := Synth.new(0.9, false, 53)
	s.voice(0.0, 0.7, [210.0, 460.0, 520.0, 300.0], [[[900.0, 1700.0, 1300.0], 5.0, 1.0], [[2600.0, 3000.0], 6.0, 0.5]], 1.0, 0.03, 0.4, 0.08, 0.3)
	s.noise(0.0, 0.4, 800.0, 300.0, 0.9, 0.35, 0.02, 0.2)
	s.reverb(0.2, 0.9)
	return s


func domuz_dig() -> Synth:
	var s := Synth.new(0.9, false, 54)
	s.noise(0.0, 0.8, 260.0, 520.0, 0.8, 0.8, 0.3, 0.3)
	s.voice(0.1, 0.6, [70.0, 88.0, 96.0], [[[380.0, 520.0], 3.0, 1.0]], 0.6, 0.1, 0.2, 0.2, 0.5)
	return s


func domuz_wave() -> Synth:
	var s := Synth.new(0.9, false, 55)
	s.drum(0.0, 1.0, 50.0, 0.26)
	s.noise(0.0, 0.7, 520.0, 120.0, 0.8, 0.9, 0.004, 0.26)
	for i in 7:
		s.noise(0.05 + i * 0.06, 0.07, 1500.0 - i * 120.0, 600.0, 1.2, 0.25, 0.002, 0.03)
	return s


## Uzun, düşen bir böğürtü, ardından toprağa inen ağırlık; en sonda köz çıtırtısı.
func domuz_death() -> Synth:
	var s := Synth.new(3.2, false, 56)
	s.voice(0.0, 1.7, [140.0, 170.0, 110.0, 62.0], [[[560.0, 700.0, 380.0], 3.0, 1.0], [[1400.0, 900.0], 5.0, 0.4]], 1.0, 0.04, 1.2, 0.14, 0.45)
	s.drum(1.15, 1.0, 44.0, 0.4)
	s.noise(1.15, 0.7, 300.0, 80.0, 0.8, 0.8, 0.01, 0.3)
	for i in 12:
		s.noise(1.7 + i * 0.11 + s.rng.randf() * 0.05, 0.03, 3800.0, 2200.0, 2.0, 0.12, 0.001, 0.012)
	s.reverb(0.3, 1.6)
	return s


## Yaklaşan yılkı: üst üste binen toynaklar.
func yilki_rumble() -> Synth:
	var s := Synth.new(4.2, false, 57)
	for i in 78:
		var at := i * 0.05 + s.rng.randf() * 0.03
		var near := sin(at / 4.2 * PI)
		s.drum(at, 0.14 + 0.34 * near * s.rng.randf_range(0.5, 1.0), s.rng.randf_range(58.0, 92.0), 0.1)
		s.noise(at, 0.06, 520.0, 200.0, 0.9, 0.12 * near, 0.003, 0.03)
	s.voice(1.4, 0.8, [640.0, 880.0, 760.0, 500.0], [[[900.0, 1600.0, 2600.0], 6.0, 1.0]], 0.22, 0.05, 0.4, 0.03, 0.3)
	s.reverb(0.2, 1.1)
	return s


func straw_burst() -> Synth:
	var s := Synth.new(0.5, false, 58)
	s.drum(0.0, 0.7, 96.0, 0.08)
	s.noise(0.0, 0.3, 2600.0, 900.0, 0.9, 0.8, 0.002, 0.09)
	return s


## Sönmeyen korun üstündeki çiğ tıslaması.
func kor_hiss() -> Synth:
	var s := Synth.new(1.6, false, 59)
	s.noise(0.0, 1.5, 5200.0, 3400.0, 1.6, 0.5, 0.1, 0.6)
	for i in 6:
		s.noise(0.1 + i * 0.21, 0.03, 3600.0, 2000.0, 2.0, 0.5, 0.001, 0.012)
	return s


# --- Bölgeye ilk varış (OT-155). Görüntüyle eşlidir: iz 1.4. saniyede açılmaya başlar.

## Mezar Yolu: kandiller bir bir üflenir, sonuncudan sonra bir kadın soluğu.
func varis_mezar_yolu() -> Synth:
	var s := Synth.new(9.6, false, 71)
	s.noise(0.0, 9.0, 110.0, 160.0, 0.9, 0.3, 2.0, 3.0)
	for at: float in [4.3, 5.1, 6.0, 7.4]:
		s.noise(at - 0.12, 0.7, 1500.0, 260.0, 1.1, 0.5, 0.08, 0.2)
		s.drum(at + 0.05, 0.35, 48.0, 0.4)
	for note: Array in [[1.5, 146.8], [2.3, 138.6], [3.3, 110.0]]:
		s.pluck(note[0], note[1], 0.6, 2.4, 0.25)
	s.voice(7.7, 1.5, [330.0, 311.0, 277.0], [[[700.0], 6.0, 0.6], [[1250.0], 9.0, 0.35]], 0.2, 0.5, 0.8, 0.01, 0.5)
	s.reverb(0.65, 2.8)
	return s


## Kurgan Yazısı: yedi taş, yedi ince çan; sekizincide yalnızca toprağın sesi.
func varis_kurgan_yazisi() -> Synth:
	var s := Synth.new(9.8, false, 72)
	s.noise(0.0, 9.2, 300.0, 460.0, 1.0, 0.22, 2.4, 3.6)
	var bells: Array[float] = [440.0, 523.3, 587.3, 659.3, 784.0, 880.0, 1046.5]
	for i in bells.size():
		s.tone(2.3 + i * 0.42, 2.2, bells[i], bells[i], 0.22, 0.01, 0.7, [[1.0, 1.0], [2.0, 0.25]])
	s.drum(5.5, 0.9, 44.0, 0.7)
	for note: Array in [[0.8, 110.0], [1.6, 164.8], [6.2, 110.0], [7.0, 98.0]]:
		s.pluck(note[0], note[1], 0.75, 2.8, 0.4, 0.998)
	s.reverb(0.55, 2.6)
	return s


## Kara Orman: gıcırdayan gövdeler, yedi göz kapağının tıkırtısı, derinde bir soluk.
func varis_kara_orman() -> Synth:
	var s := Synth.new(9.6, false, 73)
	s.noise(0.0, 9.0, 200.0, 320.0, 0.8, 0.32, 1.6, 3.0)
	s.voice(1.0, 1.8, [92.0, 70.0, 84.0], [[[420.0, 300.0], 7.0, 0.6]], 0.3, 0.4, 0.6, 0.06, 0.1)
	for i in 7:
		s.tone(2.9 + i * 0.34, 0.12, 700.0 - i * 45.0, 420.0, 0.34, 0.002, 0.04)
		s.noise(2.9 + i * 0.34, 0.05, 2400.0, 1200.0, 1.6, 0.3, 0.002, 0.02)
	s.voice(5.6, 2.6, [52.0, 46.0, 41.0], [[[260.0, 200.0], 4.0, 0.9], [[620.0, 480.0], 7.0, 0.4]], 0.8, 0.7, 1.2, 0.08, 0.4)
	s.drum(5.6, 0.7, 40.0, 0.8)
	s.reverb(0.5, 2.2)
	return s


## Tepegöz'ün dağı: taş sürtünür, göz açılınca boru gibi bir hömey.
func varis_tepegoz_magarasi() -> Synth:
	var s := Synth.new(9.6, false, 74)
	s.noise(1.8, 2.0, 70.0, 190.0, 1.2, 0.9, 0.5, 0.9)
	s.voice(2.9, 4.6, [65.4, 65.4, 61.7], [[[300.0, 420.0, 280.0], 5.0, 0.9], [[785.0, 980.0, 654.0], 20.0, 0.8]], 0.8, 0.7, 1.6, 0.006, 0.05)
	s.drum(3.0, 1.0, 38.0, 0.9)
	s.drum(4.9, 0.6, 38.0, 0.7)
	s.noise(7.2, 0.9, 180.0, 60.0, 1.2, 0.7, 0.05, 0.4)
	for note: Array in [[0.6, 98.0], [1.2, 92.5]]:
		s.pluck(note[0], note[1], 0.7, 2.0, 0.3)
	s.reverb(0.5, 2.4)
	return s


## Ak Yazı: açık bozkırda yükselen kopuz, ışık köke varınca alçalan tek ses.
func varis_ak_yazi() -> Synth:
	var s := Synth.new(9.8, false, 75)
	s.noise(0.0, 9.0, 420.0, 620.0, 0.9, 0.2, 2.0, 3.2)
	for note: Array in [[0.5, 146.8], [0.95, 220.0], [1.4, 293.7], [1.85, 329.6], [2.3, 440.0], [3.1, 392.0], [3.7, 329.6], [4.3, 293.7]]:
		s.pluck(note[0], note[1], 0.7, 2.6, 0.55, 0.998)
	s.tone(4.6, 3.6, 220.0, 73.4, 0.4, 0.6, 1.4, [[1.0, 1.0], [2.0, 0.3], [3.0, 0.12]])
	s.drum(5.4, 0.8, 46.0, 0.8)
	s.reverb(0.5, 2.6)
	return s


## Bayterek: yüksek yel, iri kanat çırpışları, uzak bir kuş çığlığı.
func varis_bayterek_dallari() -> Synth:
	var s := Synth.new(9.6, false, 76)
	s.noise(0.0, 9.0, 520.0, 900.0, 1.4, 0.3, 1.8, 3.0)
	for note: Array in [[0.7, 293.7], [1.2, 440.0], [1.7, 587.3]]:
		s.pluck(note[0], note[1], 0.55, 2.4, 0.6, 0.998)
	for i in 4:
		var near := 1.0 - absf(i - 1.6) * 0.3
		s.noise(3.1 + i * 0.85, 0.6, 520.0, 90.0, 0.8, 1.0 * near, 0.09, 0.22)
		s.drum(3.2 + i * 0.85, 0.5 * near, 42.0, 0.35)
	s.voice(6.4, 1.3, [880.0, 1180.0, 820.0], [[[1900.0, 2500.0], 6.0, 0.7]], 0.32, 0.06, 0.7, 0.03, 0.25)
	s.reverb(0.6, 2.8)
	return s


## Yer Ucu: üç ağır soluk, her birinin altında toprağın gümbürtüsü.
func varis_yer_ucu() -> Synth:
	var s := Synth.new(9.8, false, 77)
	s.noise(0.0, 9.2, 240.0, 180.0, 0.9, 0.2, 2.0, 3.0)
	for at: float in [2.0, 5.0]:
		s.noise(at, 1.5, 150.0, 480.0, 1.0, 0.7, 1.0, 0.5)
		s.noise(at + 1.5, 1.6, 420.0, 90.0, 1.0, 0.85, 0.2, 0.8)
		s.drum(at + 1.4, 0.8, 36.0, 0.9)
	for note: Array in [[0.6, 110.0], [1.3, 103.8], [4.4, 82.4], [7.6, 73.4]]:
		s.pluck(note[0], note[1], 0.7, 2.6, 0.3, 0.998)
	s.reverb(0.55, 2.6)
	return s


## Tamu: sönük örs, ağır davul; gölge doğrulunca gırtlaktan tek bir ses.
func varis_tamu() -> Synth:
	var s := Synth.new(9.8, false, 78)
	s.noise(0.0, 9.2, 70.0, 110.0, 0.8, 0.5, 1.5, 3.0)
	for at: float in [0.8, 2.4, 4.0, 5.6]:
		s.drum(at, 0.9, 40.0, 0.7)
		s.tone(at + 0.8, 1.2, 311.0, 305.0, 0.16, 0.002, 0.35, METAL)
	s.voice(3.0, 4.8, [55.0, 55.0, 49.0], [[[230.0, 340.0, 220.0], 4.0, 1.0], [[660.0, 550.0], 16.0, 0.7]], 0.8, 1.0, 1.8, 0.01, 0.08)
	s.reverb(0.6, 3.0)
	return s


# --- Mezar Yolu'nun dibi (OT-139): Albastı görünmez, duyulur [YORUM]

## Pınar soluk alır: su taşın dibinden kabarır.
func pinar_yuksel() -> Synth:
	var s := Synth.new(3.2, false, 441)
	s.noise(0.0, 3.0, 260.0, 900.0, 0.9, 0.7, 1.4, 1.2)
	for i in 14:
		s.tone(0.3 + i * 0.17, 0.12, 240.0 + (i * 97) % 260, 420.0 + (i * 71) % 300, 0.14, 0.01, 0.05, [[1.0, 1.0]])
	s.reverb(0.45, 1.8)
	return s


## Su çekilir: taşların arasından emilir.
func pinar_cekil() -> Synth:
	var s := Synth.new(3.2, false, 442)
	s.noise(0.0, 3.0, 850.0, 210.0, 0.9, 0.7, 0.5, 2.0)
	for i in 8:
		s.tone(0.5 + i * 0.28, 0.16, 330.0 - i * 16.0, 180.0 - i * 6.0, 0.13, 0.01, 0.08, [[1.0, 1.0]])
	s.reverb(0.45, 1.8)
	return s


## Kepenek kopar, bağlı su boşanır; üstünde bir kadının ince soluğu.
func pinar_bosal() -> Synth:
	var s := Synth.new(4.6, false, 443)
	s.noise(0.0, 0.18, 1800.0, 500.0, 1.2, 0.8, 0.002, 0.08)
	s.drum(0.05, 0.9, 44.0, 0.6)
	s.noise(0.08, 4.0, 520.0, 1500.0, 0.7, 1.0, 0.3, 2.4)
	s.voice(0.9, 2.6, [440.0, 494.0, 587.0, 523.0], [[[700.0, 480.0], 8.0, 1.0], [[1500.0, 1200.0], 10.0, 0.35]], 0.22, 0.5, 1.6, 0.02, 0.5)
	s.reverb(0.6, 2.4)
	return s


## Abra sudan kalkar: dipten gelen gümbürtü, üstünden boşanan su, uzun bir hırıltı.
func abra_kalkar() -> Synth:
	var s := Synth.new(3.6, false, 1661)
	s.drum(0.0, 0.8, 34.0, 0.9)
	s.noise(0.05, 2.6, 180.0, 700.0, 0.8, 0.9, 0.5, 1.5)
	s.noise(0.7, 2.4, 1500.0, 500.0, 0.7, 0.4, 0.2, 1.6)
	s.voice(0.4, 2.4, [38.0, 47.0, 41.0, 33.0], [[[240.0, 420.0, 260.0], 5.0, 1.0], [[640.0, 900.0, 520.0], 7.0, 0.35]], 0.7, 0.5, 1.2, 0.05, 0.5)
	s.reverb(0.5, 2.6)
	return s


## Dalar: su üstüne kapanır, kabarcıklar yükselir.
func abra_dalar() -> Synth:
	var s := Synth.new(3.0, false, 1662)
	s.noise(0.0, 1.5, 900.0, 160.0, 0.8, 1.0, 0.03, 1.0)
	s.drum(0.05, 0.6, 40.0, 0.5)
	for i in 12:
		s.tone(0.5 + i * 0.13, 0.11, 170.0 + (i * 83) % 200, 330.0 + (i * 61) % 240, 0.13, 0.01, 0.05, [[1.0, 1.0]])
	s.reverb(0.45, 1.8)
	return s


## Burnundan solur: kalın, ıslak iki soluk.
func abra_solur() -> Synth:
	var s := Synth.new(1.5, false, 1663)
	for i in 2:
		s.noise(i * 0.42, 0.5, 320.0, 780.0, 1.1, 0.8, 0.04, 0.3)
		s.voice(i * 0.42, 0.5, [44.0, 36.0], [[[300.0, 220.0], 5.0, 1.0]], 0.5, 0.05, 0.3, 0.06, 0.6)
	s.reverb(0.35, 1.2)
	return s


## Başını çevirip bakar: göğsünden gelen uzun, alçak bir ses.
func abra_bakar() -> Synth:
	var s := Synth.new(3.4, false, 1664)
	s.voice(0.0, 3.0, [31.0, 36.0, 34.0, 29.0], [[[200.0, 340.0, 230.0], 6.0, 1.0], [[560.0, 700.0, 480.0], 9.0, 0.3]], 0.9, 0.9, 1.4, 0.03, 0.4)
	s.tone(0.2, 2.8, 31.0, 29.0, 0.35, 0.8, 1.4, [[1.0, 1.0], [2.0, 0.4]])
	s.reverb(0.6, 2.8)
	return s


## Boğulanlar yüzeye çıkar: kabarcık ve ağızdan kaçan soluk.
func eller_kabarir() -> Synth:
	var s := Synth.new(1.8, false, 1665)
	for i in 16:
		s.tone(i * 0.07, 0.08, 260.0 + (i * 97) % 300, 520.0 + (i * 53) % 300, 0.2, 0.005, 0.04, [[1.0, 1.0]])
	s.voice(0.3, 1.1, [150.0, 196.0, 170.0], [[[500.0, 760.0], 7.0, 1.0], [[1300.0, 1500.0], 9.0, 0.4]], 0.25, 0.3, 0.6, 0.05, 1.0)
	s.reverb(0.5, 1.6)
	return s


## Kefe kalkar: zincir gerilir, demir uğuldar.
func terazi_kalkar() -> Synth:
	var s := Synth.new(2.4, false, 1666)
	for i in 7:
		s.tone(i * 0.11, 0.1, 900.0 - i * 40.0, 860.0 - i * 40.0, 0.25, 0.002, 0.05, [[1.0, 1.0], [2.41, 0.5], [3.9, 0.3]])
	s.tone(0.1, 2.0, 98.0, 131.0, 0.5, 0.4, 1.2, [[1.0, 1.0], [2.76, 0.3], [5.4, 0.12]])
	s.reverb(0.55, 2.2)
	return s


func terazi_gicir() -> Synth:
	var s := Synth.new(1.0, false, 1667)
	s.noise(0.0, 0.7, 620.0, 940.0, 9.0, 0.7, 0.1, 0.4)
	s.tone(0.05, 0.5, 210.0, 236.0, 0.3, 0.1, 0.3, [[1.0, 1.0], [2.8, 0.5]])
	s.reverb(0.4, 1.4)
	return s


## Zincir kopar, taş dibe gider.
func zincir_kopar() -> Synth:
	var s := Synth.new(2.0, false, 1668)
	s.tone(0.0, 0.5, 1400.0, 1250.0, 0.6, 0.001, 0.25, [[1.0, 1.0], [2.3, 0.6], [4.1, 0.4]])
	s.noise(0.0, 0.1, 3000.0, 1500.0, 1.0, 0.6, 0.001, 0.06)
	s.drum(0.55, 0.9, 46.0, 0.5)
	s.noise(0.55, 0.6, 500.0, 180.0, 0.9, 0.6, 0.005, 0.4)
	s.reverb(0.5, 1.8)
	return s


## Devin kolu yarıktan sarkar: deri taşa sürter, uykuda iner bir soluk.
func el_iner() -> Synth:
	var s := Synth.new(1.8, false, 444)
	s.noise(0.0, 1.3, 420.0, 160.0, 1.4, 0.7, 0.2, 0.6)
	s.voice(0.1, 1.5, [58.0, 47.0], [[[360.0, 240.0], 5.0, 1.0], [[760.0, 520.0], 7.0, 0.3]], 0.55, 0.3, 0.8, 0.02, 0.8)
	s.reverb(0.5, 1.8)
	return s


## Sayan el: yüne yumuşak bir vuruş ve devin genzinden bir "hımm".
func _el_sayar(pitch: float, salt: int) -> Synth:
	var s := Synth.new(0.8, false, salt)
	s.drum(0.0, 0.8, 74.0, 0.14)
	s.noise(0.0, 0.12, 700.0, 260.0, 1.0, 0.45, 0.004, 0.08)
	s.voice(0.06, 0.55, [pitch, pitch * 0.92], [[[300.0, 260.0], 6.0, 1.0], [[900.0, 800.0], 8.0, 0.18]], 0.4, 0.08, 0.3, 0.01, 0.5)
	s.reverb(0.35, 1.2)
	return s


func el_sayar_1() -> Synth:
	return _el_sayar(66.0, 445)


func el_sayar_2() -> Synth:
	return _el_sayar(73.0, 446)


## El kapar: hızla iner, yere vurur.
func el_kapar() -> Synth:
	var s := Synth.new(1.3, false, 447)
	s.noise(0.0, 0.22, 300.0, 1500.0, 1.1, 0.7, 0.12, 0.06)
	s.drum(0.2, 1.0, 48.0, 0.45)
	s.noise(0.2, 0.3, 900.0, 200.0, 0.9, 0.9, 0.002, 0.2)
	s.voice(0.2, 0.8, [84.0, 60.0], [[[520.0, 320.0], 5.0, 1.0], [[1000.0, 700.0], 7.0, 0.4]], 0.5, 0.05, 0.5, 0.03, 0.8)
	s.reverb(0.4, 1.4)
	return s


func _koyun(pitch: float, salt: int) -> Synth:
	var s := Synth.new(0.9, false, salt)
	s.voice(0.0, 0.7, [pitch, pitch * 1.06, pitch * 0.9], [[[620.0, 760.0], 7.0, 1.0], [[1500.0, 1700.0], 9.0, 0.5]], 0.5, 0.05, 0.25, 0.09, 0.35)
	s.reverb(0.4, 1.4)
	return s


func koyun_1() -> Synth:
	return _koyun(262.0, 448)


func koyun_2() -> Synth:
	return _koyun(214.0, 449)


## Sepet çekilir: halat gerilir, saz gıcırdar.
func sepet_ceker() -> Synth:
	var s := Synth.new(2.2, false, 450)
	for i in 5:
		s.tone(0.05 + i * 0.4, 0.3, 150.0 + i * 9.0, 190.0 + i * 14.0, 0.3, 0.06, 0.16, [[1.0, 1.0], [2.7, 0.6], [4.1, 0.35]])
		s.noise(0.1 + i * 0.4, 0.2, 1200.0, 600.0, 2.0, 0.25, 0.03, 0.1)
	s.reverb(0.35, 1.2)
	return s


## Yelbegen uzakta ayı ısırır: kuru bir çatırtı, ardından inen derin soluk.
func ay_isirik() -> Synth:
	var s := Synth.new(2.4, false, 431)
	for i in 4:
		s.noise(0.02 + i * 0.05, 0.09, 2600.0 - i * 380.0, 700.0, 1.6, 0.9 - i * 0.14, 0.002, 0.03)
	s.drum(0.05, 0.9, 46.0, 0.5)
	s.voice(0.25, 1.5, [92.0, 70.0, 52.0], [[[420.0, 260.0], 5.0, 1.0], [[900.0, 500.0], 7.0, 0.3]], 0.5, 0.35, 0.8, 0.02, 0.8)
	s.reverb(0.6, 2.0)
	return s


## Ay ağızdan kurtulur: suda ince bir çınlama.
func ay_donus() -> Synth:
	var s := Synth.new(1.6, false, 432)
	for i in 4:
		s.tone(i * 0.09, 0.9, 520.0 * [1.0, 1.25, 1.5, 2.0][i], 520.0 * [1.0, 1.25, 1.5, 2.0][i], 0.16, 0.01, 0.7, [[1.0, 1.0], [2.01, 0.3]])
	s.reverb(0.6, 1.6)
	return s


## Ninni: kısık, genizden, sözsüz bir kadın sesi; ezgi inici ve üç notada döner. Altında beşiğin gıcırtısı.
func ninni() -> Synth:
	var s := Synth.new(6.6, false, 411)
	var notes := [294.0, 330.0, 294.0, 247.0, 262.0, 294.0, 262.0, 220.0]
	for i in notes.size():
		var note: float = notes[i]
		var at := 0.05 + i * 0.79
		s.voice(at, 0.86, [note * 0.97, note, note * 1.012, note, note * 0.985], [[[380.0, 460.0, 350.0], 6.0, 1.0], [[1050.0, 900.0], 8.0, 0.35], [[2600.0], 9.0, 0.12]], 0.8, 0.16, 0.3, 0.02, 0.3)
		s.voice(at + 0.05, 0.8, [note * 0.501, note * 0.5], [[[300.0], 6.0, 0.5]], 0.25, 0.2, 0.3, 0.03, 0.5)
	for i in 4:
		s.tone(0.4 + i * 1.65, 0.3, 310.0 + (i % 2) * 60.0, 270.0 + (i % 2) * 90.0, 0.07, 0.08, 0.16, [[1.0, 1.0], [2.03, 0.6], [3.1, 0.4]])
	s.reverb(0.55, 1.8)
	return s


## Ninni kesildi: keskin bir soluk alış, sonra hiç.
func ninni_kesik() -> Synth:
	var s := Synth.new(0.9, false, 412)
	s.noise(0.0, 0.42, 700.0, 2900.0, 2.2, 1.0, 0.34, 0.05)
	s.voice(0.02, 0.38, [240.0, 420.0], [[[900.0, 1700.0], 5.0, 0.8]], 0.35, 0.3, 0.05, 0.2, 0.9)
	s.reverb(0.4, 0.8)
	return s


func sac_gerilme() -> Synth:
	var s := Synth.new(0.6, false, 413)
	for i in 9:
		s.pluck(i * 0.05, 180.0 + i * 38.0, 0.35, 0.2, 0.3)
	s.noise(0.0, 0.55, 500.0, 2400.0, 3.0, 0.5, 0.4, 0.1)
	return s


func sac_kamci() -> Synth:
	var s := Synth.new(0.8, false, 414)
	s.noise(0.0, 0.1, 1200.0, 5200.0, 1.4, 1.0, 0.03, 0.03)
	s.noise(0.08, 0.3, 3200.0, 300.0, 0.8, 1.5, 0.001, 0.08)
	s.drum(0.08, 1.0, 58.0, 0.2)
	s.reverb(0.25, 0.7)
	return s


func sac_cekil() -> Synth:
	var s := Synth.new(1.0, false, 415)
	s.noise(0.0, 0.8, 2600.0, 600.0, 2.0, 0.9, 0.1, 0.4)
	s.voice(0.05, 0.6, [360.0, 300.0, 210.0], [[[800.0, 1300.0, 700.0], 5.0, 0.8]], 0.5, 0.05, 0.4, 0.15, 0.8)
	s.reverb(0.35, 1.0)
	return s


## Taşa sürten uzun tırnaklar.
func tirnak_surt() -> Synth:
	var s := Synth.new(1.1, false, 416)
	for i in 5:
		s.noise(i * 0.035, 0.85 - i * 0.05, 1900.0 + i * 420.0, 2700.0 + i * 300.0, 14.0, 0.7, 0.08, 0.3)
	for i in 22:
		s.noise(s.rng.randf() * 0.85, 0.012, 3000.0, 1800.0, 2.0, 0.5, 0.001, 0.005)
	s.reverb(0.4, 1.1)
	return s


func _al_soluk(random_seed: int, pitch: float) -> Synth:
	var s := Synth.new(2.2, false, random_seed)
	s.noise(0.0, 0.8, 500.0, 1300.0, 1.8, 0.8, 0.5, 0.2)
	s.noise(0.95, 1.1, 1100.0, 380.0, 1.4, 1.0, 0.15, 0.7)
	s.voice(1.0, 0.9, [pitch, pitch * 0.92, pitch * 0.8], [[[620.0, 480.0], 5.0, 0.7]], 0.3, 0.2, 0.5, 0.25, 1.0)
	s.reverb(0.3, 0.9)
	return s


func al_soluk_1() -> Synth: return _al_soluk(417, 150.0)
func al_soluk_2() -> Synth: return _al_soluk(418, 132.0)


## Uzakta, çocuk avutur gibi kısık bir gülüş.
func al_gulus() -> Synth:
	var s := Synth.new(1.8, false, 419)
	for i in 5:
		var at := i * 0.2
		s.voice(at, 0.19, [420.0 - i * 24.0, 470.0 - i * 24.0, 380.0 - i * 24.0], [[[760.0, 1000.0], 5.0, 1.0], [[2200.0], 7.0, 0.3]], 0.8 - i * 0.1, 0.03, 0.1, 0.05, 0.5)
	s.reverb(0.7, 1.9)
	return s


## Can ruhun avucuna gelir: iki yürek atışı, ince bir tel.
func can_al() -> Synth:
	var s := Synth.new(1.0, false, 420)
	s.drum(0.0, 0.8, 70.0, 0.14)
	s.drum(0.2, 0.6, 62.0, 0.14)
	s.pluck(0.05, 587.0, 0.5, 0.9, 0.4)
	s.pluck(0.14, 880.0, 0.35, 0.8, 0.4)
	s.reverb(0.3, 0.8)
	return s


## Can kandile oturur: alev tutuşur, telden bir üçlü.
func can_koy() -> Synth:
	var s := Synth.new(1.6, false, 421)
	s.noise(0.0, 0.35, 300.0, 1600.0, 0.9, 0.8, 0.12, 0.14)
	for i in 3:
		s.pluck(0.06 + i * 0.09, [294.0, 440.0, 587.0][i], 0.7, 1.4, 0.45)
	s.reverb(0.4, 1.2)
	return s


func besik_gicir() -> Synth:
	var s := Synth.new(0.5, false, 422)
	s.tone(0.0, 0.36, 330.0, 270.0, 0.6, 0.08, 0.2, [[1.0, 1.0], [2.03, 0.6], [3.1, 0.4]])
	return s


## Bezirganın terazisi: iki kefe birbirini tartar; ince pirinç tınısı, ardında ipin gıcırtısı.
func terazi_tin() -> Synth:
	var s := Synth.new(0.9, false, 431)
	for hit: Array in [[0.0, 1480.0, 0.6], [0.16, 1240.0, 0.45], [0.3, 1490.0, 0.22]]:
		s.tone(hit[0], 0.5, hit[1], hit[1] * 0.997, hit[2], 0.002, 0.42, [[1.0, 1.0], [2.76, 0.5], [5.4, 0.2]])
	s.tone(0.1, 0.3, 240.0, 205.0, 0.16, 0.06, 0.18, [[1.0, 1.0], [2.03, 0.6]])
	return s


## Alp'i tutan atalardan biri susar: hömeyin içinden bir ses ayrılır, titrer, yarıda kesilir.
func ata_sustu() -> Synth:
	var s := Synth.new(3.2, false, 441)
	s.voice(0.0, 2.2, [98.0, 98.0, 96.0], [[[420.0, 520.0, 380.0], 5.0, 0.7], [[1100.0, 1350.0, 900.0], 9.0, 0.35]], 0.55, 0.2, 0.9, 0.004, 0.08)
	s.voice(0.05, 1.05, [147.0, 151.0, 139.0], [[[500.0, 640.0, 420.0], 4.0, 1.0], [[1300.0, 1500.0, 1000.0], 8.0, 0.4]], 0.9, 0.12, 0.05, 0.02, 0.16)
	s.noise(1.05, 0.9, 700.0, 240.0, 1.0, 0.22, 0.02, 0.6)
	s.reverb(0.7, 2.0)
	return s


## Son ata yorulur: tek ses titreyerek sürer, soluğu kısalır.
func ata_titrer() -> Synth:
	var s := Synth.new(2.8, false, 442)
	s.voice(0.0, 1.9, [147.0, 143.0, 149.0, 137.0, 128.0], [[[500.0, 600.0, 430.0], 4.0, 1.0], [[1300.0, 1450.0, 950.0], 8.0, 0.3]], 0.8, 0.2, 0.9, 0.035, 0.3)
	s.reverb(0.7, 1.8)
	return s
