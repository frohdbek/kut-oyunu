---
description: KUT'un dünyasını, düşmanlarını, eşyalarını, büyülerini ve çevre etkileşimini kaynaklara dayanarak planla ve UYGULA; onay beklemeden, bitene kadar kendi başına ilerle
argument-hint: [boş = kaldığın yerden devam; ya da aşama adı: "arastirma", "dokum", "tasarim", "uygula"]
---

# Görev

KUT'un dünyasını souls-like hissini güçlendirecek şekilde yeniden planla ve **uygula**: dünya yapısı, bölgeye özgü düşmanlar, eşya çeşitliliği, çevre etkileşimi, şamanizme dayalı büyüler ve gelecek içerik.

Önce `CLAUDE.md`'yi ve `docs/kaynakca.md`'yi oku. Oradaki bütün kod, test, commit ve üretim kurallarına uy.

---

## Çalışma biçimi: otonom

Kullanıcı bu işi **onay beklemeden, bitene kadar** yapmanı istiyor.

1. **Onay bekleme, soru sorma.** Bir karar gerektiğinde en makul seçeneği seç, gerekçesini `docs/dunya_ilerleme.md` içindeki **Kararlar** bölümüne yaz ve devam et. Kullanıcının sonradan bakması gereken konuları **Kullanıcıya sorular** bölümüne ekle; bunlar işi durdurmaz.
2. **İlerleme dosyası tek doğru kaynaktır:** `docs/dunya_ilerleme.md`. Yoksa oluştur. İçinde aşamaların ve uygulama maddelerinin onay kutulu listesi, Kararlar, Kullanıcıya sorular ve Ertelenenler bölümleri olsun. Her madde bitince hemen işaretle.
3. **Kaldığın yerden devam:** `$ARGUMENTS` boşsa ilerleme dosyasındaki ilk bitmemiş maddeden başla. Bağlam özetlendiğinde (auto-compact) ya da yeni oturumda yine önce bu dosyayı oku.
4. **Sıra:** arastirma → dokum → tasarim → uygula. Bir aşama bitince durmadan sıradakine geç.
5. **Bağlamı koru:** Kitap taramalarını ve web araştırmalarını alt ajanlara (Task) böl; her ajan kendi kitap grubunu ya da konusunu okuyup not dosyası yazsın, sen notları birleştir. PDF'leri baştan sona okuma; içindekiler ve dizinden ilgili sayfaları bul.
6. **Güvenlik ağı:**
   - Her uygulama maddesinden sonra ilgili testleri ve etkilediğin bölgelerin testlerini çalıştır, sonra commit at. Commit mesajı maddenin kimliğiyle başlasın (ör. `[DT-07] Kurgan Yazısı arazisi`).
   - Bir madde testleri geçemiyorsa en fazla üç düzeltme denemesi yap. Olmazsa o maddenin değişikliklerini geri al (`git restore` / `git revert`), **Ertelenenler**'e nedeniyle yaz ve sıradaki maddeye geç.
   - Mevcut bir bölgeyi, boss'u ya da sistemi silmeden önce yerine geleni çalışır hale getir. Eski kayıt dosyaları bozulmamalı.
   - Her aşamanın sonunda ve uygulamada her 3-4 maddede bir `git push` yap.
   - Release çıkarma, GitHub ayarlarına dokunma, dosya silme izni gerektiren toplu işler yapma.
7. **Limit dolarsa:** Elindeki maddeyi tamamlanmış ya da geri alınmış bir noktada bırak, ilerleme dosyasını güncelle, commit at. Kullanıcı yeniden `/dunya-tasarimi` yazınca kaldığın yerden sürersin.
8. **Bitince:** `CLAUDE.md`'yi (ilgili bölümler, kontroller, yol haritası) güncelle, son push'u yap ve kullanıcıya kısa bir özet ver: ne eklendi, neler ertelendi, hangi kararlara bakması gerekiyor.

---

## Çerçeve

- **Mevcut dünya yalnızca bir başlangıç noktası:** Oba ↔ Kurgan Yazısı ↔ Kara Orman ↔ Oba halkası, ardından Kara Orman → Tepegöz'ün Mağarası → Ak Yazı → (Bayterek'in Dalları) → (Tamu) zinciri. Bölge sayısını, sırasını, bağlantılarını ve haritaların biçimini değiştirebilirsin; yeni bölgeler ve bozkır geçitleri ekleyebilirsin. Her değişikliği gerekçesiyle `docs/dunya_plani.md`'ye yaz.
- **Korunacak ilkeler:**
  - Haritalar büyük, birbirine bağlı ve zincir hissi veriyor.
  - Savaş bölgeleri ile atla gezilen bozkırlar dönüşümlü ilerliyor. Bozkırlar at deneyimi için optimize edilmiş mekânlar.
  - Dünya hikâyedeki yolculuğu izliyor: bozkırdan Bayterek'in dallarına, oradan köküne ve Tamu'ya.
- **Mevcut olanı yeniden kullanmak önceliklidir:** bölgeler, bosslar, düşmanlar, eşyalar ve sistemler. Var olan bir haritayı tamamen değiştirmeyi öneriyorsan neyin korunacağını ve neyin yeniden yapılacağını ayrıca yaz.
- **Teknik sınırlar sabit:** 2D side-scroller, 480×270 çözünürlük, 16 px karo, mevcut ölçüler (zıplama, takla, at hızı, ruh ipi). Sprite ve sesler mevcut araçlarla (`tools/`) kodla üretilebilir olmalı.

## Kaynak kuralı (bütün aşamalar için)

- **Kitaplar:** `C:\Users\acikm\Desktop\Türk Tarihi`
  - Bahaeddin Ögel – *Türk Mitolojisi* (2 cilt)
  - Bahaeddin Ögel – *Türk Kültür Tarihine Giriş* (9 cilt: köy ve şehir hayatı, ev, yemek, giyim ve süslenme, tuğ ve bayrak, ordu ve ordugâh, devlet ve mehter, halk müziği aletleri)
  - Emel Esin – *Türk Kozmolojisine Giriş*, *Türk Sanatında İkonografik Motifler*
  - Abdülkadir İnan – *Tarihte ve Bugün Şamanizm*
  - *Dede Korkut Kitabı* (Muharrem Ergin)
- Mitolojik ya da kültürel **her yeni unsur** (yer, yapı, yaratık, düşman, NPC, eşya, büyü, mekanik, gelenek, motif) bu kitaplara dayanmalı. `docs/kaynakca.md`'ye yazar, kitap ve sayfa ile ekle.
- Kaynağı yoksa `[YORUM]` (kaynaktan esinlenip uyarlandı) ya da `[UYDURMA]` (oyun için icat edildi) olarak etiketle. Kaynakta olmayanı varmış gibi sunma.
- Odak: İslam öncesi Orta Asya, Göktürk, Uygur, Oğuz ve Altay-Sibirya.
- Kitaplardan uzun alıntı yapma; kendi cümlelerinle özetle, sayfa numarası ver.

---

## Aşama 1 — arastirma

Web'de araştır. Bulguları kaynak bağlantılarıyla `docs/arastirma_dunya.md`'ye yaz. Her ilkenin sonuna "KUT'ta nasıl uygulanır" diye bir satır ekle.

- **Souls-like bölüm tasarımı:** birbirine bağlı dünya, açılan kısayollar ve "eve dönüş" hissi, dinlenme noktalarının aralığı, ufuktaki işaretler ve manzara anları, dikey katmanlar, pusu ve gözetleme, risk-ödül sapakları, çevreden anlatılan hikâye, boss öncesi gerilim koridorları.
- **Düşman tasarımı:** bölgeye özgü düşman aileleri; her düşmanın kendini gösterebileceği mekân (aynı düşmanın farklı arazide farklı tehlike oluşturması); mini bossların yeri ve işlevi.
- **Eşya tasarımı:** souls-like oyunlarda eşya çeşitliliği, eşya açıklamalarıyla hikâye anlatımı, build çeşitliliği, sarf malzemeleri ve atılabilir eşyaların dövüşe katkısı.
- **Büyü ve yetenek sistemleri:** souls-like oyunlarda büyülerin dövüşle dengesi, kaynak (mana/odak) yönetimi, büyü öğrenme yolları (NPC, eşya, keşif).
- **Çevre etkileşimi:** kırılan duvarlar, kollar ve mekanizmalar, ateş, su ve rüzgârın oynanışa etkisi, çevreyi düşmana karşı kullanma.
- **2D örnekler:** Hollow Knight, Blasphemous, Salt and Sanctuary, Ender Lilies gibi oyunlar dünyalarını, düşmanlarını, eşyalarını ve yeteneklerini nasıl kurmuş?
- **At ve geniş alan:** Elden Ring (Torrent), Shadow of the Colossus ve 2D'de binek kullanan oyunlar. Hız, ritim, görüş mesafesi ve boşluk hissi nasıl kurulmuş?

## Aşama 2 — dokum

`docs/dunya_plani.md`'yi oluştur, `CLAUDE.md`'den bu dosyaya bağlantı ver.

**Her harita için:**
- Boss ve arena yeri, boyut, bağlandığı bölgeler (`exit_id`)
- Odalara bölünmüş hali: her odaya kısa bir ad ve kimlik ver (ör. `OBA-03 Kazıklı Tepe`), içindekileri yaz
- Mevcut düşmanlar; hangilerinin birden çok bölgede tekrar ettiği
- Mevcut eşyalar ve etkileşimli nesneler
- Boş ya da zayıf kalan alanlar ve yeni içerik için uygun yuvalar

**Ayrıca:**
- Bütün eşyaların listesi: silahlar, zırhlar, takılar, sarf ve hikâye eşyaları; nerede bulundukları.
- Bütün odalar arası bağlantıların Mermaid diyagramı. Tek yönlü kapılar, kısayollar, ruhla açılan yollar, boss sonrası açılan geçitler ve atlı geçişler ayrı biçimde gösterilsin.

## Aşama 3 — tasarim

Araştırma ve dökümü birleştirip tasarla. **Her öneri için:** hangi haritaya ve hangi oda yuvasına gireceği, mevcut sistemlerden hangisini kullandığı ya da hangi yeni sistemi gerektirdiği, ve kaynağı. Sonuçları `docs/dunya_plani.md`'ye işle.

### 0) Dünya yapısı
- KUT için en iyi dünya yapısını tasarla: bölgeler, bozkır geçitleri, sıraları, bağlantıları, kısayollar ve geri dönüş yolları.
- Mevcut yapıyla karşılaştır: neyi koruyorsun, neyi değiştiriyorsun ve neden.
- Yeni yapıyı Mermaid diyagramıyla çiz. Diğer bütün öneriler bu yapıya göre yerleşsin.

### 1) Bölgeye özgü düşmanlar
- Her haritanın **kendine özgü bir düşman ailesi** olsun. Düşmanlar o bölgenin mitolojisinden, coğrafyasından ve hikâyedeki yerinden doğsun. Her düşmanı kitaplardaki bir yaratık, ruh, inanç ya da kültürel unsura dayandır.
- Mevcut ortak düşmanlar (Kara Gölge, Kara Kurt, Abası Okçu, Kalkanlı Gölge) hangi bölgelerde kalmalı, hangilerinin yerine bölgeye özgü düşman gelmeli, öner.
- Her düşman için: görünüş, davranış, saldırılar, bedenden ayrılma ve büyülerle ilişkisi, düşürdüğü eşyalar ve kaynağı.

### 2) Haritaların büyüklüğü ve çeşitliliği
- Haritalar, **her düşmanın hakkını verecek kadar büyük ve çeşitli** olsun: okçu için yükseltiler, sürü düşmanları için açık alanlar, pusu kuran düşmanlar için dar geçitler, ağır düşmanlar için geniş arenalar.
- Her bölgede birbirinden farklı alt alanlar olsun: yüzey, yeraltı, dikey yapılar ve sapaklar. Aynı tip oda arka arkaya tekrar etmesin.

### 3) Çevre düzenlemesi
- Her bölgenin kendine özgü kimliği, ufuk işaretleri, manzara anları ve çevreden anlatılan hikâye parçaları.
- **Bozkırlar (at için):** inişli çıkışlı arazi, dörtnalda atlanan hendekler ve sırtlar, uzun görüş çizgileri, her 40-60 karoda bir dikkat çeken nokta, yoldan sapınca bulunan ödüller, yılkı ve kuş sürülerinin yerleşimi. Şu an Kurgan Yazısı ve Ak Yazı neredeyse dümdüz ve ortaları boş; bunu çöz.

### 4) Çevre etkileşimi
- Oyuncunun dünyayla etkileşebileceği nesneler ve sistemler: kırılan duvarlar ve gizli geçitler, kollar ve kapanlar, ateş (yakılan çalılar, meşaleler, ocaklar), su, rüzgâr, çöken yapılar, düşmana karşı kullanılabilen tuzaklar ve çevre öğeleri.
- Hem beden hem ruh için etkileşim: bazı nesneler yalnızca bedenle, bazıları yalnızca ruhla, bazıları da ikisinin birlikte kullanılmasıyla çalışsın.
- Kültürel karşılıklar: kutsal ağaca bez bağlamak, ocağa saçı saçmak, balbal ya da kurgan önünde ayin gibi geleneklerden doğan etkileşimler. Kitaplarda ara.
- Mevcut nesnelerle (`SpiritSeal`, `RockPlug`, `ThornWall`, tuzaklar) ilişkisini ve hangilerinin genelleştirilebileceğini yaz.

### 5) Eşya çeşitliliği
- **Silahlar:** mevcut kılıç, balta ve mızrağın yanına yay ve kitaplardaki Türk silahlarından yenileri (ordu ve ordugâh cildine bak). Her silahın kendine özgü bir oynanış tarzı olsun. Sprite maliyeti yüksek olduğu için az ama farklı silah öner.
- **Zırhlar:** giyim ve süslenme cildine dayanan yeni zırhlar; her birinin oynanışa etkisi.
- **Takılar:** yeni takılar; mevcut ve yeni büyülerle uyumlu etkiler.
- **Sarf malzemeleri:** kımız dışında iyileşme ve güçlendirme eşyaları, atılabilir eşyalar; yemek kültürü cildine bak.
- **Hikâye ve anahtar eşyaları:** açıklamaları hikâyeyi parça parça anlatan eşyalar.
- **Silah ve zırh geliştirme:** demirci NPC ya da başka bir yolla; demircilik geleneğine dayalı.
- Her eşya için: adı, etkisi, nerede bulunduğu ya da hangi düşmandan düştüğü, açıklama metni ve kaynağı.

### 6) Büyüler ve kam yetenekleri
- `CLAUDE.md`'de Tin statı "büyü / kam yetenekleri — ileride" olarak duruyor. Bu sistemi tasarla.
- Bedenden ayrılmanın ötesinde, **şamanizme ve ruh inançlarına dayanan** yeni büyü ve yetenekler öner. Örnek yönler (kitaplarda doğrula ve genişlet): ata ruhlarını yardıma çağırma, koruyucu ruh (tös/töz) ile kalkan, kam davulu ile düşmanları sersemletme, ruhla uzaktaki nesneyi etkileme, düşmanın kutunu kendine çekip iyileşme, ana-hayvan (Asena) ile ortak saldırı.
- Her büyü için: etkisi, Tin bedeli, nasıl öğrenildiği (NPC, eşya, keşif, boss), dövüşteki ve bulmacadaki kullanımı, mevcut dövüş dengesine etkisi ve kaynağı.
- Kaç büyü yuvası olacağını ve büyülerin nasıl seçileceğini öner.

### 7) Gelecek içerik ve sürpriz yenilikler
- **Mini bosslar:** her bölgede en az bir tane; kitaplardaki yaratık ve ruhlardan.
- **Tüccar ve büyücü/kam NPC'leri:** kim oldukları, nerede durdukları, ne sattıkları ya da öğrettikleri; ticaret, kervan ve kamlık geleneklerine göre. Yaşlı Kam ve Umay Ana'yı da dahil et.
- **Bulmacalar:** bedenden ayrılmayı, büyüleri ve çevre etkileşimini kullanan, kitaplardaki inançlara dayalı bulmacalar.
- **Sürpriz mekanikler:** kut feda etme, şaman ayinleri, kurban ve adak gelenekleri, ata ruhlarıyla ilişki gibi eski Türk inançlarından doğan yeni sistemler. Kitapları tara; oyuna mekanik olarak dönüşebilecek inançları, ritüelleri ve gelenekleri listele. En güçlü 5-10 tanesini ayrıntılı tasarla.
- **Bayterek'in Dalları ve Tamu:** zincire nasıl ekleneceklerinin taslağı; düşmanları, mini bossları ve eşyaları dahil.

### 8) Öncelik sırası
Bütün önerileri uygulanma sırasına koy: önce oyuna en çok değer katan ve mevcut sistemlerle en kolay kurulanlar. Her biri için kabaca büyüklük ver (küçük, orta, büyük).

---

## Aşama 4 — uygula

`docs/dunya_plani.md` içindeki öncelik sırasını uygulama maddelerine çevir ve ilerleme dosyasına `DT-01`, `DT-02`... kimlikleriyle yaz. Sonra sırayla uygula.

- Her madde küçük ve tek başına test edilebilir olsun. Büyük işleri (yeni bölge, yeni boss) alt maddelere böl: harita iskeleti → düşmanlar → çevre ve etkileşim → sprite ve ses → test.
- Yeni sprite, karo, arka plan, simge ve sesleri `tools/` altındaki mevcut üretim araçlarıyla üret; CLAUDE.md'deki iskelet ve palet kurallarına uy.
- Haritayı değiştirdikten sonra `paint_level.gd`'yi çalıştır.
- Haritaları sonradan kolay değiştirmek için gerekirse bölgeleri oda sahnelerine böl; bunu yapacaksan önce tek bir bölgede dene, testler geçerse diğerlerine yay.
- Yeni her sistem için `tests/` altına test ekle.
- Her mitolojik unsur kaynakçaya girsin (kaynak kuralı).
- Bölge 4 ve 5, plan bunları içeriyorsa bu aşamanın parçasıdır.

