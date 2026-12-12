# Düzeltmeler ilerlemesi

Kullanıcının oyun testinden çıkan düzeltme ve eklemeler (`.claude/commands/duzeltmeler.md`). Her madde bitince işaretlenir; commit `[OD-xx]` ile başlar.

## A. Hatalar
- [x] OD-01 Albastı → Kara Orman: merdiven, tepede geçit, savaşta mühürlü giriş
- [x] OD-02 Ak Yazı → Bayterek: görünür geçit
- [x] OD-03 Yelbegen'in ortasında vuruş işlemiyor
- [x] OD-04 Tepegöz'ün ortasında vuruş işlemiyor
- [x] OD-05 Kara Orman: kurtların yanındaki kapanlar
- [x] OD-06 Kara Orman girişi: üstteki duvar açık, kütükler ayrık

## B. Denge
- [x] OD-07 Balta zayıflasın
- [x] OD-08 Silah, zırh, takı düşme olasılığı %2
- [x] OD-09 Balta Kara Orman'da, mızrak 3. ya da 4. haritada
- [x] OD-10 Mağaraya özgü düşmanlar
- [x] OD-11 Tamu'ya özgü düşmanlar ve mini bosslar
  - [x] OD-11a Örs Kurbağası (yeni çizim; ölünce kızgın demir)
  - [x] OD-11b Kordoy (körükten doğan kuş, zehirli bulut)
  - [x] OD-11c Aldaçı (Erlik'in elçisi, yanında büyü susar)
  - [x] OD-11d Yek'in kendi çizimi
  - [x] OD-11e Mini boss Yutpa
  - [x] OD-11f Mini boss Temir Kan
  - [x] OD-11g Erlik Han'ın kendi çizimi

## C. Bosslar
- [x] OD-12 Albastı'nın gölge klonları yalnızca ruhla yok edilir
- [x] OD-13 Boss giriş sahneleri
- [x] OD-14 Yelbegen faz 2
- [x] OD-15 Aşçıbaşı'na yeni saldırılar
- [x] OD-16 Erlik Han arenası alevlerle aydınlanır

## D. At ve bozkır
- [x] OD-17 Atı çağırma
- [x] OD-18 At sesleri
- [x] OD-19 Bozkır müziği
- [x] OD-20 Kurgan Yazısı: yılkı azalsın, arka planda koşan sürü
- [x] OD-21 Kurgan Yazısı'nın doğu kapısı anlamlı engel olsun
- [x] OD-22 Kurgan Yazısı'nın ortasındaki aşağı kapı
- [x] OD-23 Kurgan Yazısı'nın ortasındaki kaya

## E. Bölgeler ve çevre
- [x] OD-24 Kara Kuş'tan sonra Yer Ucu'na görünür yol
- [x] OD-25 Bayterek'in basamak ve zeminleri ak kayın
- [x] OD-26 Tamu'da ruh ışığı

## F. Yeni sistemler
- [x] OD-27 Düşme hasarı
- [x] OD-28 Harita ekranı ve haritadan Kazık Yolu

## Kararlar
- **OD-28 Harita:** `MapScreen` (M, sağ çubuğa basış ya da duraklatma menüsündeki Harita). Açıkken oyun durur.
  - **Görünüş:** Bölgeler batıdan doğuya, yürünen sırayla dizilir; çizimleri bölümlerin kendi karolarından üretilir (`tools/ui/build_map.gd`, piksel başına 2×2 karo). Bölüm değişince yeniden üretilmezse `test_harita` hata verir.
  - **Açılma:** Gezilen yerler 8 karoluk parçalarla açılır, kayda geçer (`seen`). Eski kayıtta bu iz yoktur; bağlı kazıkların ve son ağacın çevresi açık başlar, gerisi gezdikçe açılır. Gidilmemiş komşu bölge, yolun ağzında "?" ile belli olur.
  - **İşaretler:** Alp, kutsal ağaçlar, bağlı kazıklar, karşılaşılan bosslar ve düşen Kut (son ikisi istenmemişti, yararlı diye eklendi).
  - **Kazık Yolu:** Kazıkta E aynı haritayı açar; yalnızca gidilebilecek kazıklar seçilir, Enter (A) yola çıkarır. Eski liste menüsü (`TravelMenu`) kaldırıldı. Haritaya M ile bakarken yolculuk yoktur: kazığın anlamı kalsın.
- **OD-27 Düşme hasarı:** Havadaki en yüksek noktadan inişe ölçülür: 224 px'e (14 karo) kadar yaralamaz, sonra %12'den başlayıp artar, 480 px'te (30 karo) öldürür. Zırh, takla ve dokunulmazlık korumaz. Sayılar `PlayerStats` "Düşme".
  - **At:** Düşüşün %60'ı sayılır; yaralayan iniş alp'i attan da düşürür. Yele Bağı buna karışmaz, o yalnızca vuruşu tutar. Vurulup attan düşmek eskisi gibi, ayrıca düşme hasarı yok.
  - **Denetim:** `tools/environment/fall_audit.gd` bütün haritaların yüksek kenarlarını listeler, `test_dusme` yeni bir tanesi çıkınca hata verir. Oba, Kara Orman ve bozkırlarda yol üstünde yaralayan iniş yok. Tamu'da kıl köprünün altındaki 18 karoluk düşüşe ortadan bir tahta kondu. Mağarada ve Tamu'da basamaklı kuyulardan basamak atlayıp düşmek yaralar.
  - **Bayterek:** Gövde 79 karo; tam hasarla her kayma ölüm olurdu. Orada düşüşün yarısı sayılır (`Level.fall_scale` 0,5): kısa kayma yaralamaz, gövdeyi boydan boya düşen ölür.
- **OD-26 Tamu'da ruh ışığı:** `KutLight` (`FlickerLight`'tan türer), `Level.kut_light` açık bölgede alp'e eklenir; yalnızca Tamu'da açık. Işık alp'in göğsündedir, ruh çıkınca ruhla gider. Ruhu mühürleyen takı (Peri Yüzüğü) takılınca 0,7 sn'de söner, çıkınca yanar. Düşük efektte hale ve titreme yok, gerçek ışık kalır: yolu görmek ayara bağlı olmasın. Tamu'nun kendi ışığı değişmedi.
- **OD-25 Bayterek karoları:** Basamaklar tahta kalas yerine ince ak kayın dalı (`_twig`), taş döşeme yerine lifli, kara kertikli, yosunlu dal sırtı (`_limb_color`). Yuva ve bulut dalları topraktı, ak kabuk oldu. Kök dibindeki zemin toprak kaldı: orası henüz yer. Çarpışma değişmedi.
- **OD-24 Yer Ucu'na yol:** Geçit boşluktaydı, oyuncu kenardan düşerek geçiyordu. Yuvanın doğu kapısının ardına basamak basamak inen bir dal ve ucuna kökle sarılı eşik (`KokEsigi`) kondu; eşi Yer Ucu'nda inilen yerde.
- **OD-23 Ortadaki kaya:** Yuvarlak kaya kaldı ama kuyunun ağzına oturdu (kullanıcı kararı): düz tepesi zeminle aynı hizada, atla takılmadan geçilir (`KapakTasi`). Ruh düğümü çözünce kaya oynar, kuyudan düşer, yer sarsılır; mezar odasının zemini kırılır ve kaya içine gömülü kalır (çarpışması yok, yolu kapatmaz). Kaya sığsın diye kuyu üç karo genişlikte. Kuyu açıkken yalnızca yaya düşer, atlı geçip gider. Tümseğin çimsiz tepesi de düzeldi (`paint_level.gd` açık göğü dolu sayıyordu). Kayıt bayrağı aynı.
- **OD-22 Ortadaki alt kapı:** Gizli kurganın mezar odasından yüzeye çıkan dromosun kapısı; içeriden açılan kısayol olarak kaldı. Tahta kapı yerine **kurgan kapı taşı** (taş söve, kurt tamgası yarısı kazınmış) kondu. Dışarıdan E ile üç kısa söz okunur (`ShortcutGate.locked_lines`). Kayıt bayrağı aynı. Kapı taşının ölüyü içeride tutması [YORUM].
- **OD-21 Kurgan Yazısı'nın doğu kapısı:** Kapı aslında Kara Orman'ın batı kayasında (`YaziGate`), Yazı'dan gelince ilk görülen yer. Düz tahta kapı yerine **devrik kayın** kondu: kökünden sökülmüş ak kabuklu bir ağaç, kök tabağı Yazı'ya dönük bir duvar gibi dikili, kırık gövdesi ormana yatar. Yazı tarafından "Kökü dikili; ormandan itilir" der; ormandan E ile itilince kayın devrilip kayanın kenarından düşer. Kayıt bayrağı aynı (`yazi_kapisi`): eski kayıtta açılmış kapı açık kalır. `ShortcutGate` genelleşti: `topple` açısı verilirse kalkmak yerine devrilir, `open_sound` ile kendi sesi. Ormanın Yazı'ya kapanışı, orman iyesinin yol kesmesi [YORUM].
- **OD-20 Kurgan Yazısı'nın atları:** Çevredeki yılkı 13'ten 7'ye indi (Herd1 3, Herd2 4). Arka plana `DistantHerd` kondu: yakın paralaks katmanının çocuğu, sırtın çizgisini katmanın resminden okur, dokuz yılkı 22 sn dörtnala geçer, 33 sn görünmez; oynanışa dokunmaz, Düşük efektte çizilmez. Yakın tepeler oyun zemininin arkasında kalıyordu, sürü görünsün diye katman 50 px yukarı alındı; böylece sırttaki balbal ve ağaç silüetleri de göründü.
- **OD-19 Bozkır müziği:** `bozkir` (65 sn, döngü): iki telli kopuzun ağır ezgisi, alt tel ve beşlisiyle dem, ikinci yarıda uzaktan hömey, dört ölçüde bir çok hafif davul. `Level.music` yeni alan; Kurgan Yazısı, Ak Yazı ve Yer Ucu'nda çalar, savaş bölgeleri sessiz kalır. Ortam sesi müziğin altında sürer. Yeraltına inilen yerde müzik susar.
- **OD-17 Atı çağırma:** H / gamepad aşağı ok (`call_horse`). Alp ıslık çalar; at bulunmuşsa, alp yayaysa ve hem alp hem at aynı `HorseZone` içindeyse at dörtnala kalkıp alp'in arkasına gelir ve orada bekler. Alp 640 px uzaklaşır ya da bölgeden çıkarsa at kazığına döner. Bölgenin dışında ıslık boşa gider, altyazı "At bu yola giremez." der. Çağırma biçimi kaynakta bulunamadı: ıslık [YORUM]. Kontroller tablosuna eksik büyü tuşları da eklendi.
- **OD-18 At sesleri:** Toynak adımda tek ve yumuşak, dörtnalda çift vuruş; zemin taşsa (yeraltı, `step_sound`) kuru tıkırtı: `hoof`, `hoof_walk`, `hoof_stone`, `hoof_walk_stone`. Kişneme çağrıya cevapta ve attan düşünce, burun solutması binişte ve çağrılan at varınca, soluk dörtnalda 2–3,5 sn'de bir; ıslık çağırma sesi. Binicisiz koşan at da toynak sesi çıkarır. Zemin türü ayrımı yalnızca yüzey/yeraltı düzeyinde (karo türüne bakılmadı).
- **OD-16 Erlik'in otağı:** Otağa beş sönük mangal kondu (`arena_brazier.tscn`, `Kindling`). Savaş başlayınca kapıdan tahta doğru 0,18 sn arayla tutuşurlar: hale, gerçek ışık (`FlickerLight.lit`), gölge ve kıvılcım birlikte. Alp ölünce söner, zaferden sonra yanık kalır. Genel çözüm: herhangi bir arenaya `arena_fires` grubunda `Kindling` konunca aynısını yapar. Düşük efektte hepsi birden yanar.
- **OD-15 Aşçıbaşı:** Hamleleri kazan sayısına bağlandı, ruhla kazan düşürmek savaşı değiştirsin diye. İki kazanla uzaktakine ikisini birden boşaltır: önüne 40, 80 ve 120 px'e üç gölcüklük kaynar sel (daha uzun hazırlık). Tek kazanla eskisi gibi tek gölcük. Kazansız kalınca öfkelenir: kepçe kombosu üç vuruşa çıkar, üçüncüsü atılarak vurur ve yere serer.
- **OD-14 Yelbegen faz 2:** Yarı canda canı tam dolar ve en büyük canı iki katına çıkar (420 → 840 değil, `stats.max_health × health_scale`); ölünce ya da yeniden başlayınca eski cana döner. Ay yutma kaldı ama arena artık kararmaz: ay karnındayken derisi soluk ışır, vuruşu ağırlaşır. Dev %20 büyür (`CharacterVisual.size_scale`, ayak noktasından), derisi yanık kızıla döner, gövdesinde beş açık yara (`yelbegen_yarali.gd`). Yeni hamleler: topuzu söküp bir kez daha indirir (dört dalga), koşup duvara çarpınca da dalga yürür.
- **OD-13 Boss girişleri:** Göktürk harfleri elle çizilmedi: `tools/ui/build_runes.gd` gerçek Old Turkic harflerini (Unicode) geliştirme makinesindeki yazı tipinden (Windows: Segoe UI Historic) piksel piksel basıp `assets/ui/runes/` içine PNG yazar; oyun yazı tipine bağlı değildir. Yazımlar sesçil aktarım, ünlüler kısmen yazıldı. İlk girişte kamera boss'a kayar, kara şeritler iner, alp kilitlenir, boss bekler (3,2 sn); onay, saldırı, zıplama ya da duraklat tuşu geçer. Görülünce kayda geçer (`giris:<arena>`), sonraki denemelerde yalnızca 1,4 sn'lik ad bandı çıkar, oyunu durdurmaz. Mini bosslarda giriş yok.
- **OD-12 Albastı'nın hayaletleri:** "Hayalet" Albastı'nın faz 2'de çağırdığı gölge klonları olarak yorumlandı (Oba'daki Üzüt zaten yalnızca ruhla ve büyüyle dağılıyordu; klonlar kılıçla tek vuruşta ölüyordu, istenen fark buydu). Klonlar artık Üzüt kuralını izliyor: kılıç ve ok içinden geçer (klon saydamlaşıp dalgalanır, ruh sesi çıkar), yalnızca ruh kutunu koparınca ya da büyü değince dağılır. Bedendeyken yarı saydam, ruh çıkınca tam görünür. Klonlar ruhun bulabilmesi için `enemies` grubuna girdi; bölüm sıfırlanınca yeniden doğmaz, söner.
- **OD-11g Erlik'in çizimi:** Kara Gölge'nin iskeleti ve hamleleri korundu (saldırı verisi değişmesin), çizim iki kat yerel boyda yapıldı: demir taç, boynuz, kara bıyık ve sakal, kızıl astarlı kara kaftan. Eski sahnede `Visual.scale = 2` yön değişince `scale.x` ±1'e döndüğü için Erlik yarı eninde görünüyordu; bu da düzeldi. Kara Kız hâlâ Ocak İyesi'nin çizimini koyu boyayla kullanıyor (Bayterek düşmanı, OD-11'in kapsamı Tamu): Ertelenenler'de.
- **OD-11f Temir Kan:** Erlik'in borcuna benzemesin diye kalıcı bir zırh kuralı seçildi: üç demir pul kılıcın yalnızca %35'ini geçirir, ruh her koparışta bir pul düşürür (geri gelmez). Üç saldırıda bir örs çekicini yere indirir, iki yanına Örs Kurbağası'nın kızgın demirini saçar. Orta katın doğu ucuna, kıl köprünün ötesindeki demirhaneye kondu; Yek2 alt salona taşındı.
- **OD-11e Yutpa:** Yutulan beden kıpırdayamaz; yalnızca ruh çıkabilir (`Player.swallowed_by`, girişleri keser). Ruh içeriden kutunu koparınca canavar bedeni tükürür ve uzun sersemler. Peri Yüzüğü takılıysa ya da Tin yoksa beş saniye sonra kendiliğinden tükürür, beden bu arada erir: yüzüğü takan oyuncu için de kaçış var ama pahalı. Ödülü yalnızca Kut (900); kara polad sayısı CLAUDE.md'de beş yerde sabit olduğu için eklenmedi.

- **OD-01:** Arenanın sağ ucuna beş tahta basamaklı kuyu açıldı; tepesinde doğuya giden üç karo yüksekliğinde geçit, Kara Orman çıkışı geçidin ucunda. Geçit kurgan tünelinden iki sıra kayayla ayrık (çıkış alanı tünele taşmasın diye). Sihirli kapı olarak arenanın mevcut çıkış kapısı (sis) kuyunun ağzına taşındı ve gök rengine boyandı: savaştan önce ve savaş boyunca kapalı, zaferle açılır.

- **OD-02:** Kök kapısı ovanın ortasından doğu kayasının dibine taşındı; kayaya beş karo yüksekliğinde bir ağız açıldı, çıkış ağzın içinde. Kapıdan kayanın içine yürünür. Bayterek tarafında sol kenar zaten açıktı, dokunulmadı.
- **OD-03:** Yelbegen'in vuruş alanı yalnızca 46 px genişliğindeydi (çarpışma kutusuyla aynı); alp devin içine girince kılıç alanın dışında kalıyordu. Vuruş alanı gövdenin çizimine göre 92 × 120 px yapıldı, çarpışma kutusu değişmedi.
- **OD-04:** Tepegöz'de göz kuralı korundu; ortadaki vuruşun işlememesinin nedeni oyuncuya gösteriliyor. Gövdeye vuran her kılıç yüzükten seker: yüzük bedendeyken de parlar, genişleyen bir halka çizer ve çınlar (`ring_glance`). Böylece oyuncu "yüzük koruyor, ruhla koparmalı" ipucunu alır. Gövde vuruş alanı da 84 × 110 px'e genişletildi ki seken vuruş her yerde fark edilsin.
- **OD-05:** Kurgan tarafındaki üç kurdun (KaraKurt3–5) arasındaki iki kapan (JawTrap5, JawTrap6) kaldırıldı. Testler artık kurtların 80 px yakınında kapan olmadığını denetliyor.
- **OD-06 (duvar):** "Girişin üstündeki duvar" olarak, giriş kayasının üstünden göğe kadar yükselen sol kenar sütunu yorumlandı. Kurgan Yazısı'na giden geçit (`ExitToYazi`) bu sütuna açılıyormuş gibi görünüyordu. Sütun kalktı; öbür bozkır uçları gibi bu uç da açık.
- **OD-06 (kütükler):** İlk iki kütük 7 karo arayla asılıydı; salınımları (yaklaşık 4,5 karo) üst üste biniyordu. Yüzeyde ikinci kütüğe yetecek uzunlukta yer olmadığı için (bir yanda kazıklı çukur, öbür yanda okçu kulesi, ilk kuyu ve kurtlar) ikinci kütük ve çerçevesi kaldırıldı. Yüzeyde iki kütük kaldı, aralarında okçu kulesi duruyor. Test, aynı kattaki iki kütüğün 12 karodan yakın olmadığını denetliyor.
- **OD-07 (balta):** Önce: kılıcın üç vuruşluk dizisi 1,58 sn'de 78 hasar (saniyede ~49, staminanın her birimine 1,44); baltanın iki vuruşluk dizisi 1,57 sn'de 76 hasar (saniyede ~48). Balta aynı hasar hızına üstüne her dizide yere serme, kalkan yarma ve ilk vuruşta uzun sendeletme ekliyordu, bu yüzden açıkça üstündü. Sonra: ilk vuruş 28 hasar, kısa sendeleme (`force` LIGHT, duruş hasarı 38 kaldı ki Kara Gölge yine sendelesin), toparlanma 0,36 sn; ikinci vuruş 38 hasar, 32 stamina, toparlanma 0,5 sn; ağır vuruş 58 (42 stamina), koşu vuruşu 40 ve yalnızca sendeletir, hava 34, takla 24. Yeni dizi 1,67 sn'de 66 hasar (saniyede ~40, staminanın her birimine 1,2). Balta artık kılıçtan yavaş ve az hasarlı; karşılığında kalkan yarma ve yere serme gücü duruyor.
- **OD-08:** Keçe aba (Abası Okçu) ve gölge zırhı (Kalkanlı Gölge) %2'ye indi; düşen silah artık yok, takı hiç düşmüyordu. Sarf eşyaları (kurut, kak et, ardıç tütsüsü, keçe külü) %10–12'de kaldı: taşıma sınırı (`max_carry`) dolunca zaten düşmüyorlar, dinlenince de dolmuyorlar; daha seyrek olursa kımızın yanında bir anlamları kalmaz. Test bütün düşman tablolarında silah, zırh ve takının %2,5'i aşmadığını denetliyor.
- **OD-09:** Balta Oba'nın kazıklı tepesinden Kara Orman'a, kurtların yatağı ile kısayol kapısı arasına, bir kütüğün yanına taşındı (kurtlar bekçi). Mızrak Kalkanlı Gölge'nin ganimetinden çıktı; Tepegöz'ün Mağarası'nın derin geçidinde, kemik yığınının yanında saplı duruyor (`PlantedSpear`, yeni çizim `planted_spear.gd`). Önceki kayıtlarda bulunmuş silahlar `weapon:<id>` ile kaldığı için eski oyunlar bozulmaz. Mızrağın açıklaması mağaraya göre yazıldı; hanın balbal ruhları parçası gölge zırhında kaldı.
- **OD-10:** Mağaranın içindeki Oba düşmanlarının yerine yeni bir tür geldi: **Kulaklı**, Er-Töştük'teki yerin dibinin kulaklı devlerinden (Ögel M1 s. 540, 544–545). Yeni çizimi var. Kör Tepegöz'ün ses kuralını bölgeye yayıyor: sessiz yürüyen alp yanından geçebilir, koşan ya da vuran duyulur. Mağara bu sayede gizlenerek geçilen bir yere dönüşüyor ve Tepegöz'ün ikinci fazına hazırlık oluyor. Üç Kara Gölge ve bir Kalkanlı Gölge kalktı, yerlerine dört Kulaklı kondu. Kalkanlı Gölge'lerden ikisi kaldı (plan B.1: "azalır"); yamaçtaki kurtlar ve okçular dağ eteğinde, açıkta oldukları için kaldı. Mağaranın düşman ailesi artık Kazancı, Kulaklı ve Aşçıbaşı.

## Kullanıcıya sorular
- **Boss adlarının Göktürk yazımı** (`tools/ui/build_runes.gd`, `WORDS`): Albastı, Yelbegen, Tepegöz, Kara Kuş, Erlik için harf seçimleri ses aktarımıdır; bir Göktürk yazısı bilenin bakması iyi olur.

## Ertelenenler
- **Kara Kız'ın kendi çizimi:** Bayterek'te; Tamu işleri önce geldi. Ocak İyesi'nin koyu boyalı çizimi iş görüyor.
