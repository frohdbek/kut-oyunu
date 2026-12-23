class_name GirisMetni
extends RefCounted
## Giriş bölümünün bütün sözleri ve kısa sahneleri. Yer tutucudur: yalnızca bu dosya değişince bölümün anlatısı değişir.

## Öğretme ipuçları: [engelin önünde kaç saniye takılınca belirir, söz]. {eylem} atanan tuşa döner.
const LESSONS := {
	yuru = [2.5, "{move_left} {move_right}: Yürü"],
	zipla = [2.0, "{jump}: Zıpla"],
	in_asagi = [2.0, "{move_down} + {jump}: Tahtadan aşağı in"],
	takla = [1.5, "{roll}: Takla. Yuvarlanırken kütük değmez"],
	geri_takla = [0.0, "Kaya düşüyor! Geri yön + {roll}: Geri takla"],
	hafif = [1.0, "{light_attack}: Hafif saldırı"],
	agir = [2.0, "{heavy_attack}: Ağır saldırı. Hafif vuruş bu kazıktan seker"],
	hava = [2.0, "{jump}, havadayken {light_attack}: Havadan vur"],
	golge = [3.0, "Üst üste {light_attack}: Üçüncü vuruş yere serer"],
	dayaniklilik = [0.0, "Yeşil bar soluğun: vurdukça biter, bekleyince dolar"],
	blok = [0.5, "Kalkanı önünü tutuyor. {block} basılı: Sen de kendini koru"],
	savustur = [0.5, "Mızrak parlayınca tam o an {block}: Savuştur"],
	bitir = [0.0, "Sersemledi! {light_attack}: Şimdi vur"],
	kimiz = [0.0, "{heal}: Kımız iç. Durduğun yerde, sakinken"],
	kemer = [0.5, "{quick_1}: Kemerdeki keçe külünü bas"],
	yay_al = [0.0, "{light_attack}: Ok at"],
	ip_duz = [1.0, "{light_attack}: Karşıdaki ipi düz okla kes"],
	ip_capraz = [1.0, "{move_up} + ileri + {light_attack}: Çapraz at"],
	ip_yukari = [1.0, "{move_up} + {heavy_attack} basılı: Ger, sonra bırak. Kalın ipi ancak gergin yay keser"],
	ruh_uc = [0.5, "Ruhunla uç: perde yalnızca bedeni durdurur. Düğümün yanında {light_attack}: Çöz"],
	ruh_cik = [1.5, "{spirit}: Ruhunu ayır, bir daha bas: Bedene dön"],
	ruh_don = [1.0, "{spirit}: Bedenine dön. Mavi bar bitince ruh kendiliğinden döner"],
	kopar = [0.5, "Ruhunla gölgeye yaklaş, {light_attack}: Kutunu kopar"],
	bitirici = [0.0, "Kutsuz kaldı. Bedeninle yanına git, {light_attack}: Bitir"],
	agac = [1.0, "{interact}: Ağaçta dinlen. Can dolar, yol kaydolur, Kut güce döner"],
	kut_geri = [1.0, "Kut'un düştüğün yerde kaldı. Bir daha ölmeden dokun"],
	at_yaklas = [1.0, "Koşma, vurma: Ata yürüyerek yaklaş"],
	at_dugum = [1.0, "Atın kutu düğümlü. {spirit}: Ruhunla çöz"],
	at_bin = [1.0, "{interact}: Bin"],
	at_sol = [0.0, "{move_left}: Sola asıl!"],
	at_sag = [0.0, "{move_right}: Sağa asıl!"],
	at_dortnal = [0.5, "{move_right}: Dörtnal. {jump}: Hendeği atla"],
	at_vur = [0.0, "At üstünde {light_attack}: Hızlıyken vuruş ağırdır"],
}

const YAY := "Nöbetçinin eski yayı. Kirişi çürümüş, çok dayanmaz."
const KIRIS := "Yayın kirişi koptu."
const SADAK := "Sadağın dibinde birkaç ok daha varmış."
const AT_URKTU := "At ateşi görünce doğuya kaçtı."

## Kısa sahneler: sırayla oynanan adımlar. `at` bir önceki adımdan sonra beklenen süre (sn); `do` bölümdeki işlev;
## `look` kameranın alp'e göre baktığı yer (px); `line` söz, `speaker` varsa Asena söyler.
const SCENES := {
	kesilen_agac = [
		{at = 0.2, do = "silence_axe", look = Vector2(70, -46)},
		{at = 1.8, do = "fell_tree"},
		{at = 2.6, shake = 7.0, do = "scare_birds"},
		{at = 2.2, do = "turn_night", line = "Obanın kayını devrildi."},
		{at = 1.6, look = Vector2.ZERO},
		{at = 0.8},
	],
	dusus = [
		{at = 0.3, do = "tear_kut", sound = "kut_rip", shake = 5.0},
		{at = 1.6, line = "Kutun bedeninden koptu."},
		{at = 3.4, do = "show_asena"},
		{at = 1.6, line = "Kalk. Bedenin orada, sen buradasın.", speaker = true},
		{at = 3.6, do = "hide_asena"},
		{at = 0.8},
	],
}
