# Giriş bölümü planı: Gözcü Sırtı (OT-78)

> **Durum: uygulandı (2026-12-23).** Üç öneri onaylandı: 9. odadaki zorunlu ölüm kaldı, yay ödünç, at burada alışıyor. Süreler oynanarak ayarlanacak. Sözler ve sahneler `scenes/levels/giris/giris_metni.gd` içinde.

## Gün batımı (OT-93 – OT-97): Gözcü Sırtı'ndan önceki bölüm

> **Durum: uygulandı (2026-12-25).** Oyuncu obayı önce sağlam görür. Sahne `scenes/levels/giris/gun_batimi.tscn` (1749 × 39), betiği `gun_batimi.gd`, haritası `gun_batimi_ot93.js`. Uzaklıklar obadan batıya ölçülür (`GunBatimi.AT`). `tests/test_gun_batimi.gd` baştan sona tuşlarla oynar ve süreleri yazar.

Bölüm **batıya, güneşe doğru** akar (sağdan sola): gözcü ateşi obanın batısındadır, o gece aynı yol doğuya dönülür. Geri dönen gün yoktur; ışık, gök ve güneş yalnızca ilerledikçe döner (`BozkirSaati`).

| Parça | Süre | Ne olur |
|---|---|---|
| Açılış | 41 sn | İki kareden sonra söz yok: rüzgâr, uçan kazlar, dumanı tüten oba, otlayan yılkı. Kamera alp'e iner, varmadan denetim oyuncuya geçer. Bir saniyeden sonra her tuş geçer. Tek söz sonundadır |
| Boz At | 15 sn | Yılkının içinde otlar. Yürüyerek yaklaşma ve şahlanma; ruh düğümü yok |
| Dörtnal | 65 sn | Yılkı yanında koşar ve ayrılır, kuşlar, ilk hendek, dere, uzun yokuş ve sırtın manzarası, beş talim kazığı, yılkının dönüşü, üç hendek, gölcük, ürken yılkı. En uzun ara 10 saniyeyi geçmez |
| Sessiz yol | 30 sn | Müzik susar, at çekinir; yarık toprak, kırık çamlar, uzaktan ağır bir adım |
| Azılı domuz | 55–60 sn | Aşağıda |
| Korlar | 9 sn | Domuz yıkılır, hava kararır, korlar sönmez. Kimse açıklamaz |
| Son bozkır | 35 sn | Dövüş yok: yıldızlar, geride yanan ocaklar, ileride büyüyen gözcü ateşi |
| Ateş | 18 sn | Attan inilir, at bağlanır, alp oturur, uyur; gece ilerler, at ipini koparıp kaçar. Gözcü Sırtı aynı kareden, aynı ateşin başında açılır |

**Domuz** (`scenes/bosses/yaban_domuzu/`): at sırtında, gidip gelerek dövüşülür. Koşar (üstünden atlanır), dibinde oyalanana dönüp savurur, dişiyle toprağı yarar (dalga atlanır). Yarı candan sonra iki kez koşar, toprağı iki yana yarar. İlk vuruş attan düşürmez. Düşene at kendi gelir, domuz o arada saldırmaz. Ölen dövüşün başında, at üstünde uyanır.

**O gece:** Uyanışta uzaktan bir kişneme duyulur, kazıkta kopuk ip durur; atın kaçışını oyuncu görür, uyuyan alp görmez. 10. odada at alp'i tanımaz, düğümü baştan bağlıdır; ruh çözünce tanır, bir daha şahlanmaz. Gölcük ve hendek kesildi, koşu 38 karo kısaldı.

**Kayıtlar:** Gün batımından önce başlanmış yarım girişler (`giris:gb` bayrağı olmayanlar) buraya uğramaz, atın eski evcilleştirmesi onlarda sürer. "Girişi Atla" iki bölümü de atlar.

> **5. turda değişenler (OT-128 – OT-134, 2026-12-26).** Aşağıdaki plan ilk hâlidir. İpucu artık engelden hemen önce çıkar. Balballar uyanmaz, yerlerinde uzaktan görülen üç gölge durur. Kayının devrilişi, obanın kutlarının göğe çekilişi, alp'in kutunun kopuşu ve yangın tek bir doruk sahnesindedir (köprüden sonra). Yayın adı Kırık Yay'dır. Oba'ya varış ayrı sahnedir.

## Yeniden kuruluş 2 (OT-190 – OT-195, 2026-12-27)

Harita: `docs/giris_haritasi.svg`. Soldan sağa: **kilitli orman → nöbet yeri → bozkır → alp'in çadırı → yanmış orman → yağmalanmış Oba**. Aşağıdaki odaların sırası ve dersleri aynıdır, engellerin görünüşü değişti.

| Ders | Eskiden | Şimdi |
|---|---|---|
| Zıpla, in | Toprak basamak, iskele | Sökülmüş çam: kütük, kök tablası, gövde (`devrik_cam.tscn`) |
| Takla, geri takla | Kaya geçidi, düşen kaya | Ağaçlara takılmış iki gövde; birinden kütük sarkar, öbüründen yanan parça düşer, dal yığınını yıkar |
| Hafif, ağır, havadan | Üç kazık | Üç kuru ağaç: ince, budaklı, kovuk |
| Blok, savuşturma | Taş köprü | İki dere yarığının arası |
| Beden ve ruh | Taş kemer | İki yaşlı ağacın kovuğu (`kovuk_agac.tscn`) |
| İlk ölüm | Tavandan kaya | Çöken dere kıyısı, üstüne yanan gövde |
| At | Bozkır | Yakılıp ezilmiş geniş yol |

- **Alp'in çadırı:** Akşam ocağı tüter, kazanı, eyeri, kaftanı yerindedir (`alp_cadiri.tscn`). Gece aynı yerde yanar (`yanan_cadir.tscn`, `UzakAtes`): kızıllığı ölü domuzdan sonra ufukta belirir, yaklaştıkça büyür. Yaya yol 63 saniyedir.
- **Orman:** Akşam geçilmez (`OrmanSiniri`). Gece ortasından bir yarık açılmıştır; derinliğini `YanginOrmani` çizer, açıklıklarda (`clearings`) duman çekilir, ufuktaki oba görünür.
- **Sol orman:** Hep kilitli. Girişindeki iki gövdede Mezar Yolu'ndaki tırnak izleri ve saç vardır; hiçbir yerde açıklanmaz.
- **Kayıtlar:** `giris:harita4` eski kayıttaki yeri 330 sütun kaydırır; çadıra varan (`giris:cadir`) orada uyanır.

## Yeniden kuruluş (OT-174 – OT-180)

- Gün batımında sola, geceden sonra sağa: iki bölüm aynı bozkırdır. Nöbet yeri yolun batı ucu, ardı geçilmez ormandır.
- Haritaya 90 sütun eklendi; aşağıdaki oda sütunları bunun öncesine aittir, güncel yerler `gozcu_sirti.gd` içindeki `COLUMN` ve `ROOMS`.
- Yarmak, Kut, güçlenme ve Kut'u geri alma dersleri Oba'nın başına geçti. Girişteki ilk ölüm kaldı, Kut düşürmez.

## Kısaca

- **Yer:** Yağmalanmış Oba'nın batısında, obayı gören bir sırt. Alp o gece gözcüdür.
- **Süre:** 10–15 dakika. Bölüm baştan sona doğuya akar, son oda Oba'nın girişine açılır.
- **Fikir:** Oyuncu ilk iki odada aşağıdaki vadiden gelen **balta seslerini** duyar. Kimse açıklamaz. Ses kesilince yer sarsılır, balballar uyanır. Oba'da kesik kayın kütüğünü görünce o sesin ne olduğunu kendisi bağlar.
- **Öğretme kuralı:** Önce engel, sonra ipucu. Oyuncu engeli birkaç saniyede geçerse ipucu hiç görünmez. İpuçları tek satırdır, atanan tuşu ve kullanılan cihazı gösterir.
- Büyü öğretilmez, davuldan ve büyüden söz edilmez.

## Hikâye akışı

| An | Ne olur | Nasıl anlatılır |
|---|---|---|
| Açılış | Bugünkü beş karenin ilk ikisi kalır (kutların doğduğu ağaç, çürüyen kök) | Açılış sahnesi |
| Sırt | Alp ateşin başında uyanır. Ufukta obanın ışıkları, vadiden düzenli balta sesi | Ses ve arka plan |
| Kesilen ağaç | Balta susar, uzakta büyük bir ağaç devrilir, yer sarsılır, kuşlar kaçar | Tek kısa sahne, söz yok |
| Uyanan balballar | Sırttaki balbalların gölgesi kalkar: ilk düşman | Oyun içinde |
| Yanan oba | Ufuktaki ışıklar kızıla döner, alp aşağı koşmaya başlar | Arka plan değişir |
| Düşüş | Alp'in kutu bedeninden kopar, beden diz çöker. Asena ilk kez görünür | Kısa sahne: açılışın kalan üç karesinin yerini alır |
| Oba kapısı | At ateşten ürküp doğuya kaçar. Alp obaya yaya girer | Oyun içinde |

Hanın suçu, kayının neden kesildiği ve alp'in kam soyundan geldiği burada **söylenmez**. Asena'nın yalnızca iki sözü olur: "Kalk. Bedenin orada, sen buradasın." ve "Unutmayan ağaca dokun."

## Odalar

| # | Oda | Süre | Öğretilen | Engel nasıl öğretir |
|---|---|---|---|---|
| 1 | **Gözcü ateşi** | 1 dk | Yürüme, zıplama, platformdan inme | Kaya basamaklar, ardından gözcü iskelesi: yol iskelenin tahtasının altından geçer, tek çıkış tahtadan aşağı inmektir |
| 2 | **Dar geçit** | 1 dk | Takla, geri takla | Alçak bir sallanan kütük takla ile geçilir. Çıkmazda arkaya düşen kayadan geri takla kurtarır |
| — | *Kesilen ağaç* | 15 sn | | Kısa sahne |
| 3 | **Balballar** | 2 dk | Hafif, ağır, havadan saldırı, dayanıklılık | Önce üç çürük kazık: biri hafif, biri yalnızca ağır, yüksekteki yalnızca havadan vuruşla kırılır. Sonra iki yavaş Kara Gölge. Barı boşalan oyuncuya dayanıklılık o an anlatılır |
| 4 | **Mızraklı gölge** | 2 dk | Blok, savuşturma, sersemletme, bitirici | Tek Kalkanlı Gölge, dar köprüde. Önden vuruş işlemez. İlk iki saldırısı yavaştır; savuşturunca açılan bitirici ipucuyla gösterilir |
| 5 | **Gözcü çadırı** | 1 dk | Kımız, kemer | Çadırda ilk tulum ve bir keçe külü. Yaralı girmeyen oyuncuyu zorlamaz, ipucu canı azalınca çıkar |
| 6 | **Yarık** | 2 dk | Yay: yönler, gererek atış | Yerde ödünç bir yay ve on ok. Karşı kıyıda asılı üç köprü ipi: düz, çapraz, yukarı. Üçüncüsü kalındır, yalnızca iyice gerilmiş ok keser. Köprü inince yayın kirişi kopar |
| — | *Düşüş* | 30 sn | | Köprünün ucunda kut kopar |
| 7 | **Perde** | 2 dk | Bedenden ayrılma, düğüm çözme, kut koparma | Bedenin geçemediği perde. Ruh düğümü çözer, ardında tek Kara Gölge'nin kutunu koparıp geri döner |
| 8 | **Yalnız ağaç** | 1 dk | Kutsal ağaç, dinlenme, gelişim | Bez bağlı ağaç. Toplanan Kut ilk yükseltmeye yeter |
| 9 | **Çöken yol** | 1 dk | Ölüm ve Kut'u geri alma | Ağacın ötesinde yol çöker, alp ölür ve ağaçta dirilir. Çukurun kenarında artık inilebilen basamaklar vardır; Kut dipte parlar |
| 10 | **Yılkı düzü** | 2 dk | Atı evcilleştirme, binme, atlı atlama ve vuruş | Aşağıda |

Dirilme yeri 8. odaya kadar gözcü ateşidir. Oyuncu daha erken ölürse yalnızca bulunduğu odanın başına döner, Kut düşmez.

## Atın evcilleştirildiği yer (10. oda)

Çukurun dibinden doğuya çıkılınca açık bir düzlük gelir. Boz At burada, eyerli ama başıboştur.

1. **Yaklaşma:** Koşan ya da vuran alp'ten kaçar, yürüyene izin verir. Üç kısa yaklaşma yeter.
2. **Düğüm:** Atın kutu da bağlıdır. Ruh düğümü çözer (7. odanın tekrarı).
3. **Binme:** İlk binişte at üç kez şahlanır. Oyuncu her seferinde atın attığı yönün tersine basar. Kaçıran düşer, hemen yeniden dener; can gitmez.
4. **Dörtnal:** Oba'ya uzun bir koşu: bir hendek atlanır, yoldaki iki gölge atlı vuruşla biçilir.
5. **Oba kapısı:** At ateşten ürker, alp iner, at doğuya kaçar. Oba'daki boş kazık ve doğuya giden izler buna bağlanır.

Boz At sonra Kurgan Yazısı'nın batı kazığında bekler, artık düğümsüzdür ve ıslığa gelir.

## Oyunun geri kalanına etkisi

- **Yeni oyun** burada başlar. Eski kayıtlar etkilenmez: kaldıkları yerden sürer, bu bölüme uğramaz.
- **Atlama:** Bölümü bir kez bitiren oyuncuya Yeni Oyun'da "Girişi atla" sorulur. Atlayan, Oba'da kımızı ve atı bulunmuş olarak başlar.
- **Yay** Ak Yazı'da kalır; buradaki ödünçtür ve bölümden çıkmaz.
- **Kurgan Yazısı'ndaki at düğümü** yalnızca atı henüz bulmamış eski kayıtlarda görünür.
- **Oba** olduğu gibi kalır. Ata odası ruhun ikinci, daha zor alıştırması olur.
- Oba'ya geçince geri dönülmez; yol çöken köprüyle kapanır. Haritada küçük bir parça olarak görünür.

## Yapılacak işler

1. Bölümün iskeleti, haritası ve baştan sona tuşlarla yürüyen test
2. Öğretme sistemi: engeli geçemeyene ipucu gösteren alan (`LessonZone`)
3. Kazıklar, köprü ipleri, ödünç yay
4. Atın yaklaşma ve şahlanma anları
5. İki kısa sahne; hepsi tek yer tutucu dosyadan okunur ki sonra kolay değişsin
6. Yeni oyun, atlama ve eski kayıt bağlantıları
7. Işık (alacakaranlıktan geceye, sonra kızıla) ve sesler

Karolar, düşmanlar, ağaç, at ve ruh nesneleri hazırdır. Yeni çizim olarak köprü ipi, çürük kazık ve uzaktaki devrilen ağaç gerekir.

## Kaynak notları

- Kesilen kutlu kayın, balbal ruhları, kutun kopması ve Asena `docs/kaynakca.md` içinde vardır; yeni bir inanç eklenmez.
- Gözcülük, balta seslerinin anlatımı, ata yaklaşma ve şahlanma oyunu `[UYDURMA]` olarak yazılacak.

## Onayda karar verilenler (üçü de öneri gibi)

1. **Zorunlu ölüm (9. oda):** Önerim kalsın. Oyuncunun suçu değildir, bir şey yitirmez ve Kut'u geri alma kuralı en açık böyle öğrenilir. Öteki seçenek yalnızca ipucuyla anlatmaktır.
2. **Yay:** Önerim ödünç olması. Baştan verilirse Ak Yazı'daki ödül anlamını yitirir.
3. **Atın baştan alışması:** Önerim bu bölümde tanışıp Kurgan Yazısı'nda kavuşmak.
