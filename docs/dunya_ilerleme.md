# Dünya tasarımı: ilerleme

> `/dunya-tasarimi` komutunun tek doğru kaynağı. Yeni oturumda önce bu dosyayı oku, ilk bitmemiş maddeden sür.

## Aşamalar

- [x] 1. arastirma → `docs/arastirma_dunya.md` (web) ve kitap notları
  - [x] Web araştırması (`docs/arastirma_dunya.md`)
  - [x] Ögel, Türk Mitolojisi I–II (yaratıklar, Bayterek, Tamu, demircilik)
  - [x] İnan ve Esin (kam araçları, ayinler, gök ve yeraltı yolculuğu)
  - [x] Ögel, Kültür Tarihine Giriş ve Dede Korkut (silah, zırh, yemek, tüccar)
  - Kitap notları: `docs/kaynak_notlari/` (ogel_mitoloji, inan_esin, ogel_kultur)
- [x] 2. dokum → `docs/dunya_plani.md` (mevcut dünya, Bölüm A)
- [x] 3. tasarim → `docs/dunya_plani.md` Bölüm B (öneriler, B.8 öncelik sırası)
- [ ] 4. uygula → aşağıdaki DT maddeleri

## Uygulama maddeleri

`[~]` iskelet ya da yarım demektir; eksik kısmı yanında yazar. Genişletme: `docs/genisletme.md`.

Sıra `docs/dunya_plani.md` B.8'den. Her madde: değişiklik → ilgili testler → commit `[DT-xx] ...`.

- [x] DT-01 Ak Yazı: hendeğe yaya basamağı, yaya yolunu test et
- [x] DT-02 Adak nesnesi (`Offering`): taş yığını, heykele ok, ocağa saçı, ağaca bez; kayıt bayrağı, ödül (Tin / bound.open); test
- [x] DT-03 Kurgan Yazısı arazisi: sırtlar, hendekler, yükseltiler; ilgi noktaları ve adaklar; paint_level; testler
- [x] DT-04 Ak Yazı arazisi: sırtlar, dere yatağı, kök basamakları, ilgi noktaları; sapak kurganı
- [x] DT-05 Sarf eşyaları: GoodsData kullanımı (Heybe Enter), etkiler (Kurut, Kak Et, Ardıç Tütsüsü, Dağ Çiçeği Merhemi, Keçe Külü), simgeler, ganimet, dünyaya yerleşim, test
- [x] DT-06 Yeni takılar: Bakır Ayna, Dokuz Düğümlü Börk, Kızıl Şerit; simgeler, yerleşim, test
- [x] DT-07 Kam yetenekleri sistemi: SpellData, iki yuva, C/RT ve V/sol ok, Heybe Kam sekmesi, Tin bedeli, Davul büyüsü, kayıt, test
- [x] DT-08 Büyüler: Alazlama, Aba Töz, Kut Çekme, Yel Soluğu; yerleşim, test
- [x] DT-09 Geyik Boynuzu Tokmak takısı
- [x] DT-10 Kırılan duvar (`BreakableWall`) ve Oba gizli odası OBA-18 (Tamu'dan gelen kapı GN-01'de)
- [x] DT-11 Balbal Beyi mini boss ve OBA-18 ödülleri (Kızıl Şerit taşınırsa, Balbal Taşı Parçası)
- [x] DT-12 Üzüt düşmanı (sprite, ses, davranış, yerleşim, test)
- [x] DT-13 Azgın Ocak İyesi ve ocağa saçı
- [x] DT-14 Düşman karışımının bölgeselleşmesi (Orman, Mağara)
- [x] DT-15 Ulu Arçura ve Aşçıbaşı mini bossları
- [x] DT-16 Bezirgan (tüccar NPC, alış menüsü)
- [x] DT-17 Kol nesnesi ve ruh + kol bulmacası
- [~] DT-18 Siyah Tilki (Kurgan Yazısı kovalamacası) — eksik: açtığı kurgan odası, yaya kovalayanı çektiği çukur
- [x] DT-19 Demirci Tarkan Usta ve silah geliştirme
- [x] DT-20 Çomak ve Yay
- [~] DT-21 Bayterek'in Dalları — eksik: dört kat (kaz geçidi, Demir Kazık ve Yayuçı, ay dalı, güneş dalı)
  - [~] DT-21a (eksik: 110 × 170 boyut, dokuz kertik) Harita iskeleti ve geçiş (Ak Yazı kök kapısı ↔ kök dibi; gövdenin içi, bulut katı, beşinci kat, yuva; iki ağaç)
  - [x] DT-21b Kuzgun
  - [x] DT-21c Kara Kız
  - [x] DT-21d Hollotuk
  - [~] DT-21e Çevre: karo teması, gök arka planı, rüzgâr, hava — eksik: kendi göğü, bulut basamaklar, kat kat ışık, itici rüzgâr
  - [x] DT-21f Tuğrul (mini boss)
  - [~] DT-21g (eksik: alp'i taşıması, yavru çizimi, müzik) Kara Kuş (boss) ve Yer Ucu'na taşınma (taşınma DT-22'ye kaldı)
- [~] DT-22 Yer Ucu ve Tamu (kalanı Ertelenenler'de)
  - [~] DT-22a (eksik: Kara Alp) Yer Ucu: bozkır, ağaç ve kazık, Kara Kuş'tan iniş
  - [x] DT-22b Tamu iskeleti, ocak, Yek, Yer Ucu'ndan iniş
  - [~] DT-22c Erlik Han — eksik: müzik, üç son

## Kararlar

- **Kullanıcının yanıtı (DT-22 sonrası):** Peri Yüzüğü Kara Kuş ve Erlik arenalarında da işler; takıp takmamak oyuncuya kalmış. Kök yolu yapılmayacak, dönüş Kazık Yolu ile. Erlik ölünce şimdilik hiçbir şey olmuyor, sonlar sonraya kaldı.
- **Erlik Han (DT-22c):** Kendi çizimi yok: Kara Gölge'nin çizimi iki kat büyük, kızıl boyalı (Erlik'in yalnızca gölgesinin görülmesi ilkesine de uyar). Savaşın anahtarı "alacak": hanın ruhu zincirli; ruh zinciri çözünce Erlik alacağını almaya diz çöker. Müzik Albastı'nınki. Zafer bir son değil; üç son ve Asena'nın sırrı ayrı iş.
- **Tamu iskeleti (DT-22b):** Mağaranın altyapısı ve karo takımıyla kuruldu, bütünü yeraltı. Dinlenme yeri kutsal ağaç sahnesi "Ocak" adıyla ve iki mangalla; ayrı bir ocak nesnesi yapılmadı. Yek, Kara Gölge'nin kızıl boyalı biçimi. Kıl köprü şimdilik ortası açık tahta; zırh ağırlığıyla kopan köprü, Örs Kurbağası, Kordoy, Aldaçı, Yutpa ve Temir Kan yapılmadı. Tamu ↔ Oba kısayolu yok.
- **Yer Ucu (DT-22a):** Ak Yazı'nın altyapısından kuruldu (260 × 41 karo): kökün yanında ağaç, kazık ve Boz At'ın yeri, iki tümsek, dörtnalda atlanan hendek, doğuda uçurum. Kara Kuş'un "taşıması" yuvanın doğu kapısının ardındaki iniş çıkışıyla yapıldı (ayrı uçuş sahnesi yok). Ak Yazı ile kök yolu yapılmadı; dönüş Kazık Yolu ile. Yer Kara Alp NPC'si yok.
- **Kara Kuş (DT-21g):** Savaşın anahtarı ruh: havadayken kılıç %20 işler, yavrunun kara düğümünü ruh çözünce ana iner ve beş saniye yerde kalır. Düğümler yeniden bağlanır, böylece savaş birkaç döngü sürer. Hikâyedeki "suçun alp'te olmadığını anlar" sonu zafer yazısıyla ("KARA KUŞ YATIŞTI") ve yada taşının açıklamasıyla verildi. Müzik Yelbegen'inki. Alp'i Yer Ucu'na taşıması, Yer Ucu yapılınca (DT-22) arenanın çıkış kapısına bağlanacak.
- **Tuğrul (DT-21f):** Kendi çizimi yok: Kuzgun'un çizimi 2,2 kat büyük ve kızıl kahve boyayla. Kara polad sayısı beşte kaldı; ödül yalnızca kartal tüyü ve 900 Kut.
- **Bayterek çevresi (DT-21e):** Kendi karo teması (ak kayın kabuğu, öz odunu, solgun yosun) ve öğle havası (`bayterek.tres`: güçlü rüzgâr, açık pus) yapıldı. Arka plan Ak Yazı'nın sabah göğünden türedi, ufuktaki ağaç çıkarıldı. Bulut basamakları şimdilik tahta.
- **Hollotuk (DT-21d):** Yalnızca ruhla yenilir (kılıç ve büyü işlemez); ilk karşılaşmada alp'i ruhu kullanmaya zorlar. Yel Soluğu'nun onu itmesi planlanmıştı, yapılmadı: büyüler ona hiç işlemiyor.
- **Kara Kız (DT-21c):** Üzüt'ün ruha dönük biçimi; kendi çizimi yok, Ocak İyesi'nin kadın iskeleti koyu boyayla kullanılıyor (Ertelenenler). Ruhu "yanlış yöne" çekmesi, ruhu kendi yerine sürüklemek olarak yapıldı: alp ruhu kızın yerinden uzak tutarak geçmeli.
- **Kuzgun (DT-21b):** Uçarken çarpışmasız gider (bacadaki tahtalara takılmasın diye); yalnızca düşerken yere çarpar. Gagalama alp'in savunmasını aşar (doğrudan can), takla silkeler. Bayterek'te dört tane: bacada, iki dalda, yuva basamaklarında. Kendi çığlık sesi yok, `birds_flush` kullanılıyor.
- **Bayterek iskeleti (DT-21a):** Harita 100 × 130 karo (planda 110 × 170); önce tırmanış yolu kuruldu, katlar düşmanlarla birlikte genişleyecek. Şimdilik Oba'nın karo takımı ve Ak Yazı'nın sabah göğü kullanılıyor (DT-21e'de kendi teması). Gövdenin içi tahta basamaklı bir baca, dalların altındaki basamaklar aralığın altına dizili; tırmanılabilirlik `test_bayterek` içinde karo haritasında aranarak denetleniyor. Bölümde at yok: atlı gelen alp yaya varır.
- **Çomak ve Yay (DT-20):** Çomak kılıcın pozlarını kullanır (yeni çizim yalnızca silah). Yay nişan pozlarını kendisi çizer, bitirici mızrağın dürtüşüdür. Ok sayısı kayda geçmez: yükleyince ve dinlenince sadak doludur. Yay Bezirgan'da satılmıyor, kurganda bulunuyor; HUD'da ok sayacı yok, sayı Heybe'de görünür.
- **Demirci (DT-19):** Yalnızca silah güçlenir; zırh geliştirme Ertelenenler'de. Beş kara polad var, bu da bir silahı +5'e ya da iki silahı kısmen yükseltmeye yeter. Bedeller 300–2200 Kut.
- **Siyah Tilki (DT-18):** Ödülü şimdilik 800 Kut ve üç söz. Plandaki "tilkinin açtığı ikinci kurgan odası" ve "yaya kovalayanı çukura çekmesi" Ertelenenler'de. Mini boss değil, kovalamaca: düşman grubuna girmez, can barı yoktur.
- **Kol bulmacası (DT-17):** Ak Yazı'nın sırt altı kurganına kondu, Bakır Ayna kapının ardına taşındı. Ruhun kapıdan geçmesi için kapı 6. katmana (`body_only`) alındı. Süreli düğüm 5 sn tutar; kol düğüme ruh ipinden uzaktadır.
- **Bezirgan (DT-16):** İki yerde aynı tüccar duruyor (Kurgan Yazısı ıssız oba, Ak Yazı kervan konağı). Planda ok, kapama ve yay da vardı; ok ve yay henüz yok (DT-20), kapama atılabilir eşyası yok: şimdilik yalnızca beş sarf satıyor. Fiyatlar 50–120 Kut.
- **Mini bosslar (DT-15):** Ulu Arçura ve Aşçıbaşı yeni çizim almadı; Arçura ve Kazancı sayfaları büyütülüp boyandı. "Bir kez yenilme" `Enemy.once_id` ile ortaklaştı. Ulu Arçura'nın ödülü planda yoktu: üç ardıç tütsüsü verildi.
- **Azgın Ocak İyesi (DT-13):** Yalnızca Oba'nın yanmış çadırlarında (OBA-03). Kurgan Yazısı savaşsız bir bozkır geçidi olarak kaldığı için oradaki ıssız oba ocağı yalnızca adak olarak duruyor. Saçı kalıcıdır (adak kaydı); yatışan ocak dinlenmeyle yeniden azmaz.
- **Üzüt (DT-12):** Ayrı sprite çizilmedi; gölge klonunun sayfası küçültülüp soluk gök rengine boyandı (plan da klon çiziminden türetmeyi öneriyordu). Üzüt duvardan geçer, çarpışması yoktur. Kara Gölge'ye çarpmadığı için "yolu kapatan üzüt" bulmacası yerine Tin emen takipçi olarak yapıldı.
- **Balbal Beyi (DT-11):** Yeni sprite çizilmedi; Kara Gölge sayfası 1.35 kat büyütülüp taş rengine boyandı. Mini boss HUD'daki boss barını değil düşman barını kullanır. Ruhla yatıştırılan balbal kalıcı yatışır (düğüm kaydı). Odanın sonundaki Tamu kısayol kapısı Bölge 5 ile gelecek.
- **`needs_flag` bütün `Pickup` türlerine taşındı** (ilk olarak SpellPickup'taydı).
- **OBA-18'in girişi (DT-10):** Tırmanma olmadığından "duvara tutunup inmek" yerine çukurun doğu kenarına tek karoluk bir taş çıkıntı kondu. Çukura doğu kenarı izleyerek düşen alp çıkıntıya iner; ortadan düşen ölür. Oda kurgan tünelinin altında, x 131–168, y 37–40 (alçak tavan).
- **Büyülerin öğrenildiği yerler (DT-08):** Boss sonrası büyüler `SpellPickup.needs_flag` ile boss bayrağına bağlandı (yeni `GameManager.flag_set` sinyali). Kut Çekme Balbal Beyi ile birlikte DT-11'de yerleşecek.
- **Davul ve kalkan:** Davul vuruşu `can_be_blocked` açık bırakıldı; böylece kalkanlı düşman önden vurulunca `breaks_guard` ile sersemler.

- **Sarf eşyası kullanımı (DT-05):** Hızlı yuva yerine Heybe'den Enter ile, yalnızca dururken kullanılır. Dövüş ortasında kullanmak riskli kalır, yeni tuş gerekmez. Sayılar `GameManager.goods` ile kayda girer; eski kayıtta alan yoksa boş başlar.
- **Kızıl Şerit'in yeri (DT-06):** Planda Oba'nın gizli odası (OBA-18). Oda DT-10'da yapılacağı için takı orada yerleşecek; o zamana kadar dünyada yok.
- **Ak Yazı'daki kurgan (DT-04/06):** Bakır Ayna planda Kurgan Yazısı'nın gizli kurganındaydı; o odada zaten Yele Bağı var. Ayna, sözünün geçtiği Ak Yazı'daki tamga sahibinin kurganına alındı.
- **Kara Gölge'nin ganimeti:** Değişmedi; sarf eşyaları okçu, kurt ve Arçura'dan düşer.

- **Harita aracı:** Haritalar `tools/environment/level_map.gd` ile ASCII dökülür ve bir düzenleme dosyasıyla değiştirilir (editörsüz, tekrarlanabilir). Düzenleme dosyaları `tools/environment/edits/` altında saklanır.

- **Commit'lerde Claude ortak yazar satırı yok:** Kullanıcının kalıcı isteği (commitler yalnızca kendi adıyla).
- **Kitap metinleri:** Önceki oturumda çıkarılan düz metinler (`pdftotext` ve OCR) kullanıldı; sayfa numarası olarak basılı sayfa verilir, bulunamazsa `pdfN` yazılır. Metin dosyasında basılı sayfa: İnan = form-feed sayısı − 5, Ögel M1 = pdf − 13, M2 = pdf − 17, Esin Kozmoloji = form-feed sayısı, Esin İkon = form-feed − 1 (sayfa başlıklarıyla denetlendi).
- **Kitap notları depoda:** Ara notlar `docs/kaynak_notlari/` altında durur; kaynakçaya yalnızca oyuna giren unsurlar taşınır.

## Kullanıcıya sorular

## Ertelenenler

- **Ocak yakma (Alazlama):** Planda Alazlama sönmüş ocak ve mangalları yakıp karanlık geçidi aydınlatıyordu. Sönük ocak nesnesi henüz yok; Tamu ile (DT-22) ya da Oba gizli odasıyla (DT-10) birlikte yapılacak.

- **Siyah Tilki'nin kurganı ve tuzağı (DT-18):** Tilkinin açacağı ikinci kurgan odası (KY-09 altı) ve yaya kovalayanı dipsiz çukura çekmesi yapılmadı; şimdilik ödül Kut. Kurgan Yazısı'nın yeraltı haritası genişletilince eklenecek.

- **Zırh geliştirme (DT-19):** Planda demirci zırhı da güçlendiriyordu; şimdilik yalnızca silah. Zırhın savunma oranı kademeyle artırılabilir.

- **Ok sayacı ve ok türleri (DT-20):** HUD'da ok sayısı gösterilmiyor (Heybe'de var). Yanan ok, ıslık oku (Ögel ordu cildi) ileride sarf olarak eklenebilir.

- **Kara Kız'ın kendi çizimi (DT-21c):** Ocak İyesi'nin çizimi koyu boyayla kullanılıyor; uzun kara saçlı, ip tutan bir kız çizimi yapılmalı.

- **Bayterek'in kendi göğü ve bulut basamakları (DT-21e):** Gök katına özgü bulutlu arka plan (`build_backdrop.gd`) ve bulut biçimli basamak karosu yapılmadı; Ak Yazı'nın göğü ve tahta basamaklar kullanılıyor.

- **Tuğrul'un kendi çizimi (DT-21f):** Kuzgun çizimi büyütülüp boyanıyor; anka gibi, uzun kuyruklu, alacalı kanatlı bir kuş çizilmeli.

- **Kara Kuş'un kendi müziği, yavru çizimi ve fırtınası (DT-21g):** Yelbegen'in müziği kullanılıyor; yavrular kodla çizilen yuvarlaklar. Planlanan fırtına (rüzgârın alp'i itmesi) yapılmadı, faz 2 yalnızca tüy atışı.

- **Yapıldı (GN-01, `docs/genisletme.md`) — Tamu'nun kalanı (DT-22b):** Ocak dinlenme nesnesi, kıl köprü (zırh ağırlığıyla kopan), Yek'in kendi çizimi, Örs Kurbağası, Kordoy, Aldaçı, mini bosslar Yutpa ve Temir Kan, Pay-Tengis kıyısı, Tamu → Oba (OBA-18) tek yönlü kısayolu.

- **Erlik Han'ın kendi çizimi, müziği ve üç son (DT-22c):** Erlik Han için büyük boss çizimi ve müzik; savaştan sonra hanın ruhunun yazgısına göre üç son, Asena'nın "Seni buraya ilk ben getirmedim" sahnesi.
