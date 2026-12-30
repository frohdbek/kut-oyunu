# Oyun testi notları (OT)

Tarih: 2026-12-19. Kaynak: kullanıcının oyun testi. İşaretler: `[ ]` yapılmadı · `[~]` yarım, eksiği yazılı · `[x]` bitti · `[-]` vazgeçildi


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
- [x] **OT-08** [SOR] At yalnızca Oba'da kullanılacak şekilde tasarlansın. (Ancak OT-11 ve OT-12 atın bozkırlarda da olduğunu varsayıyor. Hangisinin geçerli olduğunu bana sor.) _(Karar: Oba bozkırı, Kurgan Yazısı, Ak Yazı ve Yer Ucu; savaş bölgelerinde yok (bugünkü hâl))_ **→ OT-52 ile değişti: Oba'da at yok.**
- [x] **OT-09** Yağmalanmış Oba'da at, mağara girişindeki kuyudan aşağı düşmüyor, üstünden geçiyor. Düzelt.
- [x] **OT-10** İlk bozkırdaki Kara Kurt kesilemesin, sadece dolaşsın (atmosfer için). Bozkırda arka planda dolaşan atlar dışında başka at olmasın. _(Siyah Tilki olduğu gibi kalır (karar); ilk bozkırda Kara Kurt yok)_ **→ OT-53 ve OT-58 ile değişti: arka plandaki sürü kalkar, tilki düşman değildir.**
- [x] **OT-11** Bozkırda attan inince at kaçıyor. Olduğu yerde dursun.
- [x] **OT-12** Yeni bir bozkıra girildiğinde at girişte kendiliğinden belirmesin, oyuncu çağırsın.
- [-] **OT-13** _(Vazgeçildi, 2026-12-25: gün batımı bölümü o havayı veriyor)_ Oba'nın atmosferini Kingdom Two Crowns tarzına yaklaştır (deneme). Önce birkaç ekran görüntüsüyle öneri göster.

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
- [x] **OT-24** [SOR] Menzilli bir silah olarak yay ekle: Bayterek'in Dalları'nın girişinde, hikâyesi olan bir yay. Oklar tüccardan alınsın. (Oyunda zaten bir yay ya da ok sistemi var mı kontrol et. Yay Tepegöz savaşı için gerekiyorsa, Bayterek Tepegöz'den sonra geldiği için yerini bana sor.) _(Karar: yay Ak Yazı'da kalır; hikâyesi ve tüccardan ok eklenir)_ **→ OT-57 ile değişti: tüccar Kut almaz.**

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
- [x] **OT-33** Erlik Han yenilince "alacağını aldı" deyip oyun bitiyor. Şimdilik dokunma, sonlar sonraki aşamada yapılacak. Sadece kayıt altına al. _(= genisletme.md "üç son"; yalnızca kayıt)_ **→ OT-77: sonlara kadar zafer ekranı var.**

## 10. GENEL SİSTEMLER

- [x] **OT-34** Her bölgenin kendine ait bir kutsal ağacı (dinlenme yeri) olsun, Tamu'daki Ocak gibi. _(İlgili: CL-17)_
- [x] **OT-35** Stamina veren bir eşya ekle. Sadece tüccar satsın. _(Kurut stamina doluşunu hızlandırıyor ama düşmandan düşüyor; yeni eşya ayrı olacak)_ **→ Fiyatı OT-57 ile değişti.**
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

# 3. tur: 2026-12-22 (OT-43 – OT-78)

Bu turdaki bir madde önceki bir maddeyle çelişirse yenisi geçerlidir. Listede OT-49 yoktur.

## 12. HAREKET VE DÖVÜŞ

- [x] **OT-43** Zıplayıp vurma daha fazla hasar versin.
- [x] **OT-44** Geri takla: Karakter sağa bakarken sola takla atılırsa arkasını dönmesin, geriye doğru takla atsın (sola bakarken de tersi).
- [x] **OT-45** Stun sonrası: Düşmanı sersemlettikten sonra gelen tuşa (O) basmak çok zor. Basma süresini uzat ve tuşu rahat bir yere al.
- [x] **OT-46** Tuş atamaları: Ayarlar menüsünden bütün tuşlar klavye ve gamepad için ayrı ayrı yeniden atanabilsin. Kaydedilsin.

## 13. YAY VE OK

- [x] **OT-47** Ok daha gerçekçi görünsün ve arkasında bir iz efekti olsun.

## 14. BÜYÜLER

- [x] **OT-48** Büyülerin bekleme süresi (cooldown) olsun. Arayüzde görünsün.

## 15. ARAYÜZ

- [x] **OT-50** Zehirlenince çıkan gösterge büyü arayüzünün üstüne biniyor. Bütün durum göstergelerini (zehir, yanma vb.) çakışmayacak şekilde yeniden yerleştir.
- [x] **OT-51** Fontları tamamen değiştir. Karanlık ve mitolojik havaya uysun, Türkçe karakterleri desteklesin. Önce 2–3 öneri gösterilecek.

## 16. AT

- [x] **OT-52** At, yeni giriş bölümünde (OT-78) evcilleştirilsin. Yağmalanmış Oba'da ata binilemesin. (OT-08'in yerine geçer.)
- [x] **OT-53** Kurgan Yazısı'nın arka planında koşan atları kaldır. (OT-10'daki istisna artık geçerli değil.)

## 17. YAĞMALANMIŞ OBA VE ALBASTI

- [x] **OT-54** Oba'daki hayalet düşmanların görünüşünü değiştir. Arenadakiler hariç en az 2 farklı hayalet türü olsun (görünüşü ve davranışı farklı).
- [x] **OT-55** Albastı'yı yendikten sonra yere düşen eşyanın (blok) görünüşünü iyileştir.

## 18. KIRILABİLİR NESNELER VE ALIŞVERİŞ

- [x] **OT-56** Bütün bölgelerdeki kırılabilir nesneleri gözden geçir ve her bölgenin kendi temasına göre çeşitlendir (Oba'dan başla).
- [x] **OT-57** Eşyalar Kut ile değil, kırılabilir nesnelerden düşen ayrı bir şeyle satın alınsın. Hikâyeyle bağlantılı olsun; ne olacağına Claude karar versin ve nedenini yazsın.

## 19. KURGAN YAZISI

- [x] **OT-58** Siyah Tilki düşman olmasın. Ruhu serbest bırakılması gereken bir tutsak olsun.
- [x] **OT-59** Kökü dikili engel (devrik kayın) Kara Orman'ın girişinden kaldırılsın, Kurgan Yazısı'nın sonuna taşınsın.

## 20. KARA ORMAN VE YELBEGEN

- [x] **OT-60** Yelbegen'in önündeki mini boss için daha fazla alan aç.
- [x] **OT-61** Yelbegen: İlk formu çok basit, ikinci formu çok zor. İlk formda can daha yavaş, ikincide biraz daha hızlı azalsın. İkinci formun yeteneklerini yeniden tasarla. (OT-20 ve OT-21 geçerli, geri alma.)

## 21. TEPEGÖZ'ÜN MAĞARASI

- [x] **OT-62** Sağ alttaki mini boss ve mağaradaki diğer düşmanların görünüşünü sıfırdan tasarla.
- [x] **OT-63** Kızgın şiş: Gerçekçi değil. Oyuncu onu bir silah gibi eline alabilsin. Savaş bitince yere bıraksın.
- [x] **OT-64** Kınsız kılıç: Kılıcı ruh alsın. Son vuruşu ruh yapsın. Ondan sonra ruh kılıç özelliği kazansın: hem saldırabilsin hem çevreyle etkileşime girebilsin (kesme, kırma, kol çekme vb.).

## 22. BAYTEREK'İN DALLARI VE KARA KUŞ

- [x] **OT-65** Leylek şu an bir bloktan ibaret. Ya gerçekçi bir leylek yap ya da kaldır.
- [x] **OT-66** Kara Kuş savaşı arenaya varılmadan başlıyor. Tetikleyiciyi arenaya taşı.
- [x] **OT-67** Kara Kuş'a sadece bloklayıp sersemletince vurulabiliyor. Arenaya birkaç basamak ve platform ekle, oyuncu havadayken de vurabilsin.

## 23. TAMU

- [x] **OT-68** Gölün üstündeki basamaklardan düşünce oyuncu zemine geri ışınlanmasın. Çok can kaybetsin ve yukarı doğru sıçrayarak basamaklara geri dönsün.
- [x] **OT-69** Tamu'dan Kurgan Yazısı'na açılan çıkışı kaldır. Bu çıkış Tamu'nun içinde başka bir odaya açılsın.

## 24. ERLİK HAN

- [x] **OT-70** Erlik'in arenasını büyüt.
- [x] **OT-71** Hata: 3. formda açılan ruh yeteneği oyuncu ölünce açık kalıyor. Ölümde sıfırlansın.
- [x] **OT-72** Erlik'in görünüşünü görkemli ve korkutucu bir hale getir.
- [x] **OT-73** 2. formun efektlerini düzelt.
- [x] **OT-74** 3. forma geçerken karakter uzağa savrulsun.
- [x] **OT-75** 3. formda Erlik'in görünüşü değişsin: Üstündeki giysi yırtılsın.
- [x] **OT-76** Ruh çekme sahnesi daha görkemli olsun.
- [x] **OT-77** Erlik yenilince "alacağını aldı" yazıp oyun bitiyor. Sonlar yapılana kadar en azından bir zafer ekranı olsun.

## 25. GİRİŞ BÖLÜMÜ (EĞİTİCİ + HİKÂYE)

- [x] **OT-78** Oyunun başına sıfırdan yeni bir giriş bölümü yap: mekaniklerin çoğunu öğretsin, hikâyeyi başlatsın, Yağmalanmış Oba'dan önce gelip oraya açılsın. Öğretilecekler (sırayla): yürüme, zıplama, platformdan inme · takla ve geri takla · hafif, ağır ve havadan saldırı · blok, parry, stun ve sonrası · stamina · kımız ve hızlı yuvalar · yay (yönler, gererek atış) · bedenden ayrılma · kutsal ağaç · ölüm ve Kut · atı evcilleştirme ve binme. Büyü öğretilmesin. Öğretim engelle olsun; ipuçları kısa, `UI.hint` ile ve tuş atamalarına göre (OT-46). Hikâye omurgayla uyumlu, kısa yer tutucu sahneler ve kolay değiştirilebilir. Süre 10–15 dakika. Mekanikler (OT-43 – OT-48) bittikten sonra. Önce `docs/giris_bolumu.md`'ye plan, **onay beklenir**, sonra uygulanır.

## 26. GÖRÜNÜŞ DÜZELTMELERİ (4. tur)

- [x] **OT-79** Tepegöz'ün başı ve gözü ekrandan taşmasın.
- [x] **OT-80** Erlik'in boynuzları kesilmesin, "Tamu" başlığı boss yazısıyla çakışmasın.
- [x] **OT-81** Bayterek'in güneş ve ay katlarındaki düz dikdörtgen gölgeler düzelsin.
- [x] **OT-82** Gözcü Sırtı'nın ikinci yarısında zemin yükselsin, son ~150 karoluk boşluk dolsun (düşmanla değil, bakılacak şeylerle).
- [x] **OT-83** Asma köprünün halatları gerçek çizim olsun.
- [x] **OT-84** Örs menüsü ekrana sığsın, "Ayrıl" görünsün.
- [x] **OT-85** Boss savaşında zemin ve kırmızı uyarı can barının altında kalmasın
- [x] **OT-86** Boss girişinde alp'in arayüzü gizlensin, ad, runlar ve söz koyu zeminde okunsun
- [x] **OT-87** Yanan oba geride dursun, tepenin ardından yükselsin
- [x] **OT-88** Gözcü Sırtı'nın basamaklarında at durmasın
- [x] **OT-89** Kara Kuş'un çizimi ve hareketi: üç eklemli kanat, katmanlı tüy, sıçramayan geçişler
- [x] **OT-90** Bayterek'e üç yeni düşman: dalda yürüyen, uzaktan atan, dala tutunan pusucu
- [x] **OT-91** Kara Kuş çökünce kahverengiye dönmesin: kendi renginde kalsın, altın kenarı atsın, nefesi görünsün
- [x] **OT-92** Kara Kuş sayfaları kayıpsız küçülsün; savaşta takılma var mı ölçülsün

## 27. HATALAR (5. tur, KUT-hikaye-13)

Tarih: 2026-12-26. Kaynak: oyunun Erlik'e kadar oynanışı.

- [x] **OT-109** Erlik Han biz arenaya girmeden geliyor. Sahnesi başlayana kadar yerinde kalsın; öteki bosslarda da denetlensin.
- [x] **OT-110** Balta animasyonu bozuk, sağa sola dönüyor.
- [x] **OT-111** Örs'te yön tuşlarıyla öteki silahlara geçilemiyor.
- [x] **OT-112** At üstündeyken alp domuzun önünde, at arkasında çiziliyor. Tek katman olsun.
- [x] **OT-113** Kurgan Yazısı'ndaki taşlı dinlenme yerinde aynı katman sorunu.
- [x] **OT-114** Oba'daki kırmızı kadın düşmanın sesi yok.
- [x] **OT-115** Oba'da kökü dikili ağacın üstünde anlamsız bir blok var.
- [x] **OT-116** Tepegöz Mağarası'nın çıkışında boşluk var, düzgün bir çıkış olsun.
- [x] **OT-117** Yılkı hendeklerin üstünden havada geçiyor, hepsi atlasın.
- [x] **OT-118** Alınan eşya kendiliğinden kuşanılmasın, oyuncu Heybe'den seçsin.

## 28. GİRİŞ (5. tur, KUT-hikaye-14)

- [x] **OT-119** Arkadaki oba arka planla azıcık hareket etsin, uzakta olduğu anlaşılsın.
- [x] **OT-120** Çadırlar alp'e göre büyüsün.
- [x] **OT-121** Alp'in yürüyüşü yumuşasın.
- [x] **OT-122** Ata dolgun sesler: kişneme, soluma, nal.
- [x] **OT-123** Yılkının kaçışından domuza kadar daha uzun, sessiz bir gerilim.
- [x] **OT-124** Domuzun girişi daha ağır ve ürpertici.
- [x] **OT-125** Domuz arenasında kamera uzaklaşsın, pikseller bozulmasın.
- [x] **OT-126** Domuzdan sonra yol belli olsun: gözcü ateşi uzaktan görünsün, kısa söz yön versin.
- [x] **OT-127** Ateş, uyku ve gece uyanış aynı yerde, kesintisiz. Bölüm gerçektir, rüya izlenimi kalmasın.
- [x] **OT-128** Talimatlar engelden hemen önce çıksın.
- [x] **OT-129** Düşmanlar birden belirmesin: önce uzaktan görülen kolay düşmanlar, sonra ara sahne, sonra asıl tehlike.
- [x] **OT-130** Ödünç yayın adı "Kırık Yay"; kırılmak üzere olduğu görünsün (çatlak, gıcırtı, kıymık).
- [x] **OT-131** Kırılan nesnelerden düşen yarmak burada anlatılsın.
- [x] **OT-132** Kutun kopuşu dövüş öğreticisinden sonra, girişin doruğunda: kayın devrilir, obadakilerin kutu göğe çekilir, sıra alp'e gelir. Hanın suçu ele verilmesin.
- [x] **OT-133** Asena'nın gelişi ve ilk ölüm etkileyici ara sahneler olsun.
- [x] **OT-134** Yanan obaya varış ayrı bir ara sahne olsun.

## 29. OBA'DAN TEPEGÖZ'E (5. tur, KUT-hikaye-15)

- [x] **OT-135** Kurgan Yazısı'na uğramadan ilerlenemesin (kam davulu kaçıyor); doğal bir engel. Eski kayıtlar takılmasın.
- [x] **OT-136** Kurgan Yazısı ve Ak Yazı'ya girince atı çağırma tuşu gösterilsin.
- [x] **OT-137** Hayaletlerin canı olsun, tek vuruşta ölmesinler.
- [x] **OT-138** Sarı Albastı yalvarırken vurulamasın.
- [x] **OT-139** Bosslar arası yolları ölç (yolu bilene yaklaşık 5 dakika), yalnızca kısa olanı uzat: keşif, gizli yer, kısa yol, hikâye izi.
- [x] **OT-140** Yelbegen'den önceki mini boss arenaya taşınsın; canı azalınca Yelbegen onu ormana savursun, savaş başlasın.
- [x] **OT-141** Mağaradaki okçular mağaranın yaratığı gibi görünsün.
- [x] **OT-142** Kızgın şiş elde, gözde ve yerde aynı boyda olsun.
- [x] **OT-143** Şiş göze dümdüz girmesin; göz sonra kapalı ve kırmızı çizikli kalsın.
- [x] **OT-144** Kınsız kılıcın yerine arenanın ortasında, duvara gömülü büyülü kılıç; ruhla üç kademede çözülür, başı ruh keser.

## 30. BAYTEREK VE TAMU (5. tur, KUT-hikaye-16)

- [x] **OT-145** Abırga çevresindekine de vursun, canı artsın.
- [x] **OT-146** Yel Soluğu Kara Kuş yenilince gelsin; ondan önce isteyen engel kalmasın.
- [x] **OT-147** Yayuçı açıkça görünsün, kamera ona dönsün.
- [x] **OT-148** Karşıya geçiren kuş kalksın, yerine blok.
- [x] **OT-149** Bayterek ve Tamu'daki kuru kafalı yeşil hayalet kalksın; iki bölgeye kaynaklı birer yeni düşman.
- [x] **OT-150** Kara Kuş'un arenasındaki bloklar ruhla açılsın, 15 saniye açık kalsın.
- [x] **OT-151** Kara Kuş'un 3. formu daha zor olsun, ruhun yardımı olmadan yenilemesin.
- [x] **OT-152** Yavrular ilk bakışta anlaşılsın, süs olan kalksın, arenanın havası yenilensin.
- [x] **OT-153** Erlik yenildikten sonraki sahnenin grafikleri yenilensin.

## 31. BÜTÜN OYUN (5. tur, KUT-hikaye-17)

- [x] **OT-154** Her boss'tan sonra kısa ara sahne ya da sessiz an: hikâyeyi ilerletsin, yeni bir soru bıraksın.
- [x] **OT-155** Her bölgeye ilk girişte manzara, bölge adı, kendine özgü ses; uzakta merak edilecek bir şey.
- [x] **OT-156** Üç zorluk: Kolay, Orta, Zor. Şimdiki hâl Zor; uyarı süreleri de değişir.
- [x] **OT-157** Her boss için form form değiştirilebilir müzik yuvası; docs/muzik_listesi.md.

## 32. GIF İNCELEMESİ (5. tur, KUT-hikaye-18)

- [x] **OT-158** Ara sahnelerde bütün ipucu ve dünya yazıları gizlensin (Oba'ya varış, ilk ölüm, Tepegöz'ün kılıcı ve öbürleri).
- [x] **OT-159** Ara sahne yazılarının hepsi alttaki siyah şeritte, aynı yerde dursun.
- [x] **OT-160** Kara Kuş 3. form: alp, yavrular ve bağ ipi karanlıkta seçilsin.
- [x] **OT-161** Yavrular analarına benzesin: bitkin, yeni teleklenen yırtıcı; boyunlarındaki kara düğüm ilk bakışta görünsün.
- [x] **OT-162** Suyla Kırığı ve ışını aydınlık gökte de seçilsin.
- [x] **OT-163** Varış, boss sonrası ve kopuş sahneleri basılı tutunca geçilsin; görülmüş sahne yeniden çıkmasın.
- [x] **OT-164** Yoldaki mini bosslara da müzik yuvası.
- [x] **OT-165** Domuz dövüşünde kameranın uzaklaşmasının (OT-125) önizlemesi.

### KUT-hikaye-18 ve 19 notları

**Kapanış**
- [x] **OT-166** Kara Kuş → Erlik yolu 5 dakikaya çıksın, akılda kalan bir yer eklensin.
- [x] **OT-167** Dönen canların kuyusu: Albastı'nın izleri, uzakta soluk canlar, derinlik; nereye zıplanacağı görünsün.
- [x] **OT-168** Domuz → Sarı Albastı ve Tepegöz → Kara Kuş yolları oynanarak ölçülsün.
- [x] **OT-169** Sağlamlık raporu: kapanış çökmesi, tek kayıtla üç son, zorluk tablosu, metin taraması.

**1. Hatalar**
- [x] **OT-170** Sarı Albastı dönüştükten sonra ikinci atılışta takılıyor.
- [x] **OT-171** Ata binerken alp ters yöne gidiyor.
- [x] **OT-172** Nöbet ateşi önce görünsün, söz sonra gelsin.
- [x] **OT-173** Davul ve eşya isteyen bütün yerler: hangi tuş, hangi sekme, ne yapılacak, adım adım.

**2. Giriş baştan**
- [x] **OT-174** Oba dağın eteğine gerçekten otursun.
- [x] **OT-175** Arka plan derinlikle aksın; oba sağda uzaklaşsın, ateş solda yaklaşsın.
- [x] **OT-176** Göçmen kuşlar gerçekçi olsun.
- [x] **OT-177** Nöbet yeri büyüsün ve zenginleşsin.
- [x] **OT-178** Sol uç sık, karanlık orman olsun; alp geri dönsün.
- [x] **OT-179** Gece aynı bozkırdan sağa dönülsün; engeller bozkırın parçası olsun.
- [x] **OT-180** Yarmak, Kut ve gelişim dersleri Oba'nın başına taşınsın.

**3. Oba ve Albastı**
- [x] **OT-181** Bezirgan karanlık ve şüpheli olsun.
- [x] **OT-182** Albastı'nın gelişi adım adım kurulsun.

**4. Ölüm ve dördüncü son**
- [x] **OT-183** Ölüm sayacı ve zorluğa göre sınır.
- [x] **OT-184** Her on ölümde görünür yara (katman, yalnızca görüntü).
- [x] **OT-185** Her on ölümde sayısız uyarı, son beşte açık uyarı.
- [x] **OT-186** Dördüncü son.
- [x] **OT-187** Son ağaca dönüş ve bedeli.

**5. Yazı ve İngilizce**
- [x] **OT-190** Alp'in kendi çadırı: oyun orada başlar.
- [x] **OT-191** Sol ormanda tırnak izleri ve saç.
- [x] **OT-192** Gece yaya dönüş, uzakta büyüyen kızıllık, yanan çadır.
- [x] **OT-193** Sağ ormanın yarığı ve ormanın içindeki eğitim.
- [x] **OT-194** Kopuş ormanın açıklığında; orman Oba'nın girişine çıkar.
- [x] **OT-195** Ufuktaki obada okunur çadırlar, kapılardan ışık, ince duman.
- [x] **OT-188** Yazı: başlık New Rocker, menü ve eşya açıklaması Fira Sans Condensed, konuşma Alegreya (B, konuşması A).
- [x] **OT-196** Yanan çadır ve orman ateşleri tek kütle alev; içeriden ışık, kara duman, çöken iskelet.
- [x] **OT-197** Yarıda kesilen kayıt: eski kodda 120 ölümün 26'sında kayıt gidiyordu, yenisinde 0. Ayar dosyası da korunuyor.
- [x] **OT-189** İngilizce.

## 33. OYNAYIŞ NOTLARI (6. tur, KUT-hikaye-29)

**1. Hatalar**
- [x] **OT-198** İzlenen sahne kayda bağlı olsun, Yeni Oyun'da hepsi yeniden çıksın.
- [x] **OT-199** Kara Kuş'un üçüncü formu: blok ya da savuşturmadan sonra vurulamayan kuş.
- [x] **OT-200** Kırık Yay bir kez alınsın, F ile geri gelsin, köprüden sonra tamamen gitsin.
- [x] **OT-201** Bayterek'in girişine duvar ve görünür geçit.
- [x] **OT-202** Demir Kuyak'tan önceki sarkıt düşmanın değil oyuncunun üstüne düşsün.

**2. Dövüş**
- [x] **OT-203** Boss ve mini bossların kırmızı saldırısı bloklanmasın, takla kurtarsın; küçük atışlar kırmızı parlamasın.
- [x] **OT-204** Büyüler güçlensin.
- [x] **OT-205** Alp'in geri savrulması üç kademe olsun.
- [x] **OT-206** Albastı %30, Yelbegen %15 büyüsün.

**3. Sahneler**
- [x] **OT-207** Ulu Arçura'nın kendi girişi, Yelbegen'in ormandan gelişi.
- [x] **OT-208** Kınsız Kılıç ruhun eline otursun, kısa ara sahne.
- [x] **OT-209** Yangın ormanından Oba'ya yumuşak geçiş.

**4. Giriş**
- [x] **OT-210** Domuz tarlayı eşelerken görülsün.
- [x] **OT-211** Nöbet yerine ve obaya virajı dönmüş gibi geçiş.
- [x] **OT-212** Ruh duvarları sihirli geçit olsun.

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
- **OT-13 (vazgeçildi):** Öneri: yüzeyin altında yansıtan nehir, çam karaltıları, alçak pus, ay huzmeleri; şafak çeşidi. Beğenilirse nehir şeridi yeraltında sönmeli, kuyularda açık kalmalı.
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

## Kararlar (3. tur)

- **OT-43:** Havadan vuruş her silahta %45 daha ağır (`PlayerStats.air_power`).
- **OT-44:** Bakılan yönün tersine atılan takla geri takladır. Tuşa basınca alp zaten döndüğü için son 0,24 saniyedeki dönüş de sayılır (`back_roll_window`).
- **OT-45:** İki anlamı da karşılandı. Kut birliği tuşu O'dan **G**'ye geçti ve erken basış yarım saniye bekler; Tin birlikte daha yavaş gider (saniyede 13 → 9). Sersemleyen düşmanın açık kaldığı süre uzadı: parry 1,6 → 2,2 sn, kut koparma 2,8 → 4 sn; bitirici biraz daha uzaktan da başlar. Gamepad'de birlik yine sol çubuğa basış (boş tuş yok), Ayarlar'dan değişir.
- **OT-46:** Ayarlar > Kontroller. Çakışan tuş yer değiştirir, tek düğmeyle varsayılana dönülür, fare tuşları da atanır. Menülerin kendi tuşları (Enter, Esc, yönler, Q / E) sabit kaldı ki menüde kilitlenilmesin. Oyundaki bütün ipuçları atanan tuşu ve son kullanılan cihazı gösterir.
- **OT-47:** Kayın saplı, kartal yelekli, demir temrenli ok; ardında incelen hava izi. Duvara ve toprağa saplanıp kalır. Abası Okçu'nun oku isli sap ve kor temrenle ayrı.
- **OT-48:** Bekleme büyü bitince başlar: Davul 4, Yel Soluğu 8, Alazlama 10, Kut Çekme 12, Aba Töz 20, Böri Çağrısı 24 sn (`SpellData.cooldown`). Davul yuvasında saat yönünde açılan karanlık dilim ve kalan saniye; bitince yuva parlar, beklerken basılırsa kızıl çakar. Dinlenince sıfırlanır. Tin bedelleri değişmedi.
- **OT-50:** Zehir, ağırlaşma, körlük, Aba Töz ve sarf eşyası etkileri kendi satırında (`StatusRow`): simge, azalan halka, saniye. Kemer, silah adı ve büyü yuvalarıyla çakışmaz.
- **OT-51:** Üç öneri hazır, onay bekliyor (Google Fonts, OFL lisansı): A Grenze Gotisch + Grenze, B Cinzel + Alegreya, C Metamorphous + Almendra.
- **OT-52:** Oba'da artık at, kazık ve ata binilen yer yok; bozkır ağacının yanında boş bir bağlama kazığı ve doğuya giden izler var. Boz At, giriş bölümü (OT-78) alıştırılır, sonra Kurgan Yazısı'nın batı kazığının yanında bekler; düğümü yalnızca atı bulmamış eski kayıtta görünür. Eski kayıtta at bulunmuşsa bulunmuş kalır.
- **OT-53:** Ufukta koşan at sürüsü Kurgan Yazısı'ndan kaldırıldı. (OT-10'daki uzak sürü kararının yerine geçti.)
- **OT-54:** Üzüt'ün yanına iki hayalet: **Körmös** (dolanır, düz çizgide dalar; yalnızca dalarken kılıç ya da parry dağıtır) ve **Sıgıtçı** (yerinden kıpırdamaz, ağıdı halka halka yayılıp yaralar, soluğu keser, ağırlaştırır; kılıç hazırlıkta sesini keser). Ruh ve büyü hepsine işler. Oba tünelinde ve Mezar Yolu'nda.
- **OT-55:** Çalınan Can yerde artık simge değil: Albastı'nın kopuk avucunda atan iki dilimli can, içinde kor, kan damlar. Heybe simgesi de yenilendi.
- **OT-56:** Dokuz yeni kırılabilir nesne: Oba'nın yüzeyinde yayık, araba tekerleği, beşik ve sandık; yeraltında çömlek, ölü aşı kabı ve kemik; Kara Orman'da kovan kütüğü; mağarada kazığa geçirilmiş koyun kafası; Bayterek'te kayın kabuğu kova; Tamu'da curuf; bozkırlarda tekerlek, yel çalısı ve aş kabı. Ak Yazı ve Yer Ucu'nda ilk kez kırılabilir nesne var.
- **OT-57:** Bezirganın parası artık **tamgalı yarmak**: boyun tamgası basılı bakır para. Neden: hanın suçundan kaçan boy parasını çömleğe, beşiğe, mezara gömdü; kırılan eşyadan çıkması hikâyeye oturuyor. Bezirgan "Kut satılmaz, hanın sattı" diyor, böylece Kut yalnızca güçlenmeye kalıyor. Kırılan nesnelerin yarıya yakınından 1-3 yarmak çıkar, Kut çıkmaz (OD2-16'daki "az miktarda Kut" kararının yerine geçti). Yarmak ölünce düşmez, sayısı HUD'da Kut'un altında. Demirci yine Kut ve kara polad ister.
- **OT-57 (yan düzeltme):** Alışveriş menüsü ekrana sığmıyordu, açıklama ve Ayrıl düğmesi altta kalıyordu; mallar iki sütun oldu.
- **OT-58:** Siyah Tilki artık düşman değil: yeraltı hanının kızı, kara kürke dikilmiş tutsak. Bağı toprağa kazıklı; ruh çözünce doğuya koşup yol gösterir, iki kazıkta daha bağlanır. Üçüncü bağ çözülünce kürk düşer, Kut ve inin ağzı açılır. Kılıç ve atlı vuruş işlemez, kovalamaca kalktı. Eski kayıtta yakalanmışsa özgür sayılır. (DT-19'daki kovalamacanın ve OT-10'daki "tilki olduğu gibi kalır" kararının yerine geçti.)
- **OT-59:** Devrik kayın Kara Orman'dan kalktı; Kurgan Yazısı'nın doğu ucuna kayadan bir geçit yapıldı, ağzını o tıkıyor. Yine yalnızca orman yanından itilir. Eski kayıtta açılmışsa açık kalır. (OD-21'deki yerin yerine geçti.)
- **OT-60:** Kara Orman 24 karo uzadı: Ulu Arçura'nın açıklığı 17 karodan 41 karoya çıktı, toprak altından çıkışı da geniş alana yayıldı.
- **OT-61:** 1. form: can 780'den 1100'e çıktı, deri daha az geçiriyor (yaklaşık 1,6 kat uzun); ısırık dizileri topuz savurmasıyla karışıyor, canı azalınca topuz iki kez iniyor, bekleme kısaldı. 2. form: can artışı 2 kattan 1,5 kata indi, yaralı deri vuruşun yarısını geçiriyor (yaklaşık dörtte bir daha hızlı), hız ve hasar çarpanı düştü. Yetenekler "her hamlenin bir karşılığı var" düşüncesiyle yeniden kuruldu: boyun yağmuru dört işareti birden gösterir ve son baş yere saplı kalır (oradan tam yaralanır); yeni **baş savurma**: kopan başını kapıp atar, kılıçla geri vurulursa dev diz çöker; yer yaran topuzu saplar, o sırada deri açılır; ay soluğundan sonra soluğu hemen yeniden koparılabilir. OT-21'in kuralı (kalkan tutmaz, yalnızca tam zamanında takla) aynen duruyor. (OD-14'teki "can iki katına" sayısı değişti.)
- **OT-62:** Aşçıbaşı ilk kez kendi çizimini aldı: koca göbekli, ağzı dikişli, tek gözü kor, iki kazanlı dev; kazanı düştükçe çizimi de kazansız kalır. Kazancı koç kafatası maskeli, sırtında altı kızgın kazan taşıyan bir kambur; Kulaklı gözsüz, yarasa kulaklı, omurları dışarıda. Mağaradaki iki Kalkanlı Gölge koç kafatası miğferli ve kaburga kalkanlı. Hamleleri değişmedi. Dağ eteğinin kurt ve okçuları ortak düşman olduğu için aynı kaldı.
- **OT-63:** Şiş kapılınca alp'in silahı olur: kendi çizimiyle (her zırhta) mızrak gibi dürter, savurur. Göze dürtülünce dev kör olur, şiş elde kalır; savaş bitince ya da F ile yere bırakılır. Dev görüyorken bırakılırsa ocağa döner. Yuvalara ve kayda girmez. (OT-23'teki "elde taşınır, tek tuşla saplanır" biçiminin yerine geçti.)
- **OT-64:** Kılıç artık yere düşmez; zincirin düğümünü çözen ruh onu eline alır ve diz çökmüş devin başını o keser. Sonra **ruh kılıcı** kalıcı olur: ruh dışarıdayken K (ya da hedef yokken J) savurur, vuruş başına 6 Tin. Düşmanı yaralar, kılıcın içinden geçtiği ruhları dağıtır, kırılan duvarı ve nesneleri kırar, sallanan kütüğün ipini, sarkıtı ve dikeni keser, kolu uzaktan çeker. Tepegöz'ü eskiden yenmiş kayıtlarda da açıktır. (OT-24 ve öncesindeki "kılıcı beden alır, beden keser" biçiminin yerine geçti.)
- **OT-65:** Leylek diye görülen yaratık Bayterek'in yaban kazıdır (gök kazı, kaz yolu inancı). Kaldırılmadı, baştan çizildi: S boyun, kat kat kanat telekleri, kara uçlar; uykuda gagasını sırtına gömer, uçarken bacaklarını geriye toplar. Sırt hizası ve yolculuk değişmedi.
- **OT-66:** Savaş, alp yuvanın zeminine ayağını basınca başlar (`BossArena.needs_footing`); delikten tırmanırken başlamaz. Savaş sürerken delik kapalıdır (`Lid`), kimse yanlışlıkla aşağı düşmez.
- **OT-67:** Yuvaya sekiz dal eklendi (dördü 3, dördü 6 karo yüksekte). Alp yerden 14 pikselden yüksekteyse (dalda ya da havada) vuruşunun %75'i işler; yerden uzanan vuruş eskisi gibi %15. Yavruların düğümünü çözmek yine en büyük açıklıktır. Denge için can 1900 → 2300.
- **OT-68:** Kara su artık ışınlamaz: düşen 45 can yitirir (önce 28), sonra su bedeni havaya püskürtür; alp kavis çizip en yakın batan taşa ya da kıyıya iner. Taklanın dokunulmazlığı suda korumaz.
- **OT-69:** Tamu'dan Kurgan Yazısı'na giden doğrudan bir geçit yoktu; kastedilenin ölüler yolunun ucundan Oba'nın kurgan tüneline çıkan geçit olduğunu varsaydım. O geçit iki yandan da kalktı. Yerinde bir kuyu var: **adakların odası**na iner (balballar, Kalkanlı Gölge, onuncu kara polad), oradan alçak bir geçitle otağın önündeki ocağa çıkılır. Oba'daki tünelin ucu kaya oldu.
- **OT-70:** Otağ 600 pikselden 960 piksele uzadı; direkler, taht, hanın zinciri ve mangallar (beşten yediye) yeni genişliğe yayıldı. Erlik'in atılış ve kamçı erişimi de büyüdü.
- **OT-71:** Birlik artık yenilince ya da savaş yarım bırakılınca silinir, üçüncü formda yeniden açılır; Erlik ölünce kalıcı olur. **Eski kural değişti** (düzeltmeler 2, madde 21: "yetenek kayda geçsin" yalnızca zaferden sonra geçerli). Zaferi olmayan eski kayıttan da birlik düşer. Kut çekme sahnesini bir kez gören oyuncuda sahne kısa sürer.
- **OT-72, OT-75:** Erlik 1,2 kat büyüdü: geyik boynuzları, demir taç, kurukafa omuzluk, pullu zırh, kızıl pelerin, göğsünde yanan ocak. Üçüncü formda omuzluklar kopar, zırh ve pelerin yırtılır, kaburgalarından kor görünür.
- **OT-73:** Form 2'nin halkaları yerine gövdeyi önden ve arkadan saran gerçek zincir, ardında hanın soğuk mavi gölgesi. Ruh kutu sökünce zincir kopup saçılır.
- **OT-74:** Kut geri fırlayınca alp uzağa savrulur; ardı duvarsa Erlik'in üstünden otağın öbür yanına uçar.
- **OT-76:** Otağ kararır, Erlik'in ardında kızıl çark açılır, yerden ölülerin solukları avucuna akar, kut her davul vuruşunda biraz daha sökülür. Çarktaki işaretler süstür, yazı değildir `[UYDURMA]`.
- **OT-77:** Zafer yazısından 4,5 saniye sonra zafer ekranı: yolculuğun dökümü, "Tamu'da Kal" ve "Ana Menüye Dön". **OT-33 ("şimdilik dokunma") bununla değişti;** üç son hâlâ sonraki aşamada.
- **Denge:** Erlik'in canı 2700'den 2800'e çıktı (Kara Kuş güçlendiği için), form 2 ve 3'ün hasarı biraz düştü (0,95). Denetim oyuncusu savaşı 149 saniyede kazanıyor.
- **OT-78 (onaylandı, uygulandı):** Gözcü Sırtı. Zorunlu ölüm kaldı, yay ödünç, at burada alışıyor. Bütün sözler ve iki kısa sahne `giris_metni.gd` içinde, yer tutucu. Sallanan kütük ve düşen kaya burada az yaralar (16). Bitirene Yeni Oyun'da atlama sorulur; eski kayıtlar Oba'dan sürer.
- **OT-51 (onaylandı: A):** Başlıklar Grenze Gotisch, bütün öteki yazılar Grenze (`assets/fonts/grenze/`, OFL 1.1, lisansı pakete girer). Gotik yazı bütünüyle büyük harfle okunmadığı için başlıklar "Kara Orman" biçiminde yazılır (`UI.title_case`). Yazı boyları bir punto büyüdü.


## Kararlar (4. tur)

- **OT-84:** Silahlar iki sütun, satırlar kısa; altı silahla da menü ve "Ayrıl" ekranda. Test menünün ekrana sığdığını ölçer.
- **OT-80:** Uzun boss'ta giriş ve form sahnelerinin şeritleri incelir, kamera boynuzların üstüne bakar (`BossArena.intro_height`); savaşta zemin çizgisi ekranın altına oturur (`ground_line`). Savaş başlayınca bölge adı silinir, bu bütün bosslar için geçerli.
- **OT-79:** Savaşta zemin ekranın altına oturur, dev dikildiği hamlelerde kamera biraz daha yükselir (`ground_drop`). Sıçrayışı 74 pikselden 34 piksele indi; süresi ve ineceği yer aynı.
- **OT-81:** Dikdörtgenler `Shade` ve `SunZone` çizimindendi. Gölge artık tacın altında dar, yerde geniş, kenarı eriyen bir koyuluk; yerde benekli gölgesi var. Güneşin huzmeleri dört yandan eriyor, ay katına düz kenarla sarkmıyor. Gölgenin koruduğu alan aynı.
- **OT-83:** Bükülü halat, düğüm, al bez, kopan saçaklı uç, kaya kazığı ve baltayla yarılmış tahtalar `tools/environment/kopru_props.gd` ile çizildi. Köprü eğilince ipin ucu da gider; kesilen ip kayadan sarkıp salınır. Okun değdiği yer ve kesilme kuralı aynı.
- **OT-82:** Düz ova hendekten sonra basamak basamak sırta çıkıyor (dokuz karo), sonra Oba'nın kapısına iniyor. Boşluğu düşman doldurmaz, sayısı aynı kaldı: sazlı gölcük, devrik kağnı, yokuşta sıra taşlar, sırtta yalnız çam ve tuğ, ufukta yanan oba (yaklaştıkça açılır). Oba'nın girişine beşik, yayık, tekerlek kondu.
- **OT-85:** Bar ekranın dibine indi, ad barın soluna geçti, ardına koyu geçiş kondu. Bütün bosslarda geçerli. Tepegöz'de zemin barın yaklaşık 25 px üstünde ve artık hiç inmiyor (`ground_drop` kalktı): gözün en yüksek duruşu yine ekrana sığıyor. Kamera uzaklaşmadı.
- **OT-86:** Alt şerit yazıyı taşıyor: runlar ve ad yan yana, söz altta. HUD giriş ve form sahnesinde gizli. Görülen girişin kısa bandı da aynı şeritte. Erlik'te üst şerit 16 px.
- **OT-87:** Oba solarak belirmiyor; karaltı bir tepenin (`YananTepe`) ardından, sırta çıkıldıkça yükseliyor. Alevler koyulaştı, önüne duman kondu. Alp ve düşman parlatılmadı.
- **OT-88:** Ölçüm (`x`, karo): zamanında zıplayan at bir kez (361), geç zıplayan beş kez (302, 335, 347, 357, 361) yarımşar saniye duruyordu. Basamaklar ikiden bir karoya indi ve beşer karoya yayıldı; sırt dokuz yerine yedi karo yüksek. At tek karoluk basamağı tuşsuz aşıyor, bu bütün bozkırlarda geçerli. Şimdi iki durumda da duruş yok.
- **OT-89:** Saldırıların süresi, hasarı ve vuruş alanı değişmedi. Hareketler arasına kısa köprüler kondu; hazırlık süresinin içinde oynar, süreyi uzatmaz. Çizim sayfası büyüdü (2616×2904 → 3510×3600).
- **OT-90:** Abırga, Kara Tiyin, Pura; üçer tane; bölgede toplam 28 düşman ve Kara Kuş. Önce tek tek (Abırga gövdede, Kara Tiyin bulutta, Pura kaz dalının batısında), sonra eskilerle ya da birbirleriyle ikili. Kaynağı kesin olmayanlar `docs/kaynakca.md` içinde [SERBEST]. Dar dal için kural: üçü de yalnızca yere basan alp'e saldırır ve vuruşları alp'i dalın ucundan düşürmez (`spares_footing`). Eski düşmanların yeri değişmedi.
- **OT-91:** Yalnızca Kara Kuş'ta; öbür düşmanlar ortak sarı boyayı taşır. Çökünce kendi renginde kalır, bir kez ışır, sonra iki koyu çizgi arasında 2 piksellik altın kenar atar (1,7 sn). Kızıl uyarı 1 piksel ve hızlıdır; ikisi hiç aynı anda yanmaz. Üçüncü formda kenar ak altındır, altın kanatta kaybolmaz. Çöküşteki nefes 1,3'ten 3,4'e çıktı.
- **OT-92:** Kareler dört yandan kırpıldı, aynı kare bir kez duruyor (`packs_tight`). Üç formun görüntü belleği 329 → 168 MB, savaşın dokuları 1064 → 902 MB (GTX 1050 Ti). 1393 karede görünen piksel farkı yok. Arenaya girişte ve form geçişlerinde takılma önce de sonra da yok (33 ms üstü kare 0).
- **OT-93 – OT-97:** Girişin başına gün batımı eklendi. Kararlar:
  - Bölüm batıya, soldan sağa değil sağdan sola akar: güneşe karşı sürülür, gözcü ateşi obanın batısında kalır.
  - Dünya haritasında yeri yoktur (orada harita boş açılır), tek yönlüdür, Kut ve yaralı kımız vermez; tulum bulunana kadar kırılanlardan da kımız çıkmaz.
  - Son bozkırda oba, altındaki tepeyle birlikte ufukta yükselir; ışıkları gözcü ateşinden de görünür.
  - Dörtnal 65 sn. Süre açılış ve son bozkırdan değil, bölümün geri kalanından kısıldı; toplam dört dakikanın altında.
  - Domuzun canı 600, alp'in vuruşu dörtnalda 51: on üç isabet. Beceriksiz oynayan denetim oyuncusu bir iki denemede yener. Hiç atlamayan yenemez.
  - Domuzda zafer yazısı yoktur, Kut vermez. Yalnız kendi müziği ve öfke katmanı, gün batımının da müziği ve dörtnal katmanı var.
  - Domuz yıkılınca gün dört saniyede kararır, kamera ona döner: korların sönmediği karanlıkta görülsün diye.
  - 10. odadan hendek çıktı; atlama artık gün batımında öğrenilir. Eski yarım kayıtlar hendeği hiç görmez, Ak Yazı'da karşılaşır.
  - Gözcü ateşinin ardındaki çit kalktı, kopuk ip önünde seçilmiyordu.
- **OT-99:** Gün batımında zemin ekranın alt dörtte birine indi (üstten 203 px). Kamera artık zıplamayı izlemez, inişi izler; hendeklerin dibi görünür. Domuz dövüşünde zemin can barının 60 px kadar üstünde. Açılışta kamera biraz daha alçaktan başlar ki zemin baştan görünsün. Gözcü Sırtı ve öbür bölümler değişmedi.
- **OT-100:** Obanın kayını artık Gözcü Sırtı'nda devrilen ağacın çizimi: dolgun taç, ak gövde, dallarında bezler. Rengi günle döner, gecesi Gözcü Sırtı'ndaki renktir. Eski çizim silindi.
- **OT-101:** Yek baştan çizildi ve kendi davranışını aldı: alçak, silahsız, tavanda bekleyip düşer, sıçrar, duvardan geri atılır; sürüden aynı anda yalnızca biri hazırlanır. Canı 120 → 105, vuruşları 22/28 → 26/28. Erlik'in çağırdığı iki Yek de aynı yaratıktır.
- **OT-102:** Aldaçı'nın kulağı ve asası gitti; ince, uzun, süzülen bir örtü oldu. Vurmaz: uzaktan ölü yüzü yollar, dibine girene örtüsünü açar. Büyüyü susturan halkası aynı (150 px). Canı aynı, vuruşları 24 → 22 ve 24.
- **OT-103:** Temir Kan kulaksız, iri ve köşeli bir demir bey oldu. Pul düzeni ve kızgın demir aynı, pullar artık çizimde de düşüyor. Omuz, ayak basma ve zincirli çokmar yalnızca onun. Canı ve pul payı aynı; vuruşları 34/38/44 → 34/32/32 ve 44.
- **OT-104:** Kulaklı'nın görünüşü ve sesle avlanması aynı. İki vuruşu değişti: yakında tokmağıyla yeri döver, uzaktaki sese körlemesine atılır. Koşarken sesi gelen yere gider, alp'e değil. Hasarlar aynı (34, 30).
- **OT-105:** Kazancı artık kepçesini tokmak gibi indirmiyor: çanağını alp'in ardına takıp çeker, sonra yüzüne çorba savurur. Kazansız kalınca tos vurur. Kazan dökmesi aynı; kombonun toplamı yine 42.
- **OT-106:** Aşçıbaşı'nın kazanları boyunduruğun iki ucuna asıldı, silueti Kazancı'dan ayrıldı. Göbek tosu, savrulan kazanlar ve kazansız kalınca doğrama yalnızca onun. Hasarları eskisine yakın (60; kazansız 84, eskiden 96, ama daha hızlı).
- **OT-107:** Tamu'daki üç Kara Gölge kalktı. Yerlerine aynı noktalarda Örs Kurbağası (kıl köprülerin altı), Yek ve Kordoy (ölülerin yolu) kondu; düşman sayısı aynı.
- **OT-108:** Yek Tamu'nun kızıl karanlığında seçilsin diye çiziminin dışına bir piksellik soğuk mavi kenar geldi (`SpriteVisual.outline`). Kendi rengi aynı. Tavandayken ve vuruşa hazırlanırken kenar tam parlar.

## Kararlar (5. tur)

Kullanıcının kararları: gün batımı gerçektir, rüya değildir. Yayın adı "Kırık Yay". Tepegöz'ün başını ruh keser; o sırada beden vurulmaz, ruhun süresi bitmez. İki boss arası yolu bilene yaklaşık 5 dakika; yalnızca kısa kalan uzar.

- **OT-109:** Savaş başlamadan hiçbir boss alp'i fark etmez ve vurulmaz (`Boss.is_waiting`). Sorun Erlik ve Kara Kuş'taydı, öbürleri zaten yerinde duruyordu; altısı da test ediliyor.
- **OT-110:** Neden: kareler koşut çizilirken baltanın ağzının yönü ortak bir değişkendeydi, bazı kareler ters ağızla çiziliyordu. Yayda da aynı kusur vardı. İkisinin on bir sayfası yeniden çizildi; ikinci hafif vuruşun dönüşüne bir ara poz kondu.
- **OT-111:** Sağ ve sol sütun, yukarı ve aşağı satır değiştirir. Son satırın altı Ayrıl.
- **OT-112, OT-113:** At, binicinin katmanına ve çizim sırasında hemen arkasına girer; inince de orada kalır.
- **OT-114:** Kırmızı kadın Azgın Ocak İyesi. Mırıltı, fark etme, hazırlık, alev, kül, yaralanma, ölüm ve yatışma sesleri yapıldı.
- **OT-115:** "Blok" için kesik kayının tepesinde duran tuş yazıları, ardındaki tuğ ve tümseğin köşeli kenarı anlaşıldı; üçü de düzeltildi. Tuşlar zaten Gözcü Sırtı'nda öğretiliyor.
- **OT-116:** Tünel haritanın kenarına kadar uzadı, tavanı ağza doğru yükselir, gün ışığı kademeli girer. Dipsiz yarığın artık bir dibi var, düşen orada ölür (`Ucurum`).
- **OT-117:** Her at hendeği görünce kenarından sıçrar, karşıya kavisle iner.
- **OT-118:** Silah, zırh, takı ve büyü yalnızca heybeye girer; söz nereden kuşanılacağını söyler. Sarf eşyası kuşanılmadığı için boş kemere yine kendiliğinden girer. Yuva dolu değilken Heybe'den seçilen silah boş yuvaya girer.
- **OT-119:** Ufuktaki oba, uzaklaştıkça yavaşlayan küçük bir kaymayla ağaç ve dağlarla birlikte kayar. Uzak çekimde de yerinde durur.
- **OT-120:** Yalnızca alp'in yanından geçtiği ön çadırlar büyüdü (`ulu_yurt`); ufuktakiler uzak kalsın diye aynı.
- **OT-123:** Kaçışla domuz arasına yaklaşık yarım dakikalık sessiz yol girdi: müzik yok, at çekinir, yarılmış toprak, kırık çamlar, uzaktan ağır adım sesi.
- **OT-124:** Domuz önce sırtı dönük toprağı kazan bir karaltıdır; durur, doğrulur, döner, iki ağır adım atar. Yazısı ondan sonra gelir. Bir kez oynar, ölünce yinelenmez.
- **OT-125:** Uzaklaşma tam sayı piksel ölçeğine oturur (pencereye göre yaklaşık dörtte üçü). Çok küçük pencerede uzaklaşacak tam sayı kalmazsa kamera yerinde kalır.
- **OT-126:** Ufukta gözcü ateşi yanar ve yaklaştıkça büyür; tek söz: "Batıda gözcü ateşi göründü. Nöbet yerin orası."
- **OT-127:** Uyku ve uyanış aynı kamerayla, aynı yerde oynar: gece ilerler, at ürküp ipini koparır, alp onun uzaktan gelen sesine uyanır. Gözcü Sırtı'nın başı bunun için gün batımının sonuyla karosu karosuna aynı yapıldı; kendi ufkuna kaya geçidinin içinde geçilir.
- **OT-128:** İpucu engele yedi karo kala çıkar, geçilince kaybolur. Eskiden engelin önünde birkaç saniye takılınca çıkıyordu. Hikâye sözü ekrandayken yine bekler.
- **OT-129:** Balballar artık uyanmaz. Üç yavaş Kara Gölge taşların arasında baştan durur, kamera uzaktan gösterir. Köprüdeki Kalkanlı Gölge kendi sahnesiyle gelir: ağır adım, dönüş, kalkanı yere vuruş.
- **OT-130:** Üst kolu çatlak ve kıymıklı çizildi. Gerilince gıcırdar, her atışta biraz daha çok kıymık atar, son ip kesilince ikiye ayrılır.
- **OT-131:** Gölgelerden sonra duran çömlekten hep iki yarmak çıkar, ne olduğu o an yazar.
- **OT-132:** Kayının devrilmesi manzaradan doruğa taşındı; manzarada yalnızca balta sesi başlar. Doruk: balta susar, kayın devrilir, obadan kutlar yükselir, ocaklar söner, sıra alp'e gelir. Kimin yaptığı söylenmez. Yangın da köprüden buraya taşındı.
- **OT-133:** Göğe çekilen ruhu Asena'nın uluması durdurur. İlk ölümde önce toz ve çakıl akar, sonra kaya iner; diriliş ağacın dibinde diz çökmüş başlar.
- **OT-134:** Kamera yanmış çadırların üstünden, içeri yürüyen alp'e iner; kızıl göz alışması söner. Yalnızca girişten yürüyerek gelene oynar, bir kez.
- **OT-135:** Oba'nın tünele inen kuyusunu kökler tutar; yalnızca kam davulu açar. Davul Kurgan Yazısı'nda olduğu için atlanamaz. Tünele daha önce inmiş kayıtlarda açık başlar.
- **OT-136:** Tuş, iki bozkıra ilk girişte birer kez görünür.
- **OT-137:** Üzüt, Körmös, Sıgıtçı, Kara Kız ve Hollotuk'un canı var. Üzüt, Körmös ve Sıgıtçı'da kut kopunca ruh ete bürünür, kılıç o arada öldürür. Albastı'nın gölge klonları göz aldatması olarak tek vuruşta dağılmayı sürdürür.
- **OT-138:** Yalvarışın sonuna kadar vuruşlar işlemez.
- **OT-139:** İlk teslimdeki tablo hesaptı ve üç yol 5 dakikanın altındaydı. Yollar artık `tools/yol_olc.gd` ile tuşlarla oynanarak ölçülür; bulmaca ve zorunlu mini boss dahil, isteğe bağlı keşif hariç.

| Yol | Eski (ölçüm) | Yeni (ölçüm) | Eklenen yerler |
|---|---|---|---|
| Sarı Albastı → Albastı | 3,5 dk | 5,3 dk | beşikler salonu, tırnaklı geçit, demirli oda, canların suyu, eşyalar koridoru, dönen canların kuyusu |
| Albastı → Yelbegen | 4,5 dk | 5,1 dk | ay gölü, avcının evi |
| Yelbegen → Tepegöz | 3,5–4,4 dk | 5,1–5,6 dk | peri pınarı, çobanın ocağı, sayım ağılı, devin sepeti |
| Kara Kuş → Erlik | 3,5–4,0 dk | 4,6–5,6 dk, ortalama 5,2 (altı koşu, OT-166) | alacak terazisi, kara denizin Abra'sı, kıyı, taşların salonu, son kefe |
| Domuz → Sarı Albastı | – | 7,5 dk (OT-168) | – |
| Tepegöz → Kara Kuş | – | yaklaşık 6 dk; dövüşsüz alt sınır 3,9 dk (OT-168) | – |

  Deneme oyuncusunun canı bitince yerinde doldurulur (yol başına 1–5 kez).

- **OT-140:** Ulu Arçura arenada bekler; canı %30'a inince Yelbegen iner. Eskiden onu yenmiş kayıtlar doğrudan Yelbegen'le karşılaşır.
- **OT-141:** Üç okçu, Tepegöz'e benzemiş sapanlı çobanlar oldu; ok atmazlar.
- **OT-142:** Şiş her yerde 50 piksel. Dürtme yerine kılıç gibi savrulur, göze de öyle değer.
- **OT-143:** Göz kapalı kalır, üstünde çapraz kızıl çizik vardır. Şiş gözde saplı durmaz.
- **OT-144:** Üç kademe: göz açıkken, kör olunca, diz çökünce. Üçüncü "form" diz çöktüğü andır, yeni bir dövüş formu eklenmedi (kullanıcıya soruldu). İlk iki bağ isteğe bağlıdır, ışıkları devi sersemletir; sona kalan bağlar diz çökünce art arda çözülür. Zafer yazısı baş yere düştükten sonra çıkar.

- **OT-145:** Dalın üstünde yakınında durana kuyruğunu savurur; canı 130.
- **OT-146:** Büyü Kara Kuş yenilince yuvada belirir. Onu isteyen tek düğümü ruh da çözer. Yelbegen artık büyü vermez. Eskiden öğrenmiş kayıtlarda büyü durur.
- **OT-147:** Baştan çizildi; ilk yaklaşmada kamera ona döner, adı yazar, soru sorarken ekranda kalır.
- **OT-148:** İki kaz da kalktı: boşluğa dal basamakları, kök dibine inen kısayola asılı kütük geldi.
- **OT-149:** Suyla Kırığı (Bayterek) ve Gök Dilli (Tamu, İnan s. 126). Üzüt Oba'da ve gizli kurganda kaldı.
- **OT-150:** Sekiz dal hayal gibi durur; ruh birine dokununca o yandaki dördü 15 saniye taşır.
- **OT-151:** Üçüncü formda ana havada hiç yaralanmaz; ancak iki yavru birden çözülünce iner. Ay süzülüşünün sonundaki bedava açıklık kalktı.
- **OT-152:** Yavrudan ananın göğsüne kara bir ip uzanır, savaşın açılışı onu gösterir. Tahta suretler kalktı. Yuva ve gök yeniden çizildi. Bu arada bir hata çıktı: ruh yavrunun düğümünü yerden dolayı hiç göremiyordu, düzeldi.
- **OT-153:** Kısa ara sahne ve yeni zafer ekranı; otağın ateşleri artık zaferden sonra da sönük kalır.

- **OT-154:** Kamera boss'un düştüğü yerde kalır, orada bir iz belirir, iki kısa söz okunur: ilki hikâyeyi ilerletir, ikincisi soru bırakır. Kara Kuş ölmez, yuvasında oturur. Domuz ile Erlik'in kendi sahneleri zaten vardı.
- **OT-155:** Mezar Yolu, Kurgan Yazısı, Kara Orman, Tepegöz'ün Mağarası, Ak Yazı, Bayterek, Yer Ucu ve Tamu'ya geçitten ilk girişte on bir saniyelik varış sahnesi. Oba'nın kendi varışı vardı. Eski kayıtta gezilmiş bölgede oynamaz.
- **OT-156:** Gelen hasar ×0,5 / 0,75 / 1, düşman canı ×0,7 / 0,85 / 1, uyarı süresi ×1,45 / 1,2 / 1. Yeni Oyun'da sorulur, duraklatma menüsünden değişir. Düşme hasarı her zorlukta aynıdır.
- **OT-157:** Her boss formunun kendi yuvası var; parça KUT.exe'nin yanındaki `muzik` klasöründen de okunur. Liste ve süreler `docs/muzik_listesi.md` içinde.

- **OT-158:** Dünyaya yazılan bütün sözler ayrı bir görünürlük katmanındadır; sinema şeritleri gelince katman kapanır. Oba'nın yeraltındaki ruh dersi artık yalnızca odasındayken okunur. Tepegöz'ün başının kesilişi ile vedası tek sahnedir.
- **OT-159:** Şerit 42 piksel; söz de bölge adı da onun içindedir. Asena'nın ilk dirilişteki sözü sahnenin içine alındı.
- **OT-160:** Alp'in çevresinde ince ak kenar ve hafif ışık; ipler kendi ışığıyla yanar. Yalnızca üçüncü formda.
- **OT-161:** Düğüm çözülünce yavrunun boynundan kalkar, yavru doğrulup öter; ana yenilince geri gelmez.
- **OT-163:** Etkileşim, zıplama ya da onay tuşu 0,9 saniye basılı tutulur. İzlenen sahne ayarlarda durur, yeni oyunda da çıkmaz. Kopuş tek istisna: kut kopmadan oyun ilerlemediği için ikinci oyunda sözsüz ve kısa oynar. Boss'un adının yazıldığı giriş, form geçişleri ve çukurdaki üç saniyelik ölüm geçilmez.
- **OT-164:** Domuz, Sarı Albastı ve Ulu Arçura'nın yuvası vardı; Tuğrul, Temir Kan ve Yutpa'ya eklendi. Dosya konmazsa bu üçü bugünkü gibi müziksizdir.
- **OT-166:** Adakların odasından ocağa giden geçidi kapı tutar; yol altından dolanır, kapı ocak yanından açılır. Altı koşunun biri 4,6 dakikada bitti: yolu ezbere bilen, hiç okumayan ve durmayan oyuncu 5 dakikanın altına inebilir. Kara suyun üstteki kuyuya fırlatması ve ölçüm oyuncusunun başa ışınlanması bu arada düzeldi. Hanın Erlik'e önce suret yolladığı küçük bir hikâye eklentisidir.
- **OT-168:** Domuz → Sarı Albastı üç parçada ölçüldü: domuzdan uykuya 1,0 dk (`test_gun_batimi`), Gözcü Sırtı 3,6 dk (`test_giris`; gölgelerle dövüş hariç), Oba, davul ve tünel 2,9 dk (`yol_olc -- domuz_oba`). Tepegöz → Kara Kuş kat kat oynatılıp toplandı: araç bulut ve ay basamaklarında çok düştüğü için baştan sona tek koşu bitmedi. Dövüşler yaklaşık 140 saniye.
- **OT-167:** Kuyunun duvarları taş örgüdür: tırnak yarıkları, saç, el izleri, oyuklarda patik, tarak, kundak. Uzakta soluk canlar yükselir; basamakların ucunda mum, sıradaki yere giden yolda kıvılcım izi vardır.
- **Tepegöz'ün üçüncü kademesi** şimdiki gibi kaldı: dev diz çökünce açılır (kullanıcı onayı).

## Ertelenenler

## Kararlar (6. tur)
- **OT-198:** İzlenen sahneler artık ayarlarda tutulmaz, yalnızca kayıttadır. Açılış sahnesi de her Yeni Oyun'da oynar (tek basış geçer)
- **OT-199:** İki ayrı takılma vardı: savuşturulan ay süzülüşünden sonra gece açık kalıyordu, bir de sersemleyen kuş süresi dolduğunda aynı anda yine çöküp hiç kalkmıyordu
- **OT-201:** Batıda ak kabuklu duvar ve kök kapısı, gövdenin iki yanındaki açıklıkta yapraklı kök kemeri, doğuda duvar
- **OT-203:** Altın yıldız savuşturulur, buz mavisi yıldız yalnızca kalkanla tutulur, kızıl yalnızca taklayla kaçılır. Domuz at üstünde dövüşülür: kızılı orada zıplayarak aşılır. Aşçıbaşı'nın çevirmesi 0,42 yerine 0,24 sn sürer (takla kurtarsın)
- **OT-204:** Tam isabet, kılıcın ağır vuruşu 42 iken. Boss ve mini boss'a büyünün %70'i işler; Alazlama ruhani yaratığı 4 yerine 1,6 kat yakar (temel hasarı dört kat arttı)

| Büyü | Önce | Sonra | Ağır vuruşa oranı |
|---|---|---|---|
| Alazlama | 18 | 78 | 1,86 |
| Böri Çağrısı | 36 | 98 | 2,33 |
| Davul (üç vuruş) | 7 | 40 | 0,95 |
| Yel Soluğu | 1 | 18 | 0,43 |
| Yel Soluğu, duvara çarpınca | 11 | 46 | 1,10 |
| Aba Töz (üç pençe) | 24 | 60 | 1,43 |
| Kut Çekme | 23 | 23 | can çeker, vurmaz |
- **OT-205:** Kontrol üç kademede de 0,35 sn'de döner (öncekiyle aynı). En ağırda doğrulmanın sonu yalnızca görüntüdür, alp kıpırdayınca kesilir. Ağır vuruşta alp vurana döner

- **OT-206:** Albastı 1,3 katı (`albasti_iri.gd`, kare 240×220, ayak (120, 182)), Yelbegen 1,15 katı (kare 268×214, ayak (120, 206)). Piksel büyütülmedi: şekiller büyük çizildi, yüz ve başlar yeniden çizildi. Vuruş alanları, erişim, işaretler ve parıltılar aynı oranda büyüdü. Yelbegen'in arenasında zemin ekranda yükseldi (`ground_line`), Albastı'nın karanlığında ateşlerin ışığı 78'den 92 piksele çıktı. Gölge klonları, Sarı Albastı ve ocak iyesi eski boylarında kaldı
- **OT-207:** Ulu Arçura'nın kendi girişi (adı, "Ormanın eski iyesi", doğruluşu, can barı). Canı %30'a inince orman susar, yedi çift göz açılır (`DerinKaralti`), üç boyun onu çamların ardına çeker; şölen yalnızca gölge, sallanan çam ve sestir. Sessizlikten sonra Yelbegen sağdan çamları devirerek koşar, kükrer, adı yazılır. Sağda kaya duvar olduğu için kayanın ardından, çamların arasından öne doğru koşar. Gökten iniş kalktı. Gelişi basılı tutunca geçilir, ad girişleri geçilmez. `tests/test_yelbegen_gelis.gd`
- **OT-208 – OT-209:** Kılıç sahnesinde demir ruhun elinde çözülür. Gözcü Sırtı'nda ve Oba'da ayrı müzik olmadığı için müzik değil ortam sesi ağır ağır değişir
- **OT-210:** Tarla yalnızca görüntüdür, dövüşü değiştirmez. Ölü domuz gece aynı tarlada yatar
- **OT-211:** Dönemeçte ay ve yıldızlar yerinde kalır, dağlar ve sırtlar döner. Oba yansımaya geçmez, yine doğudadır: dönüş yolu orasıdır
- **OT-212:** Bütün `SpiritVeil` perdeleri aynı geçittir; Demirci perdesi kendi turuncusunda kalır
- **OT-213:** Ruh geçidi köklerden bir kemerin içindedir (`perde_kemeri.gd`), çarpışması kemerin genişliğindedir. Açılınca kemer boş kalır. Tamu'daki terazinin geçidi daha yüksek bir kemer kullanır
- **OT-214:** Karanlıktaki yedi baş kendi çizimiyle görünür (`karanlik_bas.gd`): kaş, çene, diş, boynuz. Arçura'yı üç ağız sırtından, omzundan ve kolundan ısırıp çeker; boynun yalnızca ucu avın önündedir. Kapma 0,1 sn uzadı ki açılan ağız okunsun
- **OT-215:** Albastı'nın üç formu üç ayrı çizimdir: kambur, dört ayak, saçtan yükselen. Hasar, can, eşik ve saldırı süreleri değişmedi; geçişler 4,2 ve 5 saniye, ölüm 4 saniye sürer, geçişte alp yaralanmaz. Havadayken form değişirse önce yere düşer. Gölge klonları yalnızca ikinci formda çıktığı için hep dört ayaklıdır. İlk formun ikinci vuruşu saç kırbacıdır
- **OT-216:** Ulu Arçura kök dededir; kor yarık canıyla açılır, kutu koparılınca ağzına kadar açılır. Hasar, can ve süreler değişmedi. Gövdesi irileştiği için vuruş alanı 80×92'den 84×104'e çıktı. Yerden çıkan kökleri kollarının kökleriyle aynıdır, dökülen yaprak yosun ve kabuk oldu
- **OT-217:** Son rötuşlar. Çalınan Can, Albastı'nın bedeni kaybolup vedası bitince belirir. Beden kızıl parçalara dağılmaz: yumak çözülür, canlar çıktıkça söner ve yere akar (ölüm 5 saniye). Üçüncü formda yüz ve gözler gövdenin mavisinden ayrıldı. Bütün bosslarda giriş, alp yere basınca başlar: havadan girince adın yazılması Ulu Arçura'ya özgü değildi
- **OT-218:** Erlik'ten sonra açılan zafer ekranı kaldırıldı (OT-77 ve OT-153 bununla değişti); oyuncu oyunu bitti sanıyordu. Söz biter, ateşler söner, sessizlikten sonra yarık açılır, kamera ona bakıp ışıkla alp'e döner, kontrol hemen gelir. Işık geçidin ağzına kadar sürer; 35 saniye oyalanana bir kez daha atar. Sönen mangalın alevi artık çizilmez. Döküm yalnızca dört sonun ardındadır
- **OT-219:** Erlik'in otağındaki yarık alev gibi durmuyor: tavandan yere inen, kenarı kırık taş ve kök, çevresine ince çatlaklar yayılan bir çatlak. Dibi yürünen tünele kavuşur, ışık içinden sızar
- **OT-220:** Açılış sahnesi baştan yapıldı. Sözler aynı; Bayterek'in dallarında doğan kutlardan çürüyen köke tek çekimde inilir. Söylenen artık görülür: kutlar doğar, birer birer düşer, kök çürür
