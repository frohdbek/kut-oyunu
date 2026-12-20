# Oyun testi notları (OT)

Tarih: 2026-12-19. Kaynak: kullanıcının oyun testi. İşaretler: `[ ]` yapılmadı · `[~]` yarım, eksiği yazılı · `[x]` bitti


## 1. HAREKET VE DÖVÜŞ

- [x] **OT-01** Zıplamak stamina harcamıyor. Harcasın.
- [x] **OT-02** Üstünden geçilebilen platformdayken aşağı inilemiyor. Aşağı (S / sol çubuk aşağı) + zıpla ile platformdan aşağı insin.
- [x] **OT-03** Mızraklı düşmana dash atılamıyor, bu iyi. Ama yürüyerek içinden geçilebiliyor. Yürürken de geçilemesin.
- [x] **OT-04** Tepegöz'ün Mağarası'nda düşmanların içinden yürüyerek geçilebiliyor. Geçilemesin. Bunu bütün düşmanlar için genel bir kural yap (dash ile geçmenin kuralı ayrı kalsın).

## 2. ARAYÜZ

- [x] **OT-05** Kullanılabilir eşyalar için ayrı bir arayüz: Eşyalar bu arayüze eklenip çıkarılabilsin, 1-2-3-4 tuşlarıyla kullanılsın (4 hızlı kullanım yuvası). Gamepad karşılığını da belirle. _(İlgili: CL-02, CL-10 (Heybe taşması))_
- [x] **OT-06** Can, Tin ve stamina göstergesini (HUD) görsel olarak geliştir.

## 3. AT VE BOZKIR

- [x] **OT-07** Atın animasyonları çok kötü. Baştan yap.
- [x] **OT-08** [SOR] At yalnızca Oba'da kullanılacak şekilde tasarlansın. (Ancak OT-11 ve OT-12 atın bozkırlarda da olduğunu varsayıyor. Hangisinin geçerli olduğunu bana sor.) _(Karar: Oba bozkırı, Kurgan Yazısı, Ak Yazı ve Yer Ucu; savaş bölgelerinde yok (bugünkü hâl))_
- [x] **OT-09** Yağmalanmış Oba'da at, mağara girişindeki kuyudan aşağı düşmüyor, üstünden geçiyor. Düzelt.
- [x] **OT-10** İlk bozkırdaki Kara Kurt kesilemesin, sadece dolaşsın (atmosfer için). Bozkırda arka planda dolaşan atlar dışında başka at olmasın. _(Siyah Tilki olduğu gibi kalır (karar); ilk bozkırda Kara Kurt yok)_
- [x] **OT-11** Bozkırda attan inince at kaçıyor. Olduğu yerde dursun.
- [x] **OT-12** Yeni bir bozkıra girildiğinde at girişte kendiliğinden belirmesin, oyuncu çağırsın.
- [~] **OT-13** _(Öneri görselleri gönderildi, karar bekliyor)_ Oba'nın atmosferini Kingdom Two Crowns tarzına yaklaştır (deneme). Önce birkaç ekran görüntüsüyle öneri göster.

## 4. OBA VE ALBASTI

- [x] **OT-14** Albastı'nın 3. formu: Ruhla sersemletildikten sonra ruh formuna geri dönmüyor, sürekli vurulabilir kalıyor. Düzelt.
- [x] **OT-15** Albastı hiçbir düşman öldürülmeden yenilebiliyor. Dengele.
- [x] **OT-16** Albastı'nın mezar odasındaki yerine bir mini boss koy.
- [x] **OT-17** Albastı'nın arenası, Albastı'dan sonraki mekânın (Mezar Yolu) derinine taşınsın. Kara Orman'a ilerlemek için Albastı'nın düşürdüğü eşyanın ruha eklenmesi gereksin (Oba'daki taş gibi). Bu madde Mezar Yolu planına bağlı (docs/genisletme.md). _(Bağlı: genisletme.md §3d (GN-04))_

## 5. BOSSLAR: GENEL

- [x] **OT-18** Boss ara sahneleri (girişte ve form değişiminde) atlanamasın.

## 6. KARA ORMAN VE YELBEGEN

- [x] **OT-19** Yelbegen'in girişindeki mini boss, ağaç adamın büyük hali olsun. Ama görünüşü ve yetenekleri ağaç adamdan açıkça farklı olsun.
- [x] **OT-20** Yelbegen'in 2. formundaki yetenekleri yeniden tasarla.
- [x] **OT-21** Yelbegen'in 2. formundaki ağır saldırı: Oyuncu kalkanla bloklasa da bloklamasa da canı azalsın ve geri savrulsun. Sadece tam zamanında yapılan dash ile kaçılabilsin.

## 7. TEPEGÖZ

- [x] **OT-22** Tepegöz'ün mağarasının atmosferi Kurgan Yazısı'yla aynı. Mağaraya kendine ait bir atmosfer ver.
- [x] **OT-23** Tepegöz'ü baştan tasarla: - Yenmesi çok kolay. - Oyuncu bacaklarının arasına girince vuramıyor. - Görünüşü zayıf, korkutucu değil. - Kızgın şişi gözüne saplama mekaniğini oyuncu kendiliğinden öğrenemiyor. Fikir iyi ama grafikler ve mekanik kötü. - Kınsız kılıç mekaniği için de aynısı geçerli.
- [x] **OT-24** [SOR] Menzilli bir silah olarak yay ekle: Bayterek'in Dalları'nın girişinde, hikâyesi olan bir yay. Oklar tüccardan alınsın. (Oyunda zaten bir yay ya da ok sistemi var mı kontrol et. Yay Tepegöz savaşı için gerekiyorsa, Bayterek Tepegöz'den sonra geldiği için yerini bana sor.) _(Karar: yay Ak Yazı'da kalır; hikâyesi ve tüccardan ok eklenir)_

## 8. BAYTEREK'İN DALLARI VE KARA KUŞ

- [x] **OT-25** Işık süzmesi ve pencereler güzel ama gerçekçi değil. Işık, kütüğün arkasındayken de süzülüyor. Işığı pencerelerle eşleştir. _(İlgili: CL-07)_
- [x] **OT-26** Kara Polat'ın olduğu yerde ruh da rüzgâra kapılıyor. Kapılmasın.
- [x] **OT-27** Kırmızı hayaletler: - Ruhu emsin, Tin azaltsın ve hasar versin. - Tek vuruşta ölmesin. İlk vuruştan sonra üstüne ruh bariyeri alsın, oyuncu bariyer kalkana kadar beklesin. İkinci vuruşta ölsün.
- [x] **OT-28** Bayterek'in üstündeki yakma mekaniği her yerde çalışmıyor. Hatayı bul ve düzelt.
- [x] **OT-29** Kara Kuş çok zayıf, ilk vuruşta ölüyor: - 3 form ekle. Formları sen tasarla, beni şaşırt. - Görünüşünü görkemli bir hale getir. - Arenası çok küçük, büyüt. _(İlgili: CL-21, CL-22 (CL-20 GN-03'te bitti))_

## 9. YER UCU VE TAMU

- [x] **OT-30** Yer Ucu'nun sonundaki eşyanın adı yok (CL-04 ile aynı). _(= CL-04)_
- [x] **OT-31** Tamu ve Bayterek'teki gri hayaletler, Albastı'nın hayaletleriyle aynı görünüyor. Kendi görünüşlerini ver. _(= CL-57 (Üzüt))_
- [x] **OT-32** Tamu'daki timsah: - Görünüşünü düzgün ve korkutucu yap. - Hata: Oyuncuyu son canına kadar yediğinde oyuncu ölümsüz oluyor ve hiçbir düşman artık vurmuyor. Düzelt.
- [x] **OT-33** Erlik Han yenilince "alacağını aldı" deyip oyun bitiyor. Şimdilik dokunma, sonlar sonraki aşamada yapılacak. Sadece kayıt altına al. _(= genisletme.md "üç son"; yalnızca kayıt)_

## 10. GENEL SİSTEMLER

- [x] **OT-34** Her bölgenin kendine ait bir kutsal ağacı (dinlenme yeri) olsun, Tamu'daki Ocak gibi. _(İlgili: CL-17)_
- [x] **OT-35** Stamina veren bir eşya ekle. Sadece tüccar satsın. _(Kurut stamina doluşunu hızlandırıyor ama düşmandan düşüyor; yeni eşya ayrı olacak)_
- [x] **OT-36** [SOR] Geyik boynuzu bir büyüden bahsediyor ama oyunda büyü kullanılamıyor. Büyü sistemi oyunda var mı, yoksa erişilemiyor mu kontrol et ve bana raporla. Fikir iyi, sonradan açılan bir yetenek olarak kalsın, ama şimdilik ekleme. _(Rapor: sistem var ve çalışıyor (altı büyü, C / V, Heybe Kam sekmesi); oyuncu dört büyü öğrenmiş ama kullanıldığını fark etmemiş. Karar: dokunma)_

## 11. HİKÂYEDEN ÖNCE DÜZELTMELER

**Yay ve ok**

- [x] **OT-37** Ok atış yönleri: yatay ve çapraz yukarı; klavyede yön WASD, gamepad'de sol çubuk; nişan alırken yön yayın ve alp'in duruşundan belli olsun. [SOR] Dümdüz yukarı ve çapraz aşağı da olsun mu? _(Karar: ikisi de)_
- [x] **OT-38** Okla ağır saldırı: basılı tutuldukça alp durur, yay gerili kalır, saldırı kendiliğinden bitmez; ok tuş bırakılınca atılır; ne kadar gerilirse (üst sınıra kadar) o kadar güçlü. [SOR] Gerili tutarken stamina azalsın mı? _(Karar: yavaşça azalsın; bitince yay gevşer, ok yerinde kalır)_

**Tamu**

- [x] **OT-39** Kıl köprüler ruhla sabitlenmese bile kopmuyor. Sabitlenmeyen köprü, üstünden ağır geçen olunca kopsun. _(İlgili: CL-19)_

**Karakter tasarımı**

- [x] **OT-40** Alp bütün yaratıklara kıyasla fazla barışçıl. Karakter ve bütün giysi, zırh setleri baştan tasarlansın: sert, yıpranmış, savaştan çıkmış; siluet uzaktan bile tehlikeli. Bütün silah ve zırh birleşimleri ile normal map'ler `tools/sprites/` ile yeniden üretilsin. Önce 2–3 öneri ekran görüntüsüyle gösterilip onay beklenecek.

**Büyüler**

- [x] **OT-41** Bütün büyüler aynı görünüyor ve çalışıyor. Her birine kendi görsel efekti (renk, biçim, parçacık, ışık), davranışı (menzil, alan, süre, etki) ve sesi. Önce tablo ve öneriler, sonra onay beklenecek.
- [x] **OT-42** Büyüler için ayrı arayüz: seçim ve hazır yuvalar; kemerle (OT-05) aynı görsel dil, tuşları çakışmasın; OT-36 ile (büyünün ne zaman ve nasıl açılacağı) birlikte düşünülsün.

## SONRAYA KALANLAR (yapma, sadece listeye ekle)

- Oyun şu an eşyaları ve yetenekleri denemeye yetecek kadar büyük değil
  (genişletme planı: docs/genisletme.md).
- Hikâye yarım, ara sahneler yok.
- Erlik Han'dan sonraki sonlar.

## Kararlar

- **OT-01:** Zıplama 10 stamina harcar; stamina bitince zıplanmaz.
- **OT-04:** Boss'lar da yol keser. Ruhani ve uçan yaratıklar (üzüt, klon, Kara Kız, hollotuk, kuşlar) kesmez. Saldırı atılışı da düşmanın önünde durur.
- **OT-05:** Kemer adıyla yapıldı. Gamepad'de boş tuş kalmadığı için LB (blok) basılıyken yön tuşları. Heybe listesi artık kayıyor (CL-02) ve satır yazısı küçüldü (CL-10).
- **OT-06:** Kurt madalyonu büyüdü; barlar taşlı tokayla bitiyor, 25 puanda bir çentik, can azalınca nabız, Tin'de akan ışık.
- **OT-07:** `at.gd` baştan yazıldı: duruş, otlama, yürüyüş, tırıs, dörtnal, duruş kayması, sıçrayış, şahlanma.
- **OT-09:** Oba kuyusundaki görünmez atlı geçidi kalktı; at düşer ya da zıplayıp geçer. Dibinde kalan at kaybolur, ıslıkla gelir.
- **OT-10:** Ön plandaki yılkılar kalktı, ufukta koşan sürü kaldı.
- **OT-11:** Vurulup düşünce de at kaçmaz. Kazık Yolu'yla ve atlı geçişle varan alp atının üstündedir (OT-12 yalnızca yaya giriş içindir).
- **OT-13:** Öneri: yüzeyin altında yansıtan nehir, çam karaltıları, alçak pus, ay huzmeleri; şafak çeşidi. Beğenilirse nehir şeridi yeraltında sönmeli, kuyularda açık kalmalı.
- **OT-14:** Ete kemiğe büründüğü süre kısaldı (5,5 sn) ve bir açıklıkta canının %13'ünü yitirince süre dolmadan hayalete döner; hangi hâlde olursa olsun.
- **OT-15:** Can 660 → 900, saldırılar yaklaşık %25 ağır. Önünde artık Sarı Albastı ve Mezar Yolu'nun yaratıkları var. Alazlama Sarı Albastı'nın ödülü oldu: ruhani Albastı'ya karşı hazırlık.
- **OT-16:** Sarı Albastı (İnan s. 169): kız ve teke kılığı. Teke postu kılıcı tutar, ruh koparır; duvara toslayınca da düşer. Canı azalınca yalvarır, sözü hiledir.
- **OT-17:** Arena Mezar Yolu'nun dibinde. Çalınan Can olmadan ruh kök düğümünü çözemez. Önüne bir dinlenme ağacı kondu. Eski kayıtta yenilen Albastı yenilmiş sayılır; can arenada bekler.
- **OT-18:** Giriş ve form sahneleri tuşla geçilmez. Görülen giriş sonraki denemede yine kısa addır.

- **OT-19:** Ulu Arçura artık Arçura'nın büyütülmüş çizimi değil, kendi iskeleti var: kızıl yapraklı kambur dev. Toprağa gömülüp alttan fırlar; kutu koparılınca kor yüreği açılır.
- **OT-20:** 2. formda topuz ve koşu kalktı; kopan başlar, boyun yağmuru, yer yaran ve ay soluğu geldi.
- **OT-21:** Yer yaran, kalkan tutulsa da yaralar ve savurur. Takla penceresi dardır; zamanı alp'in çevresinde daralan halka öğretir.

- **OT-22:** Mağara isli sarı kireç taşı, aşı boyası resimler, asılı postlar ve eski bir tek gözlünün iskeleti. Dağ eteğinde kanlı şafak; ikisinin de kendi ortam sesi var, mağaranınki uyuyan devin soluğu.
- **OT-23:** Tepegöz baştan çizildi (yaklaşık bir buçuk kat iri, kambur, kafatası kuşaklı). Can 820 → 1250; dönüşlü savurma, çiğneme (bacak arası artık en tehlikeli yer), sıçrayış ve avucunda yeme geldi. Yakalanan alp yüzüğü ruhuyla koparınca el açılır. Şiş artık elde taşınıp göze saplanır. Öğretme: yatağın ağzında duvar resmi, devrilen koyun ve akkor şiş, ışıldayan kılıç, ekranın altında kısa söz, gözün üstünde tuş.
- **OT-24:** Ok sarf eşyası oldu: yayla 16 gelir, ağaçta dolmaz, bezirgan sekizlik demeti 40 Kut'a satar. Yayın hikâyesi: han boylara "kurbana gelin" diye ok yolladı, yayın sahibi atmadı, obasını göçürdü. Eski kayıtta yayı olan 16 okla başlar.

- **OT-25:** Işık artık yarıklardan girer (`WindowLight`): hepsi aynı yöne eğik iner, basamağa çarpınca orada kalır. Göğün huzmesi arka duvarın önüne düşmez.
- **OT-26:** Yel ruhu hiç itmez; ruh bedensizdir.
- **OT-27:** Kara Kız emerken yaralar (7 can, 0,7 saniyede bir). İlk koparış ya da büyü onu savurur ve dört saniyelik kabuğa çeker; kabuk kalkınca ikincisi dağıtır.
- **OT-28:** Sebep: yakan alan güneş katının yalnızca alt şeridini örtüyordu; basamaklar, üst sahanlık ve iki uç dışarıda kalıyordu. Alan bütün katı örtüyor, yeni yolların üstüne gölgeler kondu (başlangıç ağacının altı da gölge).
- **OT-29:** Kara Kuş baştan çizildi, canı 900 → 1900. Üç form: ana, fırtına (%66), gün ile ay (%33: sağ kanadı güneşi, sol kanadı ayı örter, gök tutulur). Güneş kanadı bulut gölgesi dışını yakar; ay kanadı karanlıktan üç kez süzdürür, sonra kuş yorgun konar. Vuruş formdan forma taşmaz, bir diz çöküşte canının en çok %13'ü gider. Yuva 60 karodan 90 karoya büyüdü, savaşta kamera yukarı bakar, dalış dalın içine girmez.

- **OT-30:** Yerdeki eşyaya ayrıca başlık verilmemişse kendi adı ve açıklamasının ilk paragrafı görünür.
- **OT-31:** Üzüt'ün kendi çizimi var: mezar keçesine sarılı kurukafa, göğsünde soluk yeşil kor. Bedendeyken yine belli belirsizdir.
- **OT-32:** Yutpa kitaptaki tasvire göre yeniden çizildi: kestane derili, uzun boyunlu, dört kısa ayaklı, çatal kuyruklu. Ölümsüzlük hatası [OT-7] ile giderilmişti, şimdi testi de var.
- **OT-33:** Dokunulmadı; Erlik'ten sonrası üç sonla birlikte yapılacak.

- **OT-34:** Oba dilek ağacını korudu. Mezar Yolu: ardıçlı mezar; Kurgan Yazısı: oba yığını; Kara Orman: yuvalı kara çam; dağ eteği ve mağara: kutlu pınar; Ak Yazı: dokuz köklü ak kayın; Bayterek: altın yapraklı bay kayın; Yer Ucu: demir kavak; Tamu: Erlik'in ocağı. Aynı bölgedeki iki dinlenme yeri aynı görünür. Kimlikler değişmedi, eski kayıtlar çalışır. CL-17 bu çalışmadan önce giderilmişti (Asena beşinci katta konuşuyor); şimdi testi de var.
- **OT-35:** Ballı talkan: staminayı o an bütünüyle doldurur (kurut yalnızca dolumu hızlandırır). 70 Kut, yalnızca bezirganda; düşmandan düşmez, yerde bulunmaz.
- **OT-36:** Dokunulmadı.
- **OT-37:** Beş yön: yatay, çapraz yukarı, dümdüz yukarı, çapraz aşağı (her iki yana). Yön germe sürerken değiştirilebilir, ok çıkınca sabitlenir. Yaya, havada ve at üstünde çalışır. Her yönün kendi duruşu var, gerili yayda ok görünür.
- **OT-38:** Ok en az 0,32 saniye gerilir, sonra 1,3 saniyede 2,2 kata kadar güçlenir ve hızlanır; sınıra varınca alp altın rengi çakar. Gerili tutmak saniyede 13 stamina yer; bitince yay gevşer, ok yerinde kalır.
- **OT-40:** Karar: C (Kutu Kopmuş), teni beyaz, gözleri kızıl. Beş zırhın ve altı silahın bütün sayfaları yeniden üretildi; ruh da aynı siluette. Taslaklar: A Böri (kurt postu; yiğitler kurt kürkü giyerdi, Ögel M2 s. 117), B Kara Tulga (zincir yüzlü, tuğlu miğfer), C Kutu Kopmuş (başı açık, yüzü kızıl boyalı).
- **OT-41, OT-42:** Öneri onaylandı ve uygulandı (`docs/buyu_onerisi.md`). Davulun ilk vuruşu kalkanın ardındakinin saldırısını da keser; yoksa üç vuruş bitmeden alp vuruluyordu. Kut Çekme'nin toplam canı eskisine yakın (kutu kopmuş düşman başına yaklaşık 45).
- **OT-39:** Sebep: ilk iki köprü yalnızca ağır zırhta (demir kuyak) kopuyordu, öbür bütün zırhlarla hep taşıyordu. Artık üçü de yalnızca hafif zırhla yürüyeni taşır; orta ya da ağır zırh, koşan, takla atan ve üstüne atlayan koparır. Düğümü çözülen köprü herkesi taşır. Asena'nın sözü de değişti ("ağır geçeni de koşanı da taşımaz"). CL-19 kapandı.

## Ertelenenler
