# Üç son: taslak

> **Bu taslağın hikâyesi [hikaye_son.md](hikaye_son.md) ile değişti (2026-12-23); çelişirse orası geçerlidir.** Alp sonu "kökü kes" değil **boş taşı dik**; Kam sonunda alp ölür, ata kam olur, bedeni taşa dönmez; tanıklar ve eksik gösterme orada Bölüm 6'dadır. Buradan yalnızca akış, oda ve iş dökümü kullanılır.
>
> **Durum (2026-12-24):** Üç son da oyunda (MD-40, MD-35): `scenes/levels/kok/`, `scenes/ui/son_sahnesi.tscn`; testleri `tests/test_kok.gd`, `tests/test_sonlar.gd`. Aşağısı ilk taslaktır, uygulanan hâl değildir. Çerçeve (Alp, Kam, Han) `.claude/commands/ihtisam.md` içinden gelir. Sözler örnektir.

## Fikir

Savaş bir şeyi çözmez. Erlik yenilir ama **alacağı durur**: kök hâlâ onundur, çünkü ona verilmiştir. Oyuncu borcun ne olacağına karar verir.

Dayanak: Tanrı Erlik'e "günahlarını benden gizleyenler senin halkın olsun" der (İnan, s. 15). Han suçunu gizlediği için bütün boy Erlik'in oldu. Bundan üç yol çıkar:

| Son | Borca ne olur | Seçimi yapan |
|---|---|---|
| **Alp** | Kılıçla kesilir. Ödenmemiştir, yalnızca ertelenir | Beden |
| **Kam** | Suç açığa söylenir. Gizli kalmayan suç Erlik'in değildir, borç düşer | Ruh |
| **Han** | Alacaklının yerine geçilir. Borç artık alp'indir | Kut birliği |

**Menü yok.** Seçim, oyunun öğrettiği üç hâlden biriyle yapılan tek bir harekettir.

## Akış

1. **Erlik diz çöker, ölmez.** "Alacağını aldı" yazısı kalkar. Tek sözü: *"Beni yendin. Alacağımı yenemedin."* Otağın arkasında kökün dibine inen yarık açılır, oyun kaydedilir.
2. **Kökün dibi** (yeni, küçük oda, düşmansız): çürüyen dev kök, ortasında kara düğüm. Solda zincirli hanın ruhu, sağda boş taht. Tepede çok uzakta gün ışığı.
3. **Asena** ilk kez ağaçsız yerde belirir: *"Seni buraya ilk ben getirmedim. Atalarını buradan ben çıkarmıştım."* Burası ata mağarasının dibidir; sır burada kapanır.
4. Oyuncu odada serbesttir, geri de dönebilir. Üç hareketten birini **üç saniye sürdürünce** seçim olur, bırakırsa geri alınır.

## 1. Alp: kökü kes

- **Hareket:** Bedenle, kara düğüme ağır saldırı (üç vuruş, basılı tutarak).
- **Şart:** Yok. Her oyuncuya açıktır.
- **Sahne:** Düğüm parçalanır, çürük çekilir, kök yeşerir. Alp obaya döner; kayının kütüğünden filiz çıkmıştır. Kuş Yolu'nda ise kazlar artık uçmaz: ölülerin yolunu gösteren kalmamıştır. Hanın ruhu zincirinde kalır, suçunu söylememiştir.
- **Son kare:** Kesik kütüğün yanında bir balbal daha. Yüzü yoktur.
- **Son söz:** *"Borç kesilmez. Bekler."*

## 2. Kam: ipini kes (gerçek son)

- **Hareket:** Ruhu çıkar, hanın zincirini çöz, sonra ruh kılıcıyla **kendi ipini** kes. Oyun boyunca ruhu bedene bağlayan ip ilk kez kesilebilir.
- **Şart:** Alp suçu tanıklarıyla bilmelidir. Dört delil ve Yaşlı Kam'ın görevi:

| Delil | Yeri | Bugün |
|---|---|---|
| Kesik kayın | Oba yüzeyi | Var (`oba:kesik_kayin`) |
| Hanın zafer yazıtı | Kurgan Yazısı | Var (`yazi:han_yazit`) |
| Kırık tamga | Ak Yazı, ıssız oba | Var (eşya) |
| Balbal taşı parçası ("Kökü verdim, kutu verdim") | Oba'nın gizli odası | Var (eşya) |
| Ruhların adları | Yaşlı Kam'ın üç karşılaşması | **Yapılacak** |

- **Şart eksikse:** İp kılıcın altında gerilir ama kopmaz. Asena: *"Adını bilmediğin borcu ödeyemezsin."* Oyuncu cezalanmaz, eksiğini arayıp döner.
- **Sahne:** Ruh delilleri tek tek söyler; her biri kökte bir düğüm çözer. Sonuncusunda han ilk kez başını kaldırır ve kendi ağzıyla söyler: *"Ben verdim."* Zincir düşer, Erlik kökü bırakır: *"Gizlenmeyen benim değil."* Ruh ipini keser, beden diz çökmüş hâlde kalır.
- **Son kare:** Oba yeniden kurulmuştur. Kütüğün yerinde genç bir kayın, dibinde diz çökmüş taş bir alp. Bir çocuk dala bez bağlar, Umay'ın eli dönmüştür. Gökte kazlar, önlerinde gök renkli bir ruh.
- **Son söz:** *"Kaçan delirir, dönen kam olur."* (Oba bozkırındaki yankının karşılığı)

## 3. Han: tahta otur

- **Hareket:** Kut birliğini aç (G) ve boş tahtın önünde etkileşimi basılı tut.
- **Şart:** Yok; birlik Erlik'ten sonra zaten açıktır.
- **Sahne:** Alp hanın yaptığının aynısını yapar: güç için kutunu verir. Birliğin gök rengi yavaşça kızıla döner, geyik boynuzları alnından çıkar. Asena geri geri çekilir ve ilk kez **uzaklaşarak** kaybolur.
- **Son kare:** Otağın kapısında yeni bir alp. Kamera tahttadır; boss adı bandı alp'in kendisi için çıkar: *Alacaklı*.
- **Son söz:** *"Bana verileni aldım."* (Erlik'in Tamu'daki sözü, bu kez alp'ten)

## Yaşlı Kam: üç karşılaşma

Kam sonunun yolu ondan geçer. Kısa konuşur, görev listesi vermez.

| # | Yer | Ne ister | Ne verir |
|---|---|---|---|
| 1 | Kurgan Yazısı, kam mezarının yanı | Hiçbir şey; alp'in ruhunu görür: *"Seni kim çağırdı, biliyor musun?"* | İlk ad ve "ata" kam oluşu |
| 2 | Kara Orman, kök geçidi | Sönmüş ateşine ardıç tütsüsü | İkinci ad; Umay'ın neden çekildiği |
| 3 | Yer Ucu, ata mağarasının ağzı | Üç adı sırayla söylemek (Yayuçı'nın soru menüsüyle) | Toy ayini: davulu çalar, delilleri sayar, eksik olanı sezdirir |

## Yeniden oynanış

- Seçimden sonra kısa döküm ekranı (bugünkü zafer ekranı) ve ana menü. Kayıt **seçimden önceki** ana döner, öbür sonlar baştan oynamadan görülebilir.
- Görülen sonlar kayda değil `settings.cfg` içine yazılır; ana menüde her biri için bir damga belirir.
- Güçlenmiş yeniden başlama (New Game+) bu işe girmez. Önce sonların oturması gerekir.

## Yapılacaklar

| Parça | Dayandığı şey | Büyüklük |
|---|---|---|
| Erlik'in ölmeyip diz çökmesi, yarığın açılması | `BossArena`, `ExitDoor` | Küçük |
| Kökün dibi odası | `tamu` karoları, harita aracı | Orta |
| Üç hareket ve basılı tutma göstergesi | `Spirit`, `Player.unite`, `HanChain` | Orta |
| Üç kapanış sahnesi | Açılış sahnesi ve arka plan çizimleri | Büyük |
| Yaşlı Kam: çizim, üç yer, sözler | Bezirgan ve Yayuçı'nın düzeni | Orta |
| Sonların kaydı, menü damgaları, testler | `UI`, `GameManager` | Küçük |

Önerilen sıra: Yaşlı Kam → kökün dibi ve hareketler → kapanış sahneleri.

## Kaynak notu

- "Günahını gizleyen senin halkındır": İnan, s. 15. Suç söylenince borcun düşmesi `[YORUM]`.
- Yaşlı kamın adaya ruhların adlarını öğretmesi: `docs/kaynakca.md`, Kam sınavı. Üç ad ve yerleri `[UYDURMA]`.
- Göç eden kazların ölülere yol göstermesi, taşlaşan beden, tahta geçme `[UYDURMA]`.

## Karar bekleyenler

1. **Han sonunda oyuncu uyarılsın mı?** Önerim: hayır, yalnızca Asena'nın geri çekilmesi uyarı olsun.
2. **Kam sonunun şartları oyunda söylensin mi?** Önerim: açıkça değil; üçüncü karşılaşmada Yaşlı Kam eksiği sezdirir.
3. **Alp'in bedeni Kam sonunda ölür mü?** Önerim: söylenmesin; taş alp'in elinin altındaki bez taze olsun.

## Dördüncü son: Bırakılan (OT-183 – OT-187)
- **Nasıl açılır:** Girişten sonraki ölümler sayılır. Sınır Zor 40, Orta 50, Kolay 60. Oyuncuya sayı söylenmez; ölüm ekranında ata ışıkları söner, alp yaralanır, Asena'nın sözü değişir, son beş ölümde uyarı açıktır.
- **Sahne:** Girişteki kopuşun aynısı, aynı kadraj ve ışıkla; yalnızca uluma yoktur. Ardından sayılan taşlar ve yüzü boş taş.
- **Sonrası:** Son ağaca dönülür. Taşınan Kut gider, en ağır yara kalır, sayaç 10 geri çekilir. Damgası ana menüdedir: kopan ip.
- **Son söz seçenekleri** (oyunda şimdilik birincisi):
  1. *"Toprak seni aldı. Tutan kalmadı."*
  2. *"Biri seni bırakmıyordu. Bıraktı."*
  3. *"Toprak bekledi. Eller yoruldu."*
- **Kaynak:** Ataların kamı tutması kam sınavından gelir (`docs/kaynakca.md`); her ölümde yorulmaları ve bırakmaları `[UYDURMA]`.
