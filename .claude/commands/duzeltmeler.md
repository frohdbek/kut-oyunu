---
description: Kullanıcının oyun testinden çıkan düzeltme ve eklemeler (hatalar, denge, at, bölgeler, bosslar, harita); onay beklemeden, bitene kadar ilerle
argument-hint: [boş = kaldığın yerden devam; ya da madde kimliği, ör. "OD-07"]
---

# Görev

Kullanıcı oyunu baştan sona oynadı ve aşağıdaki düzeltme ve eklemeleri istiyor. Hepsini uygula.

Önce `CLAUDE.md`, `docs/kaynakca.md`, `docs/dunya_plani.md` ve `docs/dunya_ilerleme.md`'yi oku. Oradaki bütün kod, test, commit, üretim ve kaynak kurallarına uy.

## Çalışma biçimi: otonom

`/dunya-tasarimi` ile aynı düzen:

1. **Onay bekleme, soru sorma.** Karar gerektiğinde en makul seçeneği seç, gerekçesini `docs/duzeltmeler_ilerleme.md` içindeki **Kararlar** bölümüne yaz, devam et. Kullanıcının bakması gerekenleri **Kullanıcıya sorular** bölümüne ekle.
2. **İlerleme dosyası:** `docs/duzeltmeler_ilerleme.md`. Yoksa oluştur: aşağıdaki maddeleri `OD-01`, `OD-02`... kimlikleriyle onay kutulu liste olarak yaz; Kararlar, Kullanıcıya sorular ve Ertelenenler bölümleri olsun. `$ARGUMENTS` boşsa ilk bitmemiş maddeden başla.
3. **Sıra:** Önce A (hatalar), sonra B (denge), sonra C, D, E, F. Büyük maddeleri alt maddelere böl.
4. **Her maddeden sonra** ilgili ve etkilenen bölgelerin testlerini çalıştır, commit at (`[OD-07] ...`). Üç denemede geçmezse değişikliği geri al, Ertelenenler'e yaz, devam et. Her 3-4 maddede bir push.
5. Belirsiz bir maddede önce oyundaki ilgili yeri bul (harita döküm aracı `tools/environment/level_map.gd`), en olası yorumu uygula ve yorumunu Kararlar'a yaz.
6. Mitolojik her yeni unsur kaynakçaya girsin. Yeni çizim ve sesler `tools/` araçlarıyla üretilsin.
7. **Bitince:** `CLAUDE.md`'yi güncelle, push et, kısa bir özet ver.

---

## A. Hatalar (önce bunlar)

1. **Albastı → Kara Orman geçişi:** Şu an duvarın içinden geçiliyor. Yerine yukarı çıkan bir merdiven yap; en tepede bir geçitle Kara Orman'a girilsin. Albastı savaşı sürerken merdivenin girişi sihirli bir kapıyla (ruh perdesi ya da mühür görünümünde) kapansın, zaferle açılsın.
2. **Ak Yazı → Bayterek'in Dalları geçişi:** Burada da duvarın içinden geçiliyor. Görünür, mantıklı bir geçide çevir.
3. **Yelbegen'in ortası:** Oyuncu Yelbegen'in tam ortasındayken vuruşlar işlemiyor. Vuruş alanını (hurtbox) düzelt.
4. **Tepegöz'ün ortası:** Aynı sorun Tepegöz'de de var. Düzelt. Göz kuralı korunsun; ama ortadayken vuruşun neden işlemediği oyuncuya belli olsun ya da işlesin. Hangisini seçtiğini Kararlar'a yaz.
5. **Kara Orman'daki kurtlar ve kapanlar:** Yukarıda üç kurdun yan yana durduğu yerde kapanlar doğrudan kurtları yakalıyor. Oradaki kapanları kaldır.
6. **Kara Orman girişi:**
   - Girişin üstündeki duvar açık olsun.
   - İki sallanan kütük yan yana durmasın; aralarını aç ya da birini başka yere taşı.

## B. Denge

7. **Balta:** Çok güçlü. Hasarını ve/veya hızını düşür; kalkan yarma ve sersemletme gücünü gözden geçir. Kılıçla kıyasla, gerekçeyi yaz.
8. **Eşya düşme oranı:** Silah, zırh ve takı düşme olasılığı yaklaşık **%2** olsun (şu an yaklaşık 1/10). Sarf ve malzeme düşüşlerini ayrıca değerlendir.
9. **Silahların yeri:**
   - Balta Kara Orman'da bulunsun (Oba'daki kazıklı tepeden taşı).
   - Mızrak ancak 3. ya da 4. haritada elde edilsin. Daha önceki bölgelerdeki düşmanlardan düşmesin.
10. **Tepegöz'ün Mağarası'nın düşmanları:** Hâlâ Oba'dakilerle aynı. Bölgeye özgü düşmanlarla değiştir (`dunya_plani.md` B.1'e bak), kaynağa dayandır.
11. **Tamu'nun düşmanları:** Tamu'ya özgü olsun; ertelenen Örs Kurbağası, Kordoy, Aldaçı ve mini bosslar Yutpa ile Temir Kan'ı yap. Ödünç çizimleri kendi çizimleriyle değiştir.

## C. Bosslar

12. **Albastı'nın hayaletleri (gölge klonları):** Oyuncuya vurabilsinler ama yalnızca ruhla yok edilebilsinler; kılıç ve diğer silahlar içlerinden geçsin. Bunu oyuncuya görsel olarak belli et. (Oba'daki Üzüt gibi başka bir "hayalet" kastediliyorsa ikisini karşılaştır, yorumunu Kararlar'a yaz.)
13. **Boss giriş sahneleri:** Her boss savaşının kısa bir giriş sahnesi olsun (kamera, boss'un adı Göktürk harfleri ve Türkçe). Oyuncu istediği an tek tuşla geçebilsin. Bir kez görülen sahne kayda geçsin, tekrar denemelerde kısa sürsün ya da gösterilmesin.
14. **Yelbegen faz 2:** Canı yarıya inince:
    - Canı tamamen dolsun ve en büyük canı iki katına çıksın.
    - Arena kararmasın (ay yutma karanlığını kaldır).
    - Boyu büyüsün, gövdesinde yara çizgileri olsun, rengi değişsin.
    - Saldırıları değişsin: yeni ya da güçlenmiş saldırılar.
15. **Tepegöz haritasındaki mini boss (Aşçıbaşı, kaynar çorba döken):** Yeni saldırılar ekle.
16. **Erlik Han savaşı:** Savaş başlayınca arena alevlerle aydınlansın (ocak ve mangallar tutuşsun, ışık sistemiyle).

## D. At ve bozkır

17. **Atı çağırma:** Bozkırlarda (yalnızca at bölgelerinde, `HorseZone`) at bulunmuşsa bir tuşla çağrılsın; at koşarak gelsin. Başka yerlerde çağrılamasın. Tuşu Input Map'e ve kontrol tablosuna ekle. Çağırma biçimini kaynakta ara (ıslık vb.).
18. **At sesleri:** nal sesi (yürüyüş, dörtnal; zemine göre), kişneme, soluk, çağırma sesi.
19. **Bozkır müziği:** Bozkırlarda sakin bir müzik çalsın (kopuz ağırlıklı), bölgelerdeki sessizliğe yakın ortamdan ayrı.
20. **Kurgan Yazısı'ndaki atlar:** Çevredeki yılkı sayısını azalt; bunun yerine arka planda koşan bir at sürüsü sahnesi ekle (paralaks katmanında, oynanışı etkilemeden).
21. **Kurgan Yazısı'nın doğu ucundaki kapı:** "Bu taraftan açılmıyor" yazan düz ahşap kapı anlamsız. Yerine daha anlamlı ve kaynağa dayalı bir engel koy (ör. yıkılmış balbal ve taş yığını, kökle sarılmış geçit, ormandan devrilmiş ağaç). Tek yönlü işlevi korunsun: ormandan açılsın/kaldırılsın.
22. **Kurgan Yazısı'nın ortasındaki aşağıdaki kapı:** Ne işe yaradığını sorgula ve gerekirse anlamlı hale getir. Açılmasa bile etkileşim olsun (E ile bakınca kısa bir söz ya da lore).
23. **Kurgan Yazısı'nın ortasındaki kaya:** Kaldır. Bu kaya gizli kurganın ruhla açılan kapak taşıysa (`RockPlug`) kaldırma; Kullanıcıya sorular'a yaz.

## E. Bölgeler ve çevre

24. **Kara Kuş'tan sonra Yer Ucu'na yol:** Kara Kuş yenilince sağa doğru gidilen yol düzgün bir geçit gibi görünsün; görünür bir yol ekle.
25. **Bayterek'in Dalları'nın basamak ve zeminleri:** Çevredeki gibi beyaz taş ya da ak kayın kabuğu görünümünde olsun; şu anki uyumsuz karoları değiştir.
26. **Tamu'da ruh ışığı:** Tamu'ya girince alp'in ruhu çevresine ışık saçsın. Peri Yüzüğü takılıyken bu ışık olmasın (oyuncunun tercihi). Işık sistemiyle ve efekt düzeyiyle uyumlu olsun.

## F. Yeni sistemler

27. **Düşme hasarı:** Belirli bir yükseklikten düşünce hasar alınsın, çok yüksekten ölünsün. Sayılar `PlayerStats`'ta. Mevcut haritalarda istemeden düşme hasarı veren yerleri (kuyular, inişler) denetle ve gerekirse düzelt. Attan düşmeyle ilişkisini belirle.
28. **Harita sistemi:**
    - Oyun içi harita ekranı: bölgeler, gidilen yerler, kutsal ağaçlar, kazıklar, oyuncunun yeri. Keşfedilmeyen yerler kapalı.
    - Kazık Yolu (hızlı yolculuk) bu haritadan seçilsin: oyuncu haritaya bakıp gideceği kazığa karar versin.
    - Arayüz mevcut keçe ve koçboynuzu temasına uysun; klavye ve gamepad ile gezilebilsin.

---

## Bitince bana şunları ver
- Yapılanlar (kısa liste)
- Ertelenenler ve nedenleri
- Kararlar, özellikle yorumladığın belirsiz maddeler (Albastı'nın hayaletleri, ortadaki kaya, kapılar)
