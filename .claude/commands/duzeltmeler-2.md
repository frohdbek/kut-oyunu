---
description: Kullanıcının ikinci oyun testinden çıkan düzeltmeler (hatalar, Albastı ve Erlik'in üç formu, Yelbegen ve Kara Kuş, kırılabilir nesneler, kut-beden birliği); onay beklemeden, bitene kadar ilerle
argument-hint: [boş = kaldığın yerden devam; ya da madde kimliği, ör. "OD2-07"]
---

# Görev

Kullanıcı `/duzeltmeler` sonrası oyunu yeniden oynadı. Aşağıdaki düzeltme ve eklemeleri uygula.

Önce `CLAUDE.md`, `docs/kaynakca.md`, `docs/dunya_plani.md` ve `docs/duzeltmeler_ilerleme.md`'yi oku. Oradaki bütün kod, test, commit, üretim ve kaynak kurallarına uy.

## Çalışma biçimi: otonom

1. **Onay bekleme, soru sorma.** Karar gerektiğinde en makul seçeneği seç, gerekçesini `docs/duzeltmeler2_ilerleme.md` içindeki **Kararlar** bölümüne yaz, devam et. Bakılması gerekenleri **Kullanıcıya sorular** bölümüne ekle.
2. **İlerleme dosyası:** `docs/duzeltmeler2_ilerleme.md`. Yoksa oluştur: maddeleri `OD2-01`, `OD2-02`... kimlikleriyle onay kutulu liste olarak yaz; Kararlar, Kullanıcıya sorular, Ertelenenler bölümleri olsun. `$ARGUMENTS` boşsa ilk bitmemiş maddeden başla.
3. **Sıra:** A → B → C → D → E → F → G. Büyük maddeleri alt maddelere böl.
4. **Her maddeden sonra** ilgili ve etkilenen bölgelerin testlerini çalıştır, commit at (`[OD2-07] ...`). Üç denemede geçmezse geri al, Ertelenenler'e yaz, devam et. Her 3-4 maddede bir push.
5. **Kendin oyna gibi denetle:** Kullanıcı aynı hataları ikinci kez bildiriyor (duvardan geçme, yukarı çıkamama). Her düzeltmeyi yalnızca birim testiyle değil, harita döküm aracıyla (`tools/environment/level_map.gd`) ve gerçek hareket simülasyonuyla da doğrula.
6. Mitolojik her yeni unsur kaynakçaya girsin. Yeni çizim ve sesler `tools/` araçlarıyla üretilsin.
7. **Bitince:** `CLAUDE.md`'yi güncelle, push et, kısa bir özet ver.

---

## A. Hatalar (önce bunlar)

1. **Tüccar bedava satıyor:** Eşya satan tüccar (Bezirgan) eşyaları ücretsiz veriyor. Fiyat gerçekten Kut'tan düşsün; Kut yetmiyorsa satın alınamasın ve bu oyuncuya gösterilsin. Demircinin (Tarkan Usta) bedel alıp almadığını da aynı şekilde denetle. Testler bunu doğrulasın.
2. **Kurgan Yazısı'ndaki kapak taşının kuyusu:** Kapak taşı açılıp kuyudan mezar odasına düşen karakter geri çıkamıyor. Mezar odasından yüzeye dönüş yolu çalışsın: tasarımdaki içeriden açılan dromos kapısı gerçekten açılıp yüzeye çıkarıyor mu, denetle (OD-23'te kuyu ve zemin değişti, bu yol bozulmuş olabilir). Yoksa merdiven ya da basamak ekle. Mezar odasına inip yüzeye geri çıkmayı simüle eden bir test ekle.
3. **Duvardan geçme (genel çözüm):** Kullanıcı bunu üçüncü kez bildiriyor. Bütün `LevelExit`, bölge geçişi ve kapıları tek tek denetle: geçit görünür biçimde açık olmalı, karakter karo ya da kayanın içinden geçiyormuş gibi görünmemeli. Bunu da `tests/test_dunya.gd`'ye kalıcı denetim olarak ekle.
   - **Tepegöz'ün Mağarası çıkışı:** Duvar yerine sihirli kapı olsun (Albastı arenasının kuyusundaki gök renkli sis kapı gibi), zaferle açılsın.
   - **Bayterek'in Dalları girişi:** Girişin üstünde hâlâ duvar var; kaldır.
   - **Tamu girişi:** Geçit doğru ama çevresindeki karolar ve arka plan birbirine girmiş; düzelt.
4. **Ak Yazı'da at:**
   - At çağrılamıyor. Çağırma bütün bozkırlarda çalışsın.
   - At yolun yarısında düşüyor (bir boşluğa ya da çarpışma hatasına). Bul ve düzelt; atlı geçişi baştan sona simüle eden bir test ekle.
5. **Bayterek'in ilk dinlenme ağacı:** Görüntüsü bozuk ve kullanıcı istemiyor. Kaldır (kazık kalabilir). Kayıt dosyasında son ağacı bu olan oyuncu bir öncekinde dirilsin.
6. **Kara Orman'daki ilk okçu:** Okçunun durduğu basamağa zıplanabilsin. Yükseklik zıplama ölçüsünün altında olsun.
7. **Eşya düşme oranı hâlâ çok yüksek:** Neredeyse her düşmandan bir şey düşüyor. Kodu incele; oranın neden yüksek kaldığını bul (sarf ve malzeme düşüşleri, mini boss ödülleri, çarpanlar). Bütün düşüşleri en aza indir: silah, zırh, takı yaklaşık %1-2; sarf ve malzeme de nadir olsun. Bir düşmanı 50 kez öldürüp ortalamayı ölçen bir test ekle.

## B. Albastı (Bölge 1)

8. **Arena:** Albastı'nın arenası büyük olsun; üç formun saldırılarına yer açsın.
9. **Haritadaki hayaletler:** Oba haritasındaki hayalet düşmanlar da arenadaki klonlar gibi oyuncuya vurabilsin (yalnızca ruhla yok edilebilme kuralı aynı kalsın).
10. **Üç form:**
    - **Form 1:** Şimdiki gibi.
    - **Form 2:** Etraf yine kararır, hayaletler çıkar; ama saldırıları da değişsin (yeni ya da güçlenmiş saldırılar).
    - **Form 3:** Albastı'nın kendisi hayalete dönüşür. Kılıç işlemez. Ruh kutunu koparıp onu sersemletince eski formuna döner; ancak o zaman kılıçla vurulabilir. Bir süre sonra yeniden hayalete döner.
    - Formlar arası geçiş net olsun (kısa duruş, ses, görsel).
11. **Albastı'dan sonraki çıkış:** Zıplanan tahta basamaklar yerine gerçek bir basamak merdiveniyle yukarı çıkılsın.

## C. Kara Orman (Bölge 2)

12. **Ulu Arçura (mini boss):** Önündeki kapanı kaldır, boyutunu büyüt (çizimi ve vuruş alanlarıyla birlikte).
13. **Yelbegen'in ikinci forma geçişi:**
    - Kısa bir ara sahne: dev büyürken bağırır, bağırırken ekran sarsılır, çevredeki ağaçlar yıkılır.
    - Yara izleri çok daha belirgin olsun, kanı görünsün (çizime kanlı yaralar ekle).
    - Zorluk artsın: saldırı hızı, hasar, yeni ya da birleşik saldırılar.
14. **Kalkanlı Gölge:** Oyuncu takla atarak arkasına geçmeye çalışırsa kalkanıyla geri savursun, ekran sarssın. Üstünden zıplayarak geçmek yine çalışsın.

## D. Kurgan Yazısı'ndaki kapak taşı

15. **Taşı açmak için sonradan bulunan bir eşya:** Ortadaki kapak taşı yalnızca ruh düğümüyle açılmasın. Oyunun ilerleyen bir bölgesinde (Bayterek ya da Yer Ucu gibi) bulunan bir eşya gereksin; ruh bu eşyayı kullanarak taşı açsın. Eşyayı kaynaklara dayandır (ör. kam eşyası, tılsım), açıklamasında taşa gönderme olsun. Eşyası olmayan oyuncu taşla etkileşince bir ipucu sözü görsün. Böylece taşın altındaki ödüller geri dönüş ödülü olur.

## E. Çevre

16. **Kırılabilir nesneler:** Her bölgeye o bölgeye uygun kırılabilir nesneler ekle (Oba: kırık çadır sandıkları, çömlekler; Kara Orman: çürük kütükler, mantar kümeleri; Mağara: kemik yığınları, kazanlar; Bayterek: kuru dallar, kuş yuvaları; Tamu: kara çömlekler vb.; kaynağa dayandır). Kırılınca toz ve parçalar saçılsın. İçinden çok düşük olasılıkla kımız ya da az miktarda Kut çıksın. Dinlenince yerine gelsin.

## F. Bayterek'in Dalları (Bölge 4)

17. **Tüy atışı:** Kara Kuş, Tuğrul ve diğer kuşlar ok yerine tüylerini atsın. Tüyler çok hızlı gitsin; yalnızca kalkanla durdurulsun, takla ile kaçmak zor olsun. Tüy çizimi ve ıslık gibi bir uçuş sesi.
18. **Kara Kuş'un ikinci formu:** Daha ihtişamlı olsun: kısa geçiş anı, kanatların açılması, fırtına, gökte büyük gölge, yeni saldırılar, ışık ve renk değişimi.

## G. Tamu ve Erlik Han (Bölge 5)

19. **Örs Kurbağası (kurbağa gibi olan düşman):** Ölünce yere bir şey saçmasın. Vuruşları karakteri zehirlesin (süreli can kaybı, HUD'da görünür). Zehri önleyen ya da azaltan bir eşya ekle (takı ya da sarf; kaynağa dayalı, ör. bir şifa otu ya da muska) ve Tamu'ya ya da öncesine yerleştir.
20. **Erlik Han: oyunun en zor ve en uzun savaşı.** Yeni saldırılar ekle. Üç form:
    - **Form 1:** Normal savaş, yeni saldırılarla.
    - **Form 2:** Normal saldırılar Erlik'e işlemez. Ruh kutla etkileşip (kut koparma) Erlik'i sersemletince bir süre vurulabilir. Döngü birkaç kez tekrarlansın.
    - **Form 3 geçişi (ara sahne):** Erlik, alp'in kutu ile bedeni arasındaki bağı koparmak için kutu kendine doğru çeker. Bağ çok güçlü olduğu için kut, gerilip bırakılan bir lastik gibi geri fırlar ve alp'in içine döner. Bu anda alp'in yeni yeteneği açılır.
21. **Yeni yetenek: kut ile bedenin birliği**
    - **O** tuşuna basınca kut ile beden bir olur (gamepad için de bir tuş seç; Input Map ve CLAUDE.md kontrol tablosuna ekle). Tekrar basınca normale döner.
    - Mekanik olarak normal formla aynıdır; yalnızca görünüş değişir: alp'in çizimi kut haline döner (ruhun gök rengi, ışıltı, `character.gdshader` ile).
    - Bu moddayken **Q (ruhu ayırma) çalışmaz.**
    - Bu moddayken **Tin (mavi çubuk) sürekli azalır.** Tin bitince mod kendiliğinden kapanır.
    - **Erlik'in üçüncü formunda** normal saldırılar işlemez; yalnızca birlik modundayken vuruşlar etkilidir. Oyuncu Tin'ini yönetmek zorunda kalsın: modu açıp vur, kapatıp Tin topla. Tin'in dolma yolları (bedendeyken dolma, vuruşla dolma, sarf eşyaları) bu savaşta yeterli olsun, savaş uzun ama kazanılabilir olsun.
    - Yetenek kayda geçsin; Erlik savaşından sonra da kullanılabilir kalsın (`[YORUM]` olarak kaynakçaya ekle; kam sınavının sonu, kutun bedenle yeniden birleşmesi).
22. **Erlik savaşının dengesi:** Üç formun toplam süresi en uzun boss savaşı olsun. Her formun can eşiğini, Tin bedelini ve sersemletme sürelerini `PlayerStats` ve boss verisinde ayarlanabilir tut. Savaşın kazanılabilir olduğunu simüle eden bir test ekle.

---

## Bitince bana şunları ver
- Yapılanlar (kısa liste)
- Ertelenenler ve nedenleri
- Kararlar, özellikle: kapak taşını açan eşya, zehre karşı eşya, birlik modunun gamepad tuşu ve Tin dengesi
