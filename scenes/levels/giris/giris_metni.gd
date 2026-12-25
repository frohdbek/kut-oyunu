class_name GirisMetni
extends RefCounted
## Giriş bölümünün bütün sözleri ve kısa sahneleri (docs/giris_sozleri.md). Üç soru bırakır, hiçbirini cevaplamaz:
## kayını kim kesti, ben kimim, neden ölmedim? Öğretici yazılar hikâye anlatmaz: önce tuş, sonra ne yaptığı.

## Öğretme ipuçları: [engelin önünde kaç saniye takılınca belirir, söz]. {eylem} atanan tuşa döner.
const LESSONS := {
	yuru = [2.5, "{move_left} {move_right}: Yürü"],
	zipla = [2.0, "{jump}: Zıpla"],
	in_asagi = [2.0, "{move_down} + {jump}: Tahtadan aşağı in"],
	takla = [1.5, "{roll}: Takla at. Yuvarlanırken kütük değmez"],
	geri_takla = [0.0, "Kaya düşüyor! Geri yön + {roll}: Geri takla at"],
	hafif = [1.0, "{light_attack}: Hafif saldırı"],
	agir = [2.0, "{heavy_attack}: Ağır saldırı. Bu kazığı hafif vuruş kırmaz"],
	hava = [2.0, "{jump}, havadayken {light_attack}: Havadan vur"],
	golge = [3.0, "{light_attack} üst üste: Üçüncü vuruş yere serer"],
	dayaniklilik = [0.0, "Yeşil bar dayanıklılığın. Vurdukça azalır, bekleyince dolar"],
	blok = [0.5, "{block} basılı: Kalkanla korun. Önden vuruş ona işlemez"],
	savustur = [0.5, "{block}: Mızrak parladığı an bas, savuştur"],
	bitir = [0.0, "{light_attack}: Sersemledi, şimdi vur"],
	kimiz = [0.0, "{heal}: Kımız iç, canın dolar. İçerken korunmasızsın"],
	kemer = [0.5, "{quick_1}: Kemerdeki keçe külünü kullan, canın dolar"],
	ip_duz = [1.0, "{light_attack}: Karşıdaki ipi düz okla kes"],
	ip_capraz = [1.0, "{move_up} + ileri + {light_attack}: Çapraz ok at"],
	ip_yukari = [1.0, "{move_up} + {heavy_attack} basılı: Yayı ger, sonra bırak. Kalın ip böyle kopar"],
	ruh_uc = [0.5, "Ruhunla düğüme uç, {light_attack}: Çöz"],
	ruh_cik = [1.5, "{spirit}: Ruhunu çıkar. Bedenin geçemediği perdeden ruhun geçer"],
	ruh_don = [1.0, "{spirit}: Bedenine dön. Mavi bar bitince kendiliğinden dönersin"],
	kopar = [0.5, "Ruhunla gölgeye uç, {light_attack}: Kutunu kopar"],
	bitirici = [0.0, "Bedeninle gölgenin yanına git, {light_attack}: Bitir"],
	agac = [1.0, "{interact}: Dinlen. Canın dolar, oyun kaydolur, Kut harcanır"],
	kut_geri = [1.0, "Ölünce Kut düştüğün yerde kalır. Yeniden ölmeden git, al"],
	at_yaklas = [1.0, "Ata yürüyerek yaklaş. Koşarsan kaçar"],
	at_dugum = [1.0, "{spirit}: Ruhunu çıkar, atın düğümünü çöz"],
	at_tanimaz = [0.3, "Boz At seni tanımadı. {spirit}: Ruhunu çıkar, düğümünü çöz"],
	at_bin = [1.0, "{interact}: Ata bin"],
	at_sol = [0.0, "{move_left}: Sola asıl!"],
	at_sag = [0.0, "{move_right}: Sağa asıl!"],
	at_dortnal = [0.5, "{move_right}: Dörtnal"],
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
const DOMUZ_KENAR := "Boz At ona sırtını dönmüyor."
const KOPUK_IP: Array[String] = ["İp koparılmış. Kesilmemiş."] ## Gözcü ateşindeki kazık, o gece

const NOBET := "Bu gece nöbet senin. Aşağıda oba uyuyor." ## İlk uyanış, bölümün adı silinince
const UYANIS := "Nöbette uyuyakaldın. Aşağıda oba uyuyor." ## Gün batımından gelenin ilk sözü
const YAY := "Senden önceki nöbetçinin yayı. Kirişi çürümüş, çok dayanmaz."
const KIRIS := "Kiriş koptu. Yayı burada bıraktın."
const SADAK := "Sadağın dibinde birkaç ok kalmış."
const DONUS := "Toprak seni almadı. Biri seni bırakmıyor." ## Asena, yalnızca ilk ölümden sonra
const AT_URKTU := "At ateşe yaklaşmadı. Doğuya kaçtı."

## Kısa sahneler: sırayla oynanan adımlar. `at` bir önceki adımdan sonra beklenen süre (sn); `do` bölümdeki işlev;
## `look` kameranın alp'e göre baktığı yer (px); `close` kameranın alp'e yaklaşma payı; `line` söz, `speaker` varsa Asena söyler.
const SCENES := {
	kesilen_agac = [
		{at = 0.2, do = "silence_axe", look = Vector2(70, -46)},
		{at = 1.8, do = "fell_tree"},
		{at = 2.6, shake = 7.0, do = "scare_birds"},
		{at = 2.2, do = "turn_night", line = "Obanın kayını devrildi. O ağaca kimse balta vurmazdı."},
		{at = 3.0, look = Vector2.ZERO},
		{at = 1.4},
	],
	dusus = [
		{at = 0.3, do = "pull_kut", close = 1.0},
		{at = 1.5, do = "tear_kut", sound = "kut_rip", shake = 5.0},
		{at = 1.6, line = "Kutun koptu. Biri seni adınla çağırdı, adını duyamadın."},
		{at = 4.4, do = "show_asena"},
		{at = 1.6, line = "Kalk. Bedenin orada, sen buradasın.", speaker = true},
		{at = 3.6, do = "hide_asena", close = 0.0},
		{at = 0.8},
	],
}
