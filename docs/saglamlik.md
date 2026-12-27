# Sağlamlık raporu (OT-169)

Yapılan ve yapılmayan. Son güncelleme: 27.12.2026.

## 1. Kapanış çökmesi

| | |
|---|---|
| Ne oluyordu | Oyun kapanırken bazen çöküyordu. En sık Tamu'da: pencereli 35 kapanışın 10'unda, penceresizde %3–10 |
| Kayıt | Hiçbir denemede bozulmadı; kayıt çökmeden önce yazılmış oluyor |
| Nerede | Oyunun kendi kodunda değil, motorun kapanırken kendini toparlamasında. Arka plan yüklemesi, ses ve sahnenin kendisi tek tek elendi. Düşmansız ve Erlik'in arenası olmadan 80 kapanışta hiç görülmedi |
| Ne yapıldı | Kayıt ve ayarlar yazılınca oyun, motorun toparlanmasına girmeden kapanıyor (`ScreenFade.close_game`) |
| Sonuç | Pencereli 40 kapanışta çökme yok, 40'ında da kayıt yerinde |
| **Yapılmayan** | **Motorun içindeki kesin neden bulunmadı.** Çökme düzeltilmedi, o adımdan kaçınıldı |

Paketteki oyun gerçek pencereyle 12 kez açılıp kapatıldı: 12'si de temiz kapandı. 11'i bölüm içindeydi ve kaydını yazdı; birinde tuş menüye ulaşmadı, oyun menüden kapandı.

Kapanış 15 saniyeyi aşarsa bekçi kapatır, bozuk kayıt geçici dosyadan kurtarılır.

### Bölüm geçişinde donma

Tek kayıt testi yük altında koşarken bulundu; oyuncuda da olabilirdi.

| | |
|---|---|
| Ne oluyordu | Komşu bölüm arka planda yüklenirken motor kilitleniyor, eski yedek yol da aynı kilide takılıp oyunu donduruyordu |
| Neden | İçinden sahne yükleyen bir betik arka planda ilk kez derlenirken kilitlenme oluyor. Ana iş parçacığı aynı anda betik derlerse de oluyor |
| Sıklık | Kısa denemede 40 açılışın 4'ü; Tamu'ya kadar oynanan testte yaklaşık 20 koşunun 1–2'si |
| Ne yapıldı | Bu betikler açılışta bir kez derleniyor (`ScreenFade.WARM`, açılışa yaklaşık 1–2 saniye ekler); aynı anda tek bölüm yükleniyor |
| Yine de takılırsa | 10 saniye hiç ilerlemeyen yüklemede oyun kaydeder, kendini yeniden açar ve alp geçidin öbür yanından sürer |

## 2. Tek kayıtla baştan sona, üç son

`tests/test_tek_kayit.gd` tek bir kayıtla Yeni Oyun'dan başlar, bütün bölgelerin geçitlerini tuşlarla yürür, bossları formlarıyla geçer, tanıkları toplar ve üç sonu da görür. Kayıt yedi kez diskten okunup karşılaştırılır. **Başarılı.**

**Bu test neyi oynamaz:** Bölgelerin içini baştan sona yürümez, sıradan düşmanlarla dövüşmez. Bossların canını test düşürür. Yollar, bulmacalar ve boss savaşları ayrı testlerde ve yol ölçümünde oynanır. Yani "bir insan baştan sona oynadı" yerine geçmez.

## 3. Zorluk

Yollar aynı ölçüm oyuncusuyla üç zorlukta oynandı. Sayı, düşmanların bir yolda yitirttiği candır (iki deneme).

| Yol | Kolay | Orta | Zor |
|---|---|---|---|
| Sarı Albastı → Albastı (tek deneme) | 12 | 72 (yarıda) | 170 |
| Albastı → Yelbegen | 231 / 222 | 318 / 261 | 597 / 510 |
| Yelbegen → Tepegöz | 230 / 230 | 381 / 429 | 378 / 458 |
| Kara Kuş → Erlik | 148 / 240 | 245 / yarıda | 524 / 699 |

Erlik, saldırıların %80'inden kaçan bir oyuncuyla:

| | Kolay | Orta | Zor |
|---|---|---|---|
| Kazanma | 5 oyuncunun 5'i ilk denemede | 5'in 4'ü ilk, biri üçüncü denemede | 60 denemede 0 |
| Süre | 58–98 sn | 83–114 sn | yok |

- Zorluk istenen yönde artıyor. Yelbegen → Tepegöz yolunda Orta ile Zor birbirine yakın
- **Zor Erlik serttir:** bütün saldırıları okuyan oyuncu yaklaşık üçte bir kazanıyor, %80'i okuyan hiç kazanamadı. Bu, istenen "en zor savaş" olabilir; sayıları değiştirmedim
- İki Orta denemesi yarıda kaldı: ölçüm oyuncusu bir basamaktan düşüp dönemedi. Aynı yerleri öbür denemeler geçti
- **Yapılmayan:** Sıradan bossların zorluk tablosu ayrı ayrı oynanmadı. Domuz → Sarı Albastı ve Tepegöz → Kara Kuş yolları yalnızca Zor'da ölçüldü

## 4. Metin taraması

`tools/metin_dokumu.js` oyundaki bütün sözleri döker. 988 söz (yaklaşık 39.600 harf) baştan sona okundu.

- Elle yazılmış tuş adları kaldırıldı; oyuncu tuşu değiştirince söz de değişiyor
- Düşen eşyanın adındaki Türkçe büyük harf hatası düzeltildi ("Çıçeğı" → "Çiçeği")
- Tarkan'ın sözü ve mağaradaki duvar resmi, kılıcın kayada olmasına uyduruldu
- Yazım, tırnak ve eşya adları birleştirildi; `tests/test_metin.gd` bunları artık denetliyor
- **Yapılmayan:** Sözler bağlamında tek tek ekranda görülmedi, dökümden okundu. İngilizce daha yok

## Benim ölçemediğim

Sesleri duyamıyorum; seslerin yerinde çaldığını kodla denetliyorum, nasıl duyulduğunu değil.

## Kayıt yazılırken ölen oyun (OT-197, 2026-12-27)

- **Belirti:** `test_yukleme` yük altında bir kez kaldı. Kayıt yazan oyunu altı koldan, 120 kez rastgele anda öldürünce 26 kez kayıt gitti.
- **Neden:** Windows'ta dosya değiştirmek eskisini silip yenisini adlandırmaktır. Arada kesilince ya da dosya kilitliyken asıl kayıt silinmiş, yenisi yalnızca `.tmp` içinde kalıyordu. Sıradaki kayıt o `.tmp`'yi boşaltarak açıyor, tam o anda ölen oyunda hiç sağlam dosya kalmıyordu.
- **Çözüm:** Yazmadan önce yarım değişim onarılır, yenisi yazılıp okunarak denetlenir, eskisi `.yedek` olur, sonra yenisi yerine geçer. Her adımda en az bir sağlam dosya vardır. Aynı ölçümde 120'de 0.
- **Deneme:** `tests/test_yukleme.gd` yarım kalan her durumu elle kurar, ayrıca oyunu sekiz kez öldürür.
