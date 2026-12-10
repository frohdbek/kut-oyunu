---
description: KUT'u büyüt - derin hikâye, atla gezilen bozkır, ihtişamlı anlar (mevcut oyunun üstüne, aşama aşama)
argument-hint: [aşama: "hikaye", "bozkir", "at", "ihtisam", "bolge4", "bolge5", "npc", "sonlar" ya da boş = sıradaki]
---

# Görev

KUT'u daha **ihtişamlı** bir oyuna dönüştür. Hikâyeyi derinleştir ve oyuncunun **atıyla geniş bozkırlarda gezebileceği** bir dünya kur.

`$ARGUMENTS` doluysa yalnızca o aşamayı yap. Boşsa "Aşamalar" listesinde bitmemiş ilk aşamadan devam et.

## Değişmez kurallar

1. Önce `CLAUDE.md` ve `docs/kaynakca.md`'yi oku. Oradaki bütün kod, test, commit ve üretim kurallarına uy.
2. **Sıfırdan başlama.** Var olan sistemlerin üstüne kur: dövüş, bedenden ayrılma, heybe, zırhlar, takılar, ganimet, Boz At ve atlı vuruş.
3. **Her aşamada önce plan:** Ne ekleyeceğini, hangi dosyalara dokunacağını ve neyi değiştireceğini kısaca sun. **Onayımı almadan kodlamaya geçme.**
4. Mevcut bir adı, hikâye unsurunu ya da mekaniği değiştirmek gerekirse gerekçesini ayrıca yaz ve onay bekle.
5. Her mitolojik unsur `docs/kaynakca.md`'ye kaynağıyla girer ya da `[YORUM]` / `[UYDURMA]` olarak etiketlenir.
6. Her aşama sonunda: testler geçmeli, `CLAUDE.md` (ilgili bölüm + yol haritası) güncellenmeli, commit atılmalı.
7. **Tek oturumda tek aşama.** Bir aşama bitince bana "bitti, `/clear` ile yeni oturuma geçebilirsin" de.

---

## Aşamalar

### 1. hikaye — Hikâyenin omurgası
Aşağıdaki fikri kaynaklara göre değerlendir. Uyanını koru, uymayanı düzelt ya da değiştir. Sonucu `CLAUDE.md` §2'ye işle.

- **Kam sınavı:** Alp'in kutunun bedeninden kopması bir lanet değil; ruhların onu kam olarak seçmesi. Bedenden ayrılma mekaniği, farkında olmadan kamlığı öğrenmesi. Sibirya Türklerindeki kam olma sınavını İnan'ın *Tarihte ve Bugün Şamanizm* kitabından doğrula.
- **Asıl sır:** Bayterek'in kökünü Erlik değil, alp'in kendi boyunun hanı bozmuş. Han, savaş kazanmak için töreyi çiğnemiş (kutsal ağacı kesmiş ya da Erlik'le pazarlık etmiş). Erlik yalnızca bu fırsatı kullanmış.
- **Bosslar bozulmanın sonuçları:** Albastı (Umay zayıflayınca serbest kalan), Yelbegen (gök düzeninin çöküşü, ay yutma), Tepegöz (Dede Korkut'taki gibi insanın suçundan doğan), Kara Kuş (alp'in boyunu suçlu gören gök bekçisi), Erlik Han (saf kötü değil, eski düzenin bekçisi; Ögel'den kontrol et).
- **Asena'nın sırrı:** Boyun ata kurdu. Alp'i köke, yani ilk çıkılan yere götürüyor (Ergenekon motifi).
- **Anlatım:** Hikâye doğrudan anlatılmaz. Eşya açıklamaları, ata yankıları, kesik ağaçlar, balbal yazıları ve kısa NPC sözleriyle parça parça verilir. Her parçanın oyunda nerede durduğunu bir tabloyla listele.

### 2. bozkir — Atla gezilen geniş bozkır
- Bölgeleri birbirine bağlayan **uzun, savaşsız bozkır geçitleri** tasarla. Bunlar hem bölgeler arası yol hem de dinlenme anı olsun.
- **Ufukta hep görünen bir işaret:** Bayterek, bozkırın her yerinden arka planda görünsün. Oyuncu nereye gittiğini hep bilsin. İlerledikçe büyüsün.
- **Bozkırda yaşam:** at sürüleri, kuş sürüleri, rüzgârda dalgalanan otlar (mevcut `LivingWorld` ve rüzgâr sistemi), kurganlar, balbal dizileri, terk edilmiş obalar, ata yankıları.
- **Keşif ödülleri:** Yoldan sapınca bulunan gizli kurganlar, takılar, lore parçaları ve isteğe bağlı küçük karşılaşmalar.
- **Hava ve ışık:** Her geçidin kendi `AtmosphereData`'sı. Gün batımı, sis ya da yıldızlı gece gibi bir ruh hali; mevcut ışık sistemiyle uyumlu olmalı.
- **"Kazıklar arası atlı yolculuk"** önerini bu aşamaya bağla: at bağlama kazıkları bozkırda hızlı yolculuk noktası olsun. Kutsal ağaçlarla ilişkisini öner.

### 3. at — Binişi derinleştir
- Dört nala koşma, zıplama, yokuş ve inişte hız hissi.
- Atın kendi stamina'sı, ıslıkla ya da başka bir yöntemle çağırma (Türk at kültürü bölümlerine bak).
- Kamera: at hızlanınca ileriye bakış mesafesi artsın, bozkır genişliği hissedilsin.
- Atın sesleri (nal, kişneme, soluk) mevcut ses üretim araçlarıyla.
- Atlı vuruş zaten var; savaş bölgelerinde atın ne olacağını mevcut tasarıma göre koru.

### 4. ihtisam — Büyük anlar
- **Boss girişleri:** Her boss için kısa, oyun içi bir giriş anı. Kamera çekilir, boss'un adı Göktürk harfleri ve Türkçe olarak ekrana gelir.
- **Ölçek:** Uzak arka planlarda dev silüetler (uyuyan devler, Bayterek'in kökleri, gökteki Kara Kuş'un gölgesi).
- **Müzik:** Bozkırda sakin kopuz, bölgeye yaklaşınca katman eklenen dinamik müzik, boss'ta tam orkestra yerine davul ve hömey. Mevcut `rage_music` katman sistemini genişlet.
- **Geçiş anları:** Yeni bir bölgeye ilk girişte kısa bir manzara anı ve bölge adı.
- **Efekt düzeyi:** Yeni efektlerin hepsi mevcut Düşük/Orta/Yüksek ayarına uymalı.

### 5. bolge4 — Bayterek'in Dalları (Kara Kuş)
Hazır olan tasarımı bana yeniden özetle, hikâye omurgasıyla (Aşama 1) uyumlu hale getir, onayımla kur.

### 6. bolge5 — Tamu (Erlik Han)
Final bölgesi. Hikâyenin bütün parçaları burada birleşsin. Erlik ile ilgili tasarım, Aşama 1'deki "saf kötü değil" fikrine uysun.

### 7. npc — Yaşayan karakterler
- Yaşlı Kam, Umay Ana, Asena ve en az iki yeni NPC.
- Her NPC'nin dünyada farklı yerlerde karşılaşılan kısa bir görev zinciri olsun; bitişi hikâyenin bir parçasını açsın.
- Diyaloglar kısa ve gizemli kalsın.

### 8. sonlar — Üç son
Final kararı Bayterek'in kökünde, ruh mekaniğiyle verilsin:
1. **Alp:** Erlik'i yen, kökü temizle. Ölülerin ruhları yolunu bulamaz; sorun ertelenmiştir.
2. **Kam:** Bedenine dönme, katmanlar arasında köprü ol. Gerçek son; belirli NPC görevleri ve gizli parçalar gerektirsin.
3. **Han:** Erlik'in yerine geç, Tamu'nun hükümdarı ol. Karanlık son.

Her sonun şartlarını, kısa kapanış sahnesini ve New Game+ ile ilişkisini öner.

---

## Her aşamanın sonunda bana şunları ver
- Ne eklendi (kısa liste)
- Hangi testler eklendi ve geçti mi
- Açık sorular (karar vermem gerekenler)
