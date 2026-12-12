# Düzeltmeler 2 ilerlemesi

Kullanıcının ikinci oyun testinden çıkan maddeler (`.claude/commands/duzeltmeler-2.md`). Her madde bitince işaretlenir; commit `[OD2-xx]` ile başlar.

## A. Hatalar
- [x] OD2-01 Bezirgan bedava satıyor; demirciyi de denetle
- [x] OD2-02 Kurgan Yazısı'nın mezar odasından yüzeye dönüş
- [x] OD2-03 Duvardan geçme: bütün geçitlerin denetimi, kalıcı test
  - [x] OD2-03a Tepegöz'ün Mağarası çıkışı: gök renkli sis kapı
  - [x] OD2-03b Bayterek'in Dalları girişinin üstündeki duvar
  - [x] OD2-03c Tamu girişinin karoları ve arka planı
- [x] OD2-04 Ak Yazı'da at: çağırma, yolda düşme
- [x] OD2-05 Bayterek'in ilk dinlenme ağacı kalksın
- [x] OD2-06 Kara Orman'ın ilk okçusunun basamağı
- [x] OD2-07 Eşya düşme oranı

## B. Albastı
- [x] OD2-08 Büyük arena
- [x] OD2-09 Oba'nın hayaletleri vurabilsin
- [x] OD2-10 Üç form
- [x] OD2-11 Çıkışta basamak merdiveni

## C. Kara Orman
- [x] OD2-12 Ulu Arçura: kapan kalksın, boyu büyüsün
- [x] OD2-13 Yelbegen'in ikinci forma geçişi
- [x] OD2-14 Kalkanlı Gölge takla atanı geri savursun

## D. Kapak taşı
- [x] OD2-15 Taşı açan eşya

## E. Çevre
- [x] OD2-16 Kırılabilir nesneler

## F. Bayterek'in Dalları
- [x] OD2-17 Tüy atışı
- [x] OD2-18 Kara Kuş'un ikinci formu

## G. Tamu ve Erlik Han
- [x] OD2-19 Örs Kurbağası'nın zehri ve karşı eşya
- [x] OD2-20 Erlik Han'ın üç formu
- [x] OD2-21 Kut ile bedenin birliği
- [x] OD2-22 Savaşın dengesi ve kazanılabilirlik testi

## Kararlar
- **OD2-22:** Erlik'in canı 2700 (Yelbegen'in iki formunun toplamı 1950). Sayılar `data/enemies/erlik.tres` (`ErlikStats`) ve `PlayerStats` 'Birlik' grubunda. `test_erlik_savas` savaşı tuşlarla oynar: hatasız takla atan sürücü on denemenin dördünü, taklada onda bir geciken sürücü on sekizin üçünü kazandı; saldırgan oyunda 100-140 sn sürüyor.
- **OD2-21:** Gamepad tuşu sol çubuğa basış (L3): boş kalan son tuş. Birlik saniyede 13 Tin harcar, kurmak için en az 20 Tin ister; birlikteyken vuruş Tin doldurmaz, dışarıda her vuruş (seken dahil) 7 Tin verir. Yutulunca ve dinlenince kapanır. Peri Yüzüğü engellemez: ruh çıkmıyor.
- **OD2-20:** Erlik üç formlu, yeni çizimli (İnan s. 40: yeşil demir kılıç, kara yılan kamçı, çatal sakal). Form 1 kılıçla, hanın zinciri açıklık verir. Form 2'de hanın kutunu giyer; ruh sökünce 7 sn kılıca açılır. Form 3'te yalnızca birlikteyken yaralanır. Vuruş bir formdan öbürüne taşmaz. Kut geri dönünce can ve Tin dolar ki form 3 adil başlasın.
- **OD2-19:** Vuruş 6 saniyede 26 can götüren zehir verir (üst üste binmez, süre yenilenir). HUD: can barı yeşile döner, yanında kalan saniye. Karşı eşya Arbağ takısı (afsun kesesi; İnan s. 145–148): zehir %75 az işler, yarıdan kısa sürer. Yeri Tamu'nun üst katı, ilk kurbağanın hemen önü. Kımız ve dinlenmek zehri siler. Kızgın demir kalktı (Temir Kan'ınki duruyor).
- **OD2-18:** Kara Kuş baştan çizildi (tek tek tüylü kartal). Canı yarıya inince 3.6 saniyelik ara sahne: kanatlarını açar, tüylerine gök rengi ve şimşek yürür, büyür, fırtına kopar (gök kararır, gökte dev gölge, yağmur, şimşek; Düşük efektte şimşek ve yağmur yok). Yeni saldırılar: çift dalış, beşli tüy yelpazesi, alp'i sürükleyen kasırga (kalkan ardında dörtte biri), göğe çıkıp tüy yağmuru (yerde işaretlenir, aralar güvenli). Zaferle hava açılır.
- **OD2-17:** Tüy oktan iki kat hızlı (430 px/sn), ıslıkla gelir, zemine saplanır. Kalkan tutar, parry edilmez. Takla yalnızca ilk 0.09 saniyesinde kurtarır (PlayerStats.tight_iframe). Kara Kuş (ilk formda iki, ikincide beş), Tuğrul (üç) ve Kuzgun (tek) atar. Kordoy atmaz: kendi saldırısı kokuşmuş bulut. Kuşlar boss savaşı sürerken arenaya karışmaz.
- **OD2-16:** Beş bölgede 86 nesne, on tür: Oba çadır sandığı ve çömlek; Orman çürük kütük ve mantar; Mağara kemik yığını, kazan, çömlek; Bayterek kuru dal ve yel uyası; Tamu kara çömlek ve küp. Her vuruş, takla ve atla geçiş kırar, yolu kesmez. Kırılınca %2 bir yudum kımız, %10 5-15 Kut. Vuruş Tin kazandırmaz (yoksa çömlekten Tin toplanırdı). Dinlenince döner.
- **OD2-15:** Taşı açan eşya Demir Asa: ilk kamın, ucunda kesik başın dünyayı seyrettiği uzun demiri (İnan s. 78). Yer Ucu'nda, ata mağarasından önceki tümseğin üstünde. Asa yokken ruh düğümü çözemez ve söz belirir; taşın başında E ile okunan iki ipucu var. Taşı eski kayıtta açmış olan için açık kalır. Yele Bağı ve ata tılsımı böylece geri dönüş ödülü oldu.
- **OD2-13:** Yelbegen'in faz 2 geçişi 4.2 saniyelik ara sahne (tek tuşla geçilir): diz çöker, büyüyerek kükrer, ekran sarsılır, arenadaki çamlar devden dışa devrilip yerde kalır. Çizimde gövde, kol, bacak ve boyunlarda kanayan açık yaralar; oynanışta kan damlar. Faz 2'de hazırlıklar 1.3 kat hızlı, hasar 1.2 kat; yeni alçak topuz savurması (zıplanır), ısırıkla birleşen üç kombo ve duvardan dönüp ikinci koşu. Canın iki katına çıkması korundu.
- **OD2-14:** Kalkanlı Gölge önünden ona doğru takla atanı kalkanıyla geri savurur: hasar yok, 0.45 sn sendeler, ekran sarsılır. Sersemken, yerdeyken ve arkası dönükken savurmaz; üstünden zıplanır.
- **OD2-12:** Ulu Arçura'nın sahnede yazan 1.4 ölçeği oyunda hiç işlemiyordu (çizim her karede kendi ölçeğini yazıyor). Kendi çizimini aldı (Arçura'nın 1.8 katı), gövdesi, vurulma alanı ve vuruşları aynı oranda büyüdü; önündeki kapan kalktı. Aynı kusur Aşçıbaşı, Balbal Beyi, Tuğrul, Kara Kız ve Üzüt'te de vardı, onlar da tasarlandıkları boya döndü.
- **OD2-11:** Yeni nesne: `StoneStair` (taş merdiven). Basamak basamak çizilir, çarpışması rampadır; alp zıplamadan yürüyerek çıkar. Kuyu kalktı, Kara Orman geçidi merdivenin tepesinde.
- **OD2-10:** Formlar canın %66 ve %33’ünde değişiyor, toplam can 560 → 660. **Form 2:** üst üste iki çakılma (iki yanından saç kazığı), yeni **saç kamçısı** (yerden hedefe yürüyen kazıklar), üçlü pençe, klonlar. **Form 3:** hayalet; kılıç içinden geçer, ilk vuruşta nedeni yazar. Yeni **hayalet atılışı**. Ruh kutunu koparınca 3,2 sn diz çöker, 9 sn ete kemiğe bürünür, sonra yine hayalet olur. Büyü hayalete de işler (klon ve üzütle aynı kural). Sayılar `data/enemies/albasti.tres`.
- **OD2-09:** "Haritadaki hayaletler" = **Üzüt** (klonların çizimini kullanıyor, kurgan tünelinde). Yalnızca değince Tin emiyordu; şimdi klonunki gibi bir pençesi var (12 hasar, parry edilir). Kara Kız bedene dokunmamayı sürdürüyor, o Bayterek’te ruha saldırır.
- **OD2-08:** Arena 35 karodan 52 karoya, tavanı iki karo yukarı; beş mangal. Düz bırakıldı: basamak olsaydı çakılma ve saç kazıkları okunmazdı.
- **OD2-07:** Zar ve kod doğruydu; oran yüksek kalmıştı çünkü OD-08 yalnızca silah ve zırhı indirmişti, sarf eşyaları sekiz düşman türünde hâlâ %10–12 idi. Şimdi sarf %2, zırh %1. Mini boss ödülleri olasılık değil, yere konmuş tek seferlik eşyadır; onlara dokunulmadı. Ölen düşmandan akan ışık tanesi eşya değil Kut’tur. Test her türü 50 kez öldürüp ortalamayı ölçer.
- **OD2-06:** Kule bir karo alçaldı (yerden 48 px, zıplama 56 px). Okçu hâlâ yukarıda ama kılıçla yanına çıkılıyor.
- **OD2-05:** Ağaç kaldırıldı, yerine bir şey konmadı: Ak Yazı’nın kök ağacı geçidin 50 karo ötesinde. Kazık zaten yoktu. Kayıtta son ağacı bu olan oyuncu Ak Yazı’nın kök ağacında uyanır (`GameManager.REMOVED_TREES`).
- **OD2-04:** İki ayrı hata vardı. **Düşme:** binilen alan (`HorseZone`) hendeklerin dibini kapsamıyordu ve Ak Yazı’nın tam ortasındaki kurgan kuyusunun ağzı atlıya da açıktı; alandan çıkan alp attan iniyordu. Alanlar hendek dibine uzatıldı, kuyu ağızlarına yalnızca atlıyı taşıyan görünmez geçit kondu (`RiderBridge`; Oba’nın sağ kuyusuna ve Kurgan Yazısı’nın dromosuna da). Yer Ucu’nun hendeğine atlının çıkabileceği basamak eklendi. **Çağırma:** kazığına dönen at hendeğin duvarında toprağın içine gömülüyor, sonra ıslığa gelemiyordu; zemin artık yukarıdan aranıyor. Uzaktaki at ekranın hemen dışından koşarak gelir (beklenmesin). `test_binis` üç bozkırı iki yönde atla geçer, her 13 karoda atı çağırır.
- **OD2-03:** Sorun çıkış alanlarının yerinde değil, **tünellerin ucundaydı**: geçitlerin çoğu çıkıştan 1–3 karo sonra düz duvarla bitiyor, alp duvarın içinde kayboluyordu. Şimdi tüneller haritanın kenarına kadar açık; haritanın içinde bitenler boyalı bir ağza karışıyor (`LevelExit.mouth_*`: karanlık, Tepegöz’ün yatağında sabah ışığı, Yer Ucu’nda Tamu kızılı) ve alp ağzın içinde siliniyor. Tepegöz’ün çıkışını Albastı’nınki gibi gök renkli sis tutuyor, zaferle açılıyor. Bayterek’te iki kenar sütunu kalktı; haritanın kenarını artık bölüm görünmez duvarla tutuyor (`Level._make_edges`). Yer Ucu ve Ak Yazı’nın mağara ağızlarında kayanın altından gök görünüyordu, arkalarına kaya duvarı kondu. `test_dunya` bütün geçit ve kapıları denetliyor.
- **OD2-02:** Dromosun basamakları 2 karoydu ama tavan 4 karo yükseklikteydi: zıplayan alp'in başı tavana çarpıyor, basamağa yetişemiyordu. Tavan her basamağın önünde yükseltildi (en az 5 karo açıklık). Kapı zaten çalışıyordu. Önceki test alp'i kapının yanına ışınladığı için bunu görmemişti; yeni `tests/pilot.gd` alp'i tuşlarla yürütür, mezar odasından yüzeye çıkışı böyle denetler.
- **OD2-01:** Kod doğruydu, hata yalnızca **paketlenmiş oyundaydı**: Godot dışa aktarırken metin sahneleri ikiliye çeviriyor, alt sahnede verilen `Packed…Array` değerleri (Bezirgan'ın fiyatları ve sözleri, Tarkan'ın sözleri, Siyah Tilki'nin durakları) bölümdeki kopyada boşalıyordu; fiyat 0 sayılıyordu. Çevirme kapatıldı (`editor/export/convert_text_resources_to_binary = false`). `tools/export_check.gd` paketi projeyle karşılaştırır; paketleme adımına girdi. Ayrıca fiyatı olmayan mal artık satılmaz, Kut yetmeyen satır soluktur, alışverişin bedeli yazılır. Demirci denetlendi: Kut ve polad alıyor, testi var; yalnızca sözleri pakette boştu.

## Kullanıcıya sorular

## Ertelenenler
