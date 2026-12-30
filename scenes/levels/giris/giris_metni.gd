class_name GirisMetni
extends RefCounted
## Giriş bölümünün bütün sözleri ve kısa sahneleri (docs/giris_sozleri.md). Üç soru bırakır, hiçbirini cevaplamaz:
## kayını kim kesti, ben kimim, neden ölmedim? Öğretici yazılar hikâye anlatmaz: önce tuş, sonra ne yaptığı.

## Öğretme ipuçları: [kaç saniye sonra belirir, söz]. Engelin hemen önünde çıkar, geçilince kaybolur. {eylem} atanan tuşa döner.
const LESSONS := {
	yuru = [0.3, "{move_left} {move_right}: Yürü"],
	zipla = [0.0, "{jump}: Zıpla"],
	in_asagi = [0.0, "{move_down} + {jump}: Gövdeden aşağı in"],
	takla = [0.0, "{roll}: Takla at. Yuvarlanırken kütük değmez"],
	geri_takla = [0.0, "Gövde düşüyor! Geri yön + {roll}: Geri takla at"],
	hafif = [0.0, "{light_attack}: Hafif saldırı"],
	agir = [0.0, "{heavy_attack}: Ağır saldırı. Bu gövdeyi hafif vuruş kırmaz"],
	hava = [0.0, "{jump}, havadayken {light_attack}: Havadan vur"],
	golge = [0.0, "{light_attack} üst üste: Üçüncü vuruş yere serer"],
	dayaniklilik = [0.0, "Yeşil bar dayanıklılığın. Vurdukça azalır, bekleyince dolar"],
	blok = [0.0, "{block} basılı: Kalkanla korun. Önden vuruş ona işlemez"],
	savustur = [0.0, "{block}: Mızrak parladığı an bas, savuştur"],
	bitir = [0.0, "{light_attack}: Sersemledi, şimdi vur"],
	kimiz = [0.0, "{heal}: Kımız iç, canın dolar. İçerken korunmasızsın"],
	kemer = [0.2, "{quick_1}: Kemerdeki keçe külünü kullan, canın dolar"],
	ip_yay = [0.2, "{switch_weapon}: Kırık Yay'ı eline al"],
	ip_duz = [0.2, "{light_attack}: Karşıdaki ipi düz okla kes"],
	ip_capraz = [0.2, "{move_up} + ileri + {light_attack}: Çapraz ok at"],
	ip_yukari = [0.2, "{move_up} + {heavy_attack} basılı: Yayı ger, sonra bırak. Kalın ip böyle kopar"],
	ruh_uc = [0.1, "Ruhunla düğüme uç, {light_attack}: Çöz"],
	ruh_cik = [0.2, "{spirit}: Ruhunu çıkar. Bedenin geçemediği perdeden ruhun geçer"],
	ruh_don = [0.3, "{spirit}: Bedenine dön. Mavi bar bitince kendiliğinden dönersin"],
	kopar = [0.1, "Ruhunla gölgeye uç, {light_attack}: Kutunu kopar"],
	bitirici = [0.0, "Bedeninle gölgenin yanına git, {light_attack}: Bitir"],
	agac = [0.0, "{interact}: Dinlen. Canın dolar, oyun kaydolur"],
	dinlendin = [0.0, "Dinlendin. Oyun kaydoldu"],
	at_yaklas = [0.2, "Ata yürüyerek yaklaş. Koşarsan kaçar"],
	at_dugum = [0.2, "{spirit}: Ruhunu çıkar, atın düğümünü çöz"],
	at_tanimaz = [0.1, "Boz At seni tanımadı. {spirit}: Ruhunu çıkar, düğümünü çöz"],
	at_bin = [0.1, "{interact}: Ata bin"],
	at_sol = [0.0, "{move_left}: Sola asıl!"],
	at_sag = [0.0, "{move_right}: Sağa asıl!"],
	at_dortnal = [0.2, "{move_right}: Dörtnal"],
	at_vur = [0.0, "{light_attack}: At üstünde vur. Hızlandıkça ağırlaşır"],
}

## Gün batımı bölümünün (GunBatimi) ipuçları ve sözleri.
const SUNSET_LESSONS := {
	yilki = [0.0, "Boz At yılkının içinde. Önce onu al"],
	kos = [0.6, "{move_left} basılı: Güneşe doğru sür"],
	atla = [0.0, "{jump}: Hendeğin üstünden atla"],
	vur = [0.0, "{light_attack}: Geçerken vur. Hızlandıkça ağırlaşır"],
	domuz = [0.0, "Üstüne sür, {light_attack}: Vur ve geç. Sonra dön"],
	domuz_atla = [0.0, "{jump}: Üstünden atla"],
	bin = [0.0, "{interact}: Ata bin. Domuz yayaya gelmez"],
	bagla = [0.4, "{interact}: Attan in, atını bağla"],
}
const AKSAM := "Bu gece nöbet sende. Gün batmadan gözcü ateşine var." ## Açılışın sonu
const ATES_UZAK := "Batıda gözcü ateşi göründü. Nöbet yerin orası." ## Domuzdan sonra
const DOMUZ_KENAR := "Boz At ona sırtını dönmüyor."
const KOPUK_IP: Array[String] = ["İp koparılmış. Kesilmemiş."] ## Gözcü ateşindeki kazık, o gece

## Nöbet yerinde kalanlar (NobetYeri); hepsi yarım kalır.
const NOBET_YERI: Dictionary[String, Array] = {
	Centik = ["Her gece bir çentik. Sonuncusu yarım.", "Dipteki çentikler çok eski. Onları sayan kalmamış."],
	Aski = ["Yaylık boş, kiriş kopuk. Yanında yarım yontulmuş bir yay kolu.", "Sahibi yayını onaracakmış. Dönmemiş."],
	Ardic = ["Nöbete gelen bu ardıca bir bez bağlar. Seninki daha yok."],
	IzSozu = ["Kendi nal izlerin. Akşam buradan geçtin."],
	YilkiSozu = ["Yılkının izi. Hepsi koşmuş, hiçbiri dönmemiş."],
	DomuzSozu = ["Soğumuş. Derisinin altındaki korlar sönmemiş."],
	Cadir = ["Yatak soğuk. Eyer duruyor, at yok."],
}
const ORMAN: Array[String] = ["Ağaçlar sık. İçeride ışık yok.", "Orman yol vermiyor. Oba öbür yanda."] ## Batıdaki orman
const DOGU_ORMANI: Array[String] = ["Orman burada sık. Geçilmez.", "Oba ormanın ardında. Yol yok."] ## Alp'in çadırının doğusu, akşam
## Alp'in yanan çadırı: akşam gördüğü eşyalar
const CADIR: Dictionary[String, Array] = {
	CadirKazan = ["Kazan devrilmiş. İçindeki daha soğumamış."],
	CadirAski = ["Yedek kaftanın. Yarısı duruyor."],
}
const NOBET := "Bu gece nöbet senin. Aşağıda oba uyuyor." ## İlk uyanış, bölümün adı silinince
const UYANIS := "Nöbette uyuyakaldın. Aşağıda oba uyuyor." ## Gün batımından gelenin ilk sözü
const YAY := "Kırık Yay. Üst kolu çatlak, iple sarılmış. Birkaç atış ya dayanır ya dayanmaz."
const KIRIS := "Kırık Yay ikiye ayrıldı."
const SADAK := "Sadağın dibinde birkaç ok kalmış."
const DONUS := "Toprak seni almadı. Biri seni bırakmıyor." ## Asena, yalnızca ilk ölümden sonra
const AT_URKTU := "At ateşe yaklaşmadı. Doğuya kaçtı."

## Kısa sahneler: sırayla oynanan adımlar. `at` bir önceki adımdan sonra beklenen süre (sn); `do` bölümdeki işlev;
## `look` kameranın alp'e göre baktığı yer (px); `close` kameranın alp'e yaklaşma payı; `line` söz, `speaker` varsa Asena söyler.
const SCENES := {
	manzara = [
		{at = 0.2, look = Vector2(96, -40)},
		{at = 1.7, do = "start_axe"},
		{at = 1.2, line = "Aşağıda biri ağaç kesiyor. Gecenin bu vaktinde."},
		{at = 3.6, look = Vector2.ZERO},
		{at = 1.2},
	],
	golgeler = [
		{at = 0.1, look = Vector2(190, -10)},
		{at = 1.5, line = "Ağaçların arasında birileri duruyor. Obadan değiller."},
		{at = 3.0, look = Vector2.ZERO},
		{at = 1.1},
	],
	bekci = [
		{at = 0.1, look = Vector2(178, -12)},
		{at = 1.6, do = "guard_step", sound = &"axe_ground", shake = 2.0},
		{at = 0.9, do = "guard_step", sound = &"axe_ground", shake = 2.6},
		{at = 1.1, do = "guard_turn"},
		{at = 0.9, do = "guard_slam", sound = &"block", shake = 5.0},
		{at = 1.0, look = Vector2.ZERO},
		{at = 1.1, do = "guard_free"},
	],
	# Doruk: kayın devrilir, obanın kutları göğe çekilir, sıra alp'e gelir; Asena onu tutar.
	dusus = [
		{at = 0.1, do = "silence_axe", look = Vector2(10, -58)},
		{at = 2.4, do = "fell_tree"},
		{at = 2.4, shake = 7.0},
		{at = 1.2, line = "Obanın kayını devrildi. O ağaca kimse balta vurmazdı."},
		{at = 4.4, do = "raise_kuts", sound = &"kut_goc"},
		{at = 2.2, line = "Obadan ışıklar kalkıyor. Uyuyanların kutu göğe çekiliyor."},
		{at = 4.9, look = Vector2.ZERO},
		{at = 0.9, do = "pull_kut", close = 1.0},
		{at = 1.5, do = "tear_kut", sound = &"kut_rip", shake = 5.0},
		{at = 1.3, line = "Kutun koptu. Biri seni adınla çağırdı, adını duyamadın.", close = 0.35},
		{at = 3.9, do = "howl", sound = &"uluma", shake = 1.5},
		{at = 1.6, do = "show_asena"},
		{at = 1.8, line = "Kalk. Bedenin orada, sen buradasın.", speaker = true, close = 0.8},
		{at = 3.8, do = "hide_asena", close = 0.0},
		{at = 0.9, do = "burn_oba"},
		{at = 2.2},
	],
	# Kopuşu önceki bir oyunda izlemiş olana: sözsüz, kısa
	dusus_kisa = [
		{at = 0.1, do = "silence_axe", look = Vector2(10, -58)},
		{at = 1.3, do = "fell_tree"},
		{at = 1.8, do = "raise_kuts", sound = &"kut_goc", shake = 6.0},
		{at = 2.2, look = Vector2.ZERO, do = "pull_kut", close = 0.8},
		{at = 1.4, do = "tear_kut", sound = &"kut_rip", shake = 5.0},
		{at = 1.2, do = "howl", sound = &"uluma", close = 0.0},
		{at = 0.9, do = "burn_oba"},
		{at = 1.4},
	],
	# Dördüncü son (OT-186): aynı gece, aynı kadraj. Ulumanın geldiği yerde ses yoktur.
	birakilis = [
		{at = 0.1, do = "silence_axe", look = Vector2(10, -58)},
		{at = 2.4, do = "fell_tree"},
		{at = 2.4, shake = 7.0},
		{at = 1.2, line = "Kayın bir daha devrildi. Bu geceyi biliyorsun."},
		{at = 4.0, do = "raise_kuts", sound = &"kut_goc"},
		{at = 2.2, line = "Işıklar yine kalkıyor. Bu kez sıranı bekliyorsun."},
		{at = 4.9, look = Vector2.ZERO},
		{at = 0.9, do = "pull_kut", close = 1.0},
		{at = 1.5, do = "tear_kut", sound = &"kut_rip", shake = 5.0},
		{at = 1.3, line = "Kutun koptu. Kimse seni çağırmadı.", close = 0.35},
		{at = 3.9, do = "hold_breath", look = Vector2(-10, -98)},
		{at = 2.2, do = "cut_cord", sound = &"ip_kopma", shake = 2.5},
		{at = 0.9, do = "rise_away", look = Vector2(-16, -150), close = 0.0},
		{at = 4.2, do = "fall_empty", look = Vector2(10, -6)},
		{at = 1.7, do = "show_asena"},
		{at = 2.0, do = "howl_mute", close = 0.5},
		{at = 3.4},
	],
	# İlk ölüm: çukurun dibi
	gomulme = [
		{at = 0.2, close = 0.7, sound = &"topragin_alti"},
		{at = 0.8, do = "trickle", shake = 1.5},
		{at = 0.7, do = "trickle", shake = 2.5},
		{at = 0.6, do = "drop_boulder"},
	],
	donus = [
		{at = 0.1, close = 0.8},
		{at = 1.0, do = "return_kut"},
		{at = 1.5, sound = &"kut_recover", shake = 1.0},
		{at = 0.9, do = "stand_up", close = 0.0},
		{at = 0.8, do = "greet_asena"},
		{at = 1.0, line = DONUS, speaker = true},
		{at = 4.0},
	],
}
const VARIS: Array[String] = ["Ateş geçip gitmiş. Ses yok.", "Kapılar açık. Obadan kimse yok."] ## Oba'ya varış
