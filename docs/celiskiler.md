# KUT: Çelişki raporu

Tarih: 2026-12-18. Denetlenen sürüm: v0.2.0 (`782738f`). Bu aşamada hiçbir şey düzeltilmedi; yalnızca `tools/qa/` araçları eklendi.

## Test sonuçları

| | Sayı |
|---|---|
| Çalıştırılan test | 61 |
| Geçen | 61 |
| Kalan | 0 |
| Betik hatası | 0 |
| Geçip kapanışta çöken (kod 139) | 7 |

Ayrıntı: `qa/testler.txt`.

## Özet

Toplam 62 bulgu: 55 kesin, 7 şüpheli.

| Kategori | Kritik | Yüksek | Orta | Düşük | Toplam |
|---|---|---|---|---|---|
| Belge ↔ Proje | 0 | 0 | 2 | 7 | 9 |
| Dünya ve coğrafya | 0 | 0 | 3 | 3 | 6 |
| Hikâye, metin ve ad | 0 | 2 | 3 | 5 | 10 |
| Oynanış ve denge | 0 | 2 | 3 | 5 | 10 |
| Ses | 0 | 0 | 1 | 1 | 2 |
| Görsel | 0 | 4 | 10 | 6 | 20 |
| Teknik | 0 | 0 | 0 | 5 | 5 |
| **Toplam** | **0** | **8** | **22** | **32** | **62** |

Oyunu bitirmeyi engelleyen (Kritik) bir çelişki bulunmadı.

## Sorun çıkmayan denetimler

- **Geçitler:** Sekiz `LevelExit` çiftinin hepsi karşılıklı ve yönleri tutarlı.
- **Tuşlar:** Input Map, CLAUDE.md tablosu ve `UI` ipucu adları aynı.
- **Sesler:** Eksik ya da kullanılmayan ses dosyası yok, `PEAKS` tabloları dosyalarla eşleşiyor.
- **Kaynaklar:** Kırık yol ya da uid yok. Normal map'ler tam ve güncel.
- **Göktürk yazısı:** Boss adları ve duvar yazıları doğru harflerle, sağdan sola.
- **Ölçüler:** Alp 48–49 px; boss kareleri CLAUDE.md'deki ölçülerde.
- **Paket:** `tools/export_check.gd` projede ve pakette aynı sonucu verdi; tek fark, pakete bilerek konmayan `test_level.tscn`. Pakette `.mcp.json` yok.

## Pilot yürüyüşü

`tools/qa/yuruyus.gd` her bölümü tuşlarla iki yönde yürüdü (düşmanlar kaldırıldı, kapılar kapalı kaldı). Pilot yalnızca ileri yürüyüp zıplar; basamaklı kuyu, kol ya da düğüm çözmez. Takılınca birkaç karo öteye konup sürdürüldü. Dökümü `qa/yuruyus.txt`.

| Bölüm | Doğuya | Batıya |
|---|---|---|
| Kurgan Yazısı | Takılmadan | (217, 25) dromosun kapısı, içeriden açılır |
| Ak Yazı, Yer Ucu | Takılmadan | Takılmadan |
| Oba | (14, 34) kısayol kapısı; (30, 38) ve (171, 29) basamaklı kuyular; (124, 71) ölümcül çukur; (130, 38) kırılan duvar | (162, 25) basamaklı kuyu |
| Kara Orman | (74, 20) ve (102, 22) tuzaklarda öldü; (140, 23) kısayol kapısı; (181, 20) dikenli duvar; (233, 20) haritanın ucu | (234, 22), (185, 20), (156, 27), (112, 27) aynı engeller ve kuyular; (79, 20) ve (35, 24) tuzaklar |
| Tepegöz'ün Mağarası | (186, 45) basamaklı kuyu; (190, 53) haritanın ucu: pilotun hedefi çıkışın ötesindeydi | Takılmadan |
| Bayterek | (65, 120) gövdenin doğu duvarı | (70, 120) gövdenin dışı; (34, 82) gövde duvarı |
| Tamu | (69, 14) kuyu | Takılmadan |

Durduğu yerlerin hepsi haritada bilinen bir engele denk geliyor; çıkışsız bir yer bulunmadı. Kuyular ve bulmacalar bu yürüyüşle değil, kendi testleriyle doğrulanıyor.

## Denetim çıktıları

`qa/` klasörü git'e girmez; araçlar yeniden çalıştırılınca oluşur.

| Dosya | İçerik | Araç |
|---|---|---|
| `qa/metinler.md` | Oyuncunun gördüğü metinler; "Kod" bölümüne birkaç kod adı da karıştı | `metinler.js` |
| `qa/veri_tablosu.md` | Düşman ve silah saldırısı tabloları (`data/*.tres`) | `veri_tablosu.js` |
| `qa/denge.txt` | Bayraklar, ödüller, bölge başına Kut, seviye bedelleri | `bayraklar.js` |
| `qa/dunya.txt` | Bölüm, geçit ve nesne dökümü | `rapor_dunya.js` |
| `qa/ekran/`, `qa/kontak/` | Bölüm, boss ve arayüz kareleri | `screenshot_tour.gd`, `kontak.gd` |

### Bölge başına Kut

| Oba | Kurgan Yazısı | Kara Orman | Mağara | Bayterek | Tamu |
|---|---|---|---|---|---|
| 1975 | 95 | 2430 | 2810 | 2940 | 6950 (4000'i Erlik) |

Her düşman bir kez öldürülürse. Seviye bedeli 80 Kut'tan başlar, her seviyede %30 artar (5. seviye 297, 10. seviye 1103, 14. seviye 3150).

## Yüksek

### CL-01 Tin kutsal ağaçta yükseltilemiyor
- Kategori: Oynanış ve denge
- Önem: Yüksek
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `CLAUDE.md:161`; `scripts/autoload/game_manager.gd:19` (`ATTRIBUTES = [VITALITY, STRENGTH, ENDURANCE]`); `qa/ekran/arayuz/09_dinlenme.png`
- Çelişki: Belge dört özellik sayıyor (Can, Güç, Dayanıklılık, Tin); oyunda üçü var. Tin yalnızca ata tılsımlarıyla artıyor, oysa ruh, büyü ve birlik Tin'e dayanıyor.
- Önerilen düzeltme: Ağaca dördüncü özellik olarak Tin eklensin ya da belgeden çıkarılsın.

### CL-02 Heybe dolunca Takılar ve Eşyalar sekmesi ekrandan taşıyor
- Kategori: Görsel
- Önem: Yüksek
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `tools/qa/heybe_tasma.gd` ölçümü (ekran 0–270): Takılar 9 eşyayla y 0–329, Eşyalar doluyken 0–469; `qa/ekran/arayuz/05b_heybe_dolu_2.png`, `05b_heybe_dolu_3.png`
- Çelişki: Oyunda 9 takı ve bu kadar eşya toplanabiliyor; panel kaydırmıyor, alttaki satırlar ve tuş ipucu görünmüyor.
- Önerilen düzeltme: Eşya listesi sabit yükseklikte kaydırılan bir kutuya alınsın.

### CL-03 Birlik yeteneğinin ipucu boss adının altında kalıyor
- Kategori: Görsel
- Önem: Yüksek
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/boss_erlik/form3_02_Attack_erlik_1.png`; `scenes/ui/hud.tscn`: `SubtitleLabel` (y -46…-14) ile `BossPanel` (y -36…) aynı yerde
- Çelişki: Yeni yeteneği öğreten tek söz ("Kutun bedeninle bir oldu. O: birleş…") "Erlik Han" yazısı ve can barıyla üst üste biniyor. Erlik'in son formu bu söz okunmadan anlaşılmıyor.
- Önerilen düzeltme: Boss barı açıkken altyazı barın üstüne kaysın.

### CL-04 Demir Asa alınınca başlık ve açıklama boş çıkıyor
- Kategori: Hikâye, metin ve ad
- Önem: Yüksek
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `scenes/levels/yer_ucu/yer_ucu.tscn:151` (`title` ve `description` verilmemiş); `scenes/objects/pickup.gd:5-6, 42-43` boş metni doğrudan gösteriyor
- Çelişki: Gizli kurganın taşını açan anahtar eşyanın adı bulunduğu anda görünmüyor. Öbür bütün `GoodsPickup` düğümlerinin başlığı var; eksik olan yalnızca bu.
- Önerilen düzeltme: `GoodsPickup`, başlık boşsa `goods.display_name` göstersin ve bu düğüme açıklama yazılsın.

### CL-05 Balbal taşı, hanın ne verdiğini ilk bölgede söylüyor
- Kategori: Hikâye, metin ve ad
- Önem: Yüksek
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `data/items/balbal_tasi.tres:11` ("Kökü verdim, kutu verdim…"); Oba'da Balbal Beyi'nin ödülü; `CLAUDE.md:33`
- Çelişki: Öğrenme sırasına göre Oba'da oyuncu bunu bir lanet sanmalı, hanın ne verdiği Tamu'da açılmalı. Taş sırrı Bölge 1'de söylüyor.
- Önerilen düzeltme: Satır silik ve eksik bırakılsın, tam hâli Tamu'da okunsun.

### CL-06 Dağ eteği şafak değil, gece
- Kategori: Görsel
- Önem: Yüksek
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `CLAUDE.md:186` ("dağ eteği şafak"); `qa/ekran/magara/002_28_24.png`; `scenes/levels/atmosphere/dag.tres` (koyu mavi pus), `tepegoz_magarasi.tscn:63` (mavi ay ışığı)
- Çelişki: Belge yolculuğun geceden güne gittiğini söylüyor; mağaranın yüzeyinde ay, yıldızlar ve lacivert gök var. Oba'dan daha karanlık.
- Önerilen düzeltme: Dağ eteğine şafak göğü ve hava değerleri verilsin.

### CL-07 Bayterek'te güneş koyu bir disk
- Kategori: Görsel
- Önem: Yüksek
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/bayterek/000_giris.png`; aynı görüntü Kara Kuş'un bütün karelerinde (`qa/ekran/boss_kara_kus/`)
- Çelişki: Bölge öğle vakti ve ışık huzmeleri tepeden iniyor, ama ışığın kaynağı gri mavi, karanlık bir daire. Ak Yazı'nın kurgan üstünde de aynı disk var (`qa/ekran/ak_yazi/012_228_20.png`).
- Önerilen düzeltme: Disk huzmeden parlak çizilsin; arka planın güneşi hava katmanıyla çakışıyor mu bakılsın.

### CL-08 Dünyadaki tuş yazıları klavyeye sabit
- Kategori: Oynanış ve denge
- Önem: Yüksek
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `scenes/objects/*.tscn` ve `.gd` ("E: Al", "E: Dinlen", "E: Bin"…), `offering.gd:10`, `bezirgan.gd:17`, `tarkan.gd:17`, Oba'daki Hint1–4; `qa/ekran/oba/001_8_23.png`
- Çelişki: Menüler `UI.hint` ile cihaza uyuyor (`erlik_shift.gd:68` de öyle), dünya ve öğretici yazıları uymuyor. Gamepad ile oynayana klavye tuşu gösteriliyor.
- Önerilen düzeltme: Bütün istemler eylem adından `UI` üzerinden üretilsin.

## Orta

### CL-09 Bezirgan'ın dükkân paneli alttan taşıyor
- Kategori: Görsel
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `tools/qa/heybe_tasma.gd` ölçümü: y 0–281, ekran 270; `qa/ekran/arayuz/10_bezirgan.png`
- Çelişki: Panel ekrandan yüksek; açıklamanın son satırı kesiliyor.
- Önerilen düzeltme: Satır aralığı ya da açıklama kutusu küçültülsün.

### CL-10 Heybe satırlarında ad, rozet ve sayı üst üste biniyor
- Kategori: Görsel
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/arayuz/05_heybe_1_3.png` (Kürk yakalı kaftan), `05_heybe_3.png` (Dağ çiçeği merhemi 3/3); "Geyik Boynuzu Tok…" kesiliyor
- Çelişki: Uzun adlar rozetin ve sayının yerini hesaba katmıyor.
- Önerilen düzeltme: Ad alanı sağdaki rozetin genişliği kadar daraltılsın.

### CL-11 Haritada Oba–Kara Orman yolu bütün Kurgan Yazısı'nın altından geçiyor
- Kategori: Dünya ve coğrafya
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `scenes/ui/map_canvas.gd:17, 131-135` (`ROAD_DIP`); `qa/ekran/arayuz/06_harita_0.png`
- Çelişki: Oyunda Albastı'nın merdiveni bir geçitle doğrudan ormana çıkıyor; haritada 380 karoluk bozkırın altında tünel var gibi.
- Önerilen düzeltme: İki uca kısa ok ya da eş simge konsun, uzun çizgi çizilmesin.

### CL-12 Yuvanın doğu kapısı, ağacın tepesinden yere açılıyor
- Kategori: Dünya ve coğrafya
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `bayterek_dallari.tscn` `ExitToYerUcu` (tepedeki dalın ucu) → Yer Ucu'nun zemini; `qa/ekran/arayuz/06_harita_4.png` (tepeden yere uzun çizgi); `CLAUDE.md:239` ("kuş alp'i kökün yanına bırakır"); `yer_ucu.tscn:132`
- Çelişki: Asena "Kuş seni kökün yanına bıraktı" diyor, ama kuş taşımıyor; alp yürüyerek geçiyor. Yer Ucu'ndan batıya yürüyen de ağacın tepesine çıkıyor.
- Önerilen düzeltme: Geçişe kısa bir kuş uçuşu sahnesi eklensin; dönüş yolu da buna göre anlatılsın.

### CL-13 Ufuktaki Bayterek Yer Ucu'nda geride kalmıyor
- Kategori: Dünya ve coğrafya
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `CLAUDE.md:239`; `scenes/levels/landmark.gd` (`east_from 0.8`, `east_to 0.64`); `qa/ekran/yer_ucu/` içindeki bütün yüzey kareleri
- Çelişki: Ağacın kökü batıda, alp doğuya yürüyor. Ağaç ekranda hep alp'in sağında, yani önünde.
- Önerilen düzeltme: `Landmark` için yön ayarı eklensin; Yer Ucu'nda ağaç solda dursun.

### CL-14 Uzaktaki Bayterek'in gövdesi görünmüyor, tepesi havada duruyor
- Kategori: Görsel
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/kurgan/016_288_19.png`, `qa/ekran/magara/002_28_24.png`
- Çelişki: Kurgan Yazısı'nda ve dağ eteğinde yalnızca yaprak kümesi seçiliyor; ağaç değil, gökte asılı bir çalı gibi. Belge onun "her yerden görünen işaret" olduğunu söylüyor.
- Önerilen düzeltme: Gövdenin rengi bölgenin pusundan ayrılsın.

### CL-15 Asena "kökler kapıyı tutuyor" diyor, kapı açık
- Kategori: Hikâye, metin ve ad
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `scenes/levels/yazi/ak_yazi.tscn:181` ile `:192` ("insan geçecek kadar aralık kalmış… Kamlar göğe bu kapıdan…")
- Çelişki: İlk söz kapının kapalı, yolun dallardan olduğunu söylüyor. Aynı yerdeki yankı ve oyun kapıdan girildiğini gösteriyor.
- Önerilen düzeltme: Asena'nın sözü açık kapıya göre yazılsın.

### CL-16 "Atlı geçer, yaya kalır" denilen hendekten yaya da geçiliyor
- Kategori: Hikâye, metin ve ad
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `ak_yazi.tscn:153`; `CLAUDE.md:237` ("yalnızca dörtnalda atlanır"); `qa/yuruyus.txt`: pilot Ak Yazı'yı iki yönde de yaya ve takılmadan geçti
- Çelişki: Hendeğe sonradan konan basamak yayayı da geçiriyor; söz ve belge eski hâli anlatıyor.
- Önerilen düzeltme: Söz ve belge basamağa göre düzeltilsin.

### CL-17 Beşinci katın ağacında Asena konuşmuyor
- Kategori: Hikâye, metin ve ad
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `bayterek_dallari.tscn` `TreeFifth`: `guide_lines` yok; öbür bütün ağaçlarda var
- Çelişki: Asena her ağaçta belirir ve söz söyler; burada beliriyor ama susuyor. Üstelik belgedeki öğrenme sırasında "suçun boyda olduğu" bu bölgede açılmalı.
- Önerilen düzeltme: Bu ağaca iki üç söz yazılsın.

### CL-18 "Burada ağaç yok" sözü ağacın altında söyleniyor
- Kategori: Görsel
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `scenes/levels/tamu/tamu.tscn:104`; `qa/ekran/tamu/001_8_12.png`; `CLAUDE.md:227` ("`Ocak`, kutsal ağaç yerine"); `scenes/ui/rest_menu.tscn` ("Kutsal Ağaç"), `map_screen.gd:158`
- Çelişki: Tamu'nun dinlenme yeri bez bağlı bir ağaç olarak çiziliyor; menüsü ve haritası da "Kutsal Ağaç" diyor. Ocak nesnesi `dunya_ilerleme.md:112`'de ertelenmiş.
- Önerilen düzeltme: Ocak çizimi yapılsın; menü ve harita adı nesneden alsın.

### CL-19 Kıl köprü ağır geçeni düşürmüyor
- Kategori: Oynanış ve denge
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `tamu.tscn:104` ("Kıl köprüden ağır geçen düşer. Hafif ol."); `ArmorData.weight` yalnızca taklada kullanılıyor (`player.gd:273, 540`); `dunya_ilerleme.md:112`
- Çelişki: Asena bir kural öğretiyor, oyunda böyle bir kural yok.
- Önerilen düzeltme: Ağır zırhta köprü kopsun ya da söz değişsin.

### CL-20 Kara Kuş ve Erlik'in kendi müziği yok
- Kategori: Ses
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `kara_kus_arena.tscn:12-13` (yelbegen.wav), `erlik_arena.tscn:12-13` (albasti.wav)
- Çelişki: Her boss'un müziği var gibi görünüyor, ama final boss'u ilk boss'un müziğiyle oynanıyor.
- Önerilen düzeltme: İki boss için `tools/audio/music.gd` ile müzik üretilsin.

### CL-21 Kara Kuş saldırıya hazırlanırken ekranın dışında
- Kategori: Görsel
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/boss_kara_kus/form1_00_Chase_kara_kus_dive.png`, `form1_05…`, `form2_05…`; `kara_kus.gd:13` (`hover_height 84`)
- Çelişki: Dalış uyarısı çakarken kuşun başı ve kanatları ekranın üstünde, bir kısmı can barının ardında. Belgeye göre hazırlık her zaman okunmalı.
- Önerilen düzeltme: Arenada kamera yukarı alınsın ya da kuş alçaktan süzülsün.

### CL-22 Kara Kuş dibe inince dalın içine giriyor
- Kategori: Görsel
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/boss_kara_kus/form1_01_Chase_kara_kus_wing.png`, `form1_03…`, `form1_06…`
- Çelişki: Kanat savurmasında gövdenin yarısı ak kabuğun önünde, ayakları zemin çizgisinin yaklaşık 40 px altında.
- Önerilen düzeltme: Dalış dibi hedefin değil arenanın zeminine bağlansın.

### CL-23 Erlik'in yere inen kılıcının uyarısı ekranın üstünde kalıyor
- Kategori: Görsel
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/boss_erlik/form1_02_Attack_erlik_slam.png`, `form3_00_Attack_erlik_call.png`
- Çelişki: Uyarı yıldızı kılıcın ucunda, ekranın üst kenarında kesiliyor. En güçlü vuruşun işareti yarım görünüyor.
- Önerilen düzeltme: `glint_offset` aşağı, kabzaya yakın alınsın.

### CL-24 Boss giriş sözü alt şeride değiyor, açık zeminde okunmuyor
- Kategori: Görsel
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/boss_kara_kus/giris_3.png`; `scenes/ui/boss_intro.tscn` (`Card` alt kenarı -38, şerit -34)
- Çelişki: "Ağacın tepesindeki göz" yazısının alt kısmı kara şeridin içinde; gri yazı ak gökte silik.
- Önerilen düzeltme: Kart birkaç piksel yukarı alınsın, yazıya koyu kenar verilsin.

### CL-25 İki satırlık altyazı şeridin dışına çıkıyor
- Kategori: Görsel
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/magara/002_28_24.png` (Asena'nın ağıl sözü)
- Çelişki: Şerit tek satıra göre; ikinci satır alt çizgiye, birinci satır üst çizgiye biniyor.
- Önerilen düzeltme: Şeridin yüksekliği metne göre büyüsün.

### CL-26 Bayterek'in bulut katında yerdeki otlar ve araba tekerleği var
- Kategori: Görsel
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/bayterek/005_48_40.png`, `003_28_60.png`; `bayterek_background.tscn` ön katman olarak `oba_front.png` kullanıyor
- Çelişki: Gök katında ekranın altında bozkır otu ve Oba'nın kırık tekerleği karaltı olarak duruyor.
- Önerilen düzeltme: Gök katına dal ve bulut karaltısı çizilsin.

### CL-27 Son bölgenin düşmanı orta bölgelerden zayıf vuruyor
- Kategori: Oynanış ve denge
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/veri_tablosu.md`: Yek 120 can, 22/28; Kulaklı 160 can, 34/30; Arçura 22/32. Kuzgun 40 can, dalış 10, tüy 8; Kara Kurt (Bölge 1) 16
- Çelişki: Yek, Kara Gölge'nin saldırı dosyalarını (`kara_golge_1/2`) olduğu gibi kullanıyor. Bölge 4'ün temel düşmanı Bölge 1'in kurdundan az yaralıyor.
- Önerilen düzeltme: Yek ve Kuzgun'a bölgelerine uygun hasar verilsin.

### CL-28 Balbal Beyi, bölgenin boss'undan çok Kut veriyor
- Kategori: Oynanış ve denge
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `data/enemies/balbal_beyi.tres` (420 can, 600 Kut, 30/36) ile `albasti.tres` (660 can, 500 Kut, 20–34)
- Çelişki: İsteğe bağlı mini boss, Albastı'dan sert vuruyor ve daha çok ödüllendiriyor.
- Önerilen düzeltme: Albastı'nın Kut'u artırılsın ya da beyinki düşürülsün.

### CL-29 Tırmanma belgede var, oyunda yok
- Kategori: Belge ↔ Proje
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `CLAUDE.md:65` ("Merdiven / sarmaşık tırmanma"); kodda ve Input Map'te `climb`/`ladder` geçmiyor; `dunya_ilerleme.md:77` ("Tırmanma olmadığından…")
- Çelişki: Belge bunu var olan hareket olarak sayıyor (yanındaki "kenara tutunma" gibi "ileride" demiyor).
- Önerilen düzeltme: "İleride" notu eklensin ya da satır silinsin.

### CL-30 Dünya planının "bugünkü hâl" dökümü eski
- Kategori: Belge ↔ Proje
- Önem: Orta
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `docs/dunya_plani.md:20` (Albastı arenası 35 karo, şimdi 52), `:21, 45` (Orman geçidi (78, 55), şimdi (116, 41)), `:182` (Ak Yazı'da yeraltı yok), `:216-219, 240` (düşme 0.12/0.10, şimdi %1; mızrak düşmüyor), `:217` ("yay veride yok")
- Çelişki: Oda tabloları düzeltmelerden önceki hâli anlatıyor; Bayterek, Tamu ve Yer Ucu dökümde yok.
- Önerilen düzeltme: Döküm `tools/qa/rapor_dunya.js` çıktısından yenilensin ya da başına tarih konsun.

## Düşük

### CL-31 CLAUDE.md'de biten işler bitmemiş görünüyor
- Kategori: Belge ↔ Proje
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `CLAUDE.md:184` ("Bölge 4 bitti") ile `:218` ("yapım sürüyor"); işaretsiz kalanlar `:531`, `:557`, `:558` (Bezirgan, Tarkan Usta, Bayterek ve Tamu var)
- Çelişki: Durum satırları birbirini tutmuyor.
- Önerilen düzeltme: Yol haritası ve durum notları güncellensin.

### CL-32 CLAUDE.md'nin kod mimarisi eksik ve yanlış
- Kategori: Belge ↔ Proje
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `CLAUDE.md:470` (`GameFeel` autoload'u yok), `:481` (`assets/fonts/` diye bir klasör yok); `scripts/combat`, `scripts/items`, `tools/items`, `docs`, `tests` anılmıyor; `tools` ağacında dal çizgisi bozuk
- Çelişki: Klasör şeması projeyle uyuşmuyor.
- Önerilen düzeltme: Şema yeniden yazılsın.

### CL-33 Düşman bölümünün başlığı ve kare ölçüsü eski
- Kategori: Belge ↔ Proje
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `CLAUDE.md:270` ("Düşmanlar (Bölge 1 için)", bölüm beş bölgeyi anlatıyor); `:383` (96×80) ile `qa/boyutlar.txt` (Arçura 128×96, Kulaklı ve Aldaçı 128×104, Kuzgun 64×48, Yutpa 160×112); `:411` (renkli dikdörtgenler)
- Çelişki: Kurallar ilk aşamadan kalmış.
- Önerilen düzeltme: Başlık, ölçü listesi ve geçici grafik maddesi güncellensin.

### CL-34 Baltanın "az hasarlı" tanımı yanıltıcı
- Kategori: Belge ↔ Proje
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `CLAUDE.md:167`; `qa/veri_tablosu.md`: balta hafif 28/38, ağır 58; kılıç hafif 20/24/34, ağır 42
- Çelişki: Baltanın vuruş başına hasarı kılıçtan yüksek. Yalnızca saniyedeki hasarı düşük (hafif kombo yaklaşık 40'a karşı 49).
- Önerilen düzeltme: "Saniyede daha az hasar" diye yazılsın.

### CL-35 Mağaradaki Kalkanlı Gölge sayısı belgeden farklı
- Kategori: Belge ↔ Proje
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `CLAUDE.md:279`; `tepegoz_magarasi.tscn:288, 291` (karo (93, 30) dağ eteğinde, (122, 54) mağarada)
- Çelişki: Belge ikisinin de mağaranın içinde olduğunu söylüyor; biri dışarıda.
- Önerilen düzeltme: Cümle düzeltilsin.

### CL-36 İlerleme dosyalarında geçerliliğini yitirmiş kararlar
- Kategori: Belge ↔ Proje
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `dunya_ilerleme.md:15` ("4. uygula" işaretsiz), `:57, 72, 110-114` (Erlik, Yek, Ulu Arçura çizimi ve Kara Kuş fırtınası "yok"; hepsi yapıldı); `duzeltmeler_ilerleme.md:90` (sarf %10–12, şimdi %2)
- Çelişki: Sonraki düzeltmeler eski kararları geçersiz kıldı ama dosyalarda not yok.
- Önerilen düzeltme: Geçersiz kararların yanına onları değiştiren maddenin kimliği yazılsın.

### CL-37 Otağda taht yok
- Kategori: Belge ↔ Proje
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `CLAUDE.md:358` ("kapıdan tahta doğru"); `scenes/bosses/erlik/` içinde taht geçmiyor; `qa/ekran/boss_erlik/form1_00_Attack_erlik_lash.png`
- Çelişki: Erlik'in otağı, mangallı boş bir mağara salonu olarak görünüyor.
- Önerilen düzeltme: Doğu uca taht ve otağ direkleri konsun.

### CL-38 Haritada boss işareti arenanın sol köşesinde
- Kategori: Dünya ve coğrafya
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `tools/ui/build_map.gd:70-71` (arena düğümünün konumu alınıyor); `qa/ekran/arayuz/06_harita_0.png`
- Çelişki: Boss arenanın ortasında savaşıyor, işaret kapısında duruyor.
- Önerilen düzeltme: İşaret arena sınırlarının ortasına konsun.

### CL-39 Tamu, dağ eteğinin ufkunu taşıyor
- Kategori: Dünya ve coğrafya
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `tamu_background.tscn:27-29` (`Landmark`, yakınlık 0.35–0.45), `tamu.tscn:35, 40-41` (bozkır sesi, ay ışığı)
- Çelişki: Bütünü yeraltı olan bölgede yüzey değerleri kopyadan kalmış; görünmüyorlar.
- Önerilen düzeltme: Kullanılmayan düğüm ve değerler silinsin.

### CL-40 Bezirgan aynı anda iki yerde oturuyor
- Kategori: Dünya ve coğrafya
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `kurgan_yazisi.tscn` ve `ak_yazi.tscn` içinde `Bezirgan`; `CLAUDE.md` §7
- Çelişki: Tek bir tüccar iki bozkırda birden bekliyor, bunu açıklayan bir söz yok.
- Önerilen düzeltme: Ak Yazı'daki ilk sözü yolculuğa değinsin.

### CL-41 Al karısı "doğdu" mu, "serbest kaldı" mı?
- Kategori: Hikâye, metin ve ad
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `kara_orman.tscn:333` ("Al karısı o boşlukta doğdu"); `CLAUDE.md:27` ("o boşlukta serbest kaldı")
- Çelişki: Belgeye göre Albastı eskiden vardı, kurbanla serbest kaldı. Asena doğduğunu söylüyor.
- Önerilen düzeltme: Söz "serbest kaldı" olsun.

### CL-42 Kırık tamga hanın adağını erken anıyor
- Kategori: Hikâye, metin ve ad
- Önem: Düşük
- Kesinlik: Şüpheli (oynayarak doğrulanmalı)
- Kanıt: `data/items/kirik_tamga.tres:11` ("hanın adağından sonra göçmüş"), Ak Yazı
- Çelişki: Suçun boyda olduğu bir sonraki bölgede (Bayterek) açılmalı; tamga onu bir adım önce söylüyor.
- Önerilen düzeltme: "Adağından" yerine daha kapalı bir söz kullanılsın.

### CL-43 "Kara Alp" adı yalnızca bir sözde geçiyor
- Kategori: Hikâye, metin ve ad
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `yer_ucu.tscn:132`; `dunya_plani.md:486` ve `kaynakca.md:484` onu yerin bittiği yerde oturan biri olarak anlatıyor
- Çelişki: Asena ondan tanıdık biri gibi söz ediyor; oyunda izi, mezarı ya da yankısı yok.
- Önerilen düzeltme: Yer Ucu'na ona ait bir iz konsun.

### CL-44 Terimler karışık: Stamina, Dayanıklılık, soluk, Şarj, Parry
- Kategori: Hikâye, metin ve ad
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `heybe.gd:355` ("Stamina dolumu"), `rest_menu.tscn:60` ("Dayanıklılık"), `kuyak.tres` ("soluk"), Oba ipuçları ("Şarj", "Parry"); `qa/metinler.md`
- Çelişki: Aynı şey üç adla, dövüş terimleri İngilizce yazılıyor.
- Önerilen düzeltme: Tek bir terim listesi seçilip bütün metinlere uygulansın.

### CL-45 Muskanın metni İslam sonrası sözcüklerle yazılmış
- Kategori: Hikâye, metin ve ad
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `data/talismans/muska.tres` ("dua yazıp… Cini, şeytanı"); `kaynakca.md:293-297`
- Çelişki: Proje odağı İslam öncesi. Kaynakça Uygur bitiğine dayandığını söylüyor, açıklama ise cin ve şeytandan söz ediyor.
- Önerilen düzeltme: "Kara yekler" gibi bir karşılıkla yazılsın.

### CL-46 Yele Bağı'nın etkisi sayılarda görünmüyor
- Kategori: Oynanış ve denge
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `scenes/ui/heybe.gd:361-385` (`ride_guard` işlenmiyor); `yele_bagi.tres`
- Çelişki: Öbür takıların hepsi sayı satırı gösteriyor, Yele Bağı boş.
- Önerilen düzeltme: "Attan düşmeyi 1 kez önler" satırı eklensin.

### CL-47 Çomak "sarsar" diyor, sayılar "yarar"
- Kategori: Oynanış ve denge
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `data/weapons/comak.tres:23`; `heybe.gd:341-342`; `CLAUDE.md` §4 ("ağır vuruş kalkanı yarar")
- Çelişki: Aynı ekranda iki farklı anlatım var.
- Önerilen düzeltme: Açıklama "kalkanı yarar" olsun.

### CL-48 Yedi düşman hiçbir şey düşürmüyor
- Kategori: Oynanış ve denge
- Önem: Düşük
- Kesinlik: Şüpheli (oynayarak doğrulanmalı)
- Kanıt: `qa/veri_tablosu.md`: Kara Gölge, Kazancı, Kordoy, Örs Kurbağası, Aldaçı, Yek, Hollotuk
- Çelişki: Öbür temel düşmanların hepsinde ganimet var. Tamu'da hiçbir normal düşman eşya vermiyor; bu bilinçli olabilir.
- Önerilen düzeltme: Tamu'nun düşmanlarına nadir bir sarf eşyası eklensin.

### CL-49 Yalnızca bir silah en üst kademeye çıkabilir
- Kategori: Oynanış ve denge
- Önem: Düşük
- Kesinlik: Şüpheli (oynayarak doğrulanmalı)
- Kanıt: Oyunda 5 kara polad var (`qa/denge.txt`), bir silah +5 için 5 polad istiyor
- Çelişki: Beş silah ve iki yuva var, malzeme birine yetiyor. Belge beş yer olduğunu yazıyor ama bunun bir seçim olduğunu söylemiyor.
- Önerilen düzeltme: Bilinçliyse belgeye yazılsın, değilse polad eklensin.

### CL-50 Yankı bayrakları yazılıyor, hiç okunmuyor
- Kategori: Oynanış ve denge
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `oba:kesik_kayin`, `oba:balbal_odasi`, `yazi:han_yazit`, `yazi:kok_kapisi`, `yazi:tamga_mezari`, `yazi:olu_yeri`, `yazi:kam_mezari` (`tools/qa/bayraklar.js`)
- Çelişki: Kayda giren yedi bayrağın hiçbir sonucu yok. Okunup hiç yazılmayan bayrak ise yok.
- Önerilen düzeltme: Üç sonda kullanılmak üzere belgeye yazılsın ya da kaldırılsın.

### CL-51 Keçe külü ve merhem içme sesi çıkarıyor
- Kategori: Ses
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `data/items/kece_kulu.tres:14`, `merhem.tres:15` (`use_sound = "drink"`)
- Çelişki: İkisi de yaraya sürülüyor, sesi kımız yudumu.
- Önerilen düzeltme: Kısa bir sürme ya da bez sesi üretilsin.

### CL-52 Dağ eteğinde ayın çevresinde kara halka var
- Kategori: Görsel
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/magara/002_28_24.png`, `006_68_28.png`
- Çelişki: Ay, göğü delen kara bir dairenin içinde duruyor; öbür bölgelerde böyle değil.
- Önerilen düzeltme: Göğün ay çevresindeki maskesi düzeltilsin.

### CL-53 Tamu'nun zemininde bozkır otu bitiyor
- Kategori: Görsel
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/ekran/tamu/004_28_48.png`, `014_128_30.png`
- Çelişki: Günsüz yeraltı, rüzgârda sallanan otlarla kaplı.
- Önerilen düzeltme: Tamu'da ot yerine köz ve kül çizilsin.

### CL-54 Tamu'da Yek ve Aldaçı ışığın dışında seçilmiyor
- Kategori: Görsel
- Önem: Düşük
- Kesinlik: Şüpheli (oynayarak doğrulanmalı)
- Kanıt: `qa/ekran/tamu/009_68_48.png`, `012_108_30.png`, `013_108_48.png`
- Çelişki: Koyu karakterler koyu zeminde siluet olarak bile zor görünüyor; hazırlığı okumak yalnızca parıltıya kalıyor.
- Önerilen düzeltme: Kenar ışığı Tamu havasında artırılsın.

### CL-55 Kut, Tamu'da gök rengini yitiriyor
- Kategori: Görsel
- Önem: Düşük
- Kesinlik: Şüpheli (oynayarak doğrulanmalı)
- Kanıt: `qa/ekran/boss_erlik/gecis3_2.png`, `form3_02_Attack_erlik_1.png`; `tamu.tres` (`light_tint` kızıl)
- Çelişki: Belgeye göre ruh ve birlik gök renginde; Tamu'nun renk ayarı onları krem rengine çeviriyor.
- Önerilen düzeltme: Ruh ve birlik renk ayarından korunsun.

### CL-56 Boss girişinde bölge adı ve altyazı üst üste binebiliyor
- Kategori: Görsel
- Önem: Düşük
- Kesinlik: Şüpheli (oynayarak doğrulanmalı)
- Kanıt: `qa/ekran/boss_tepegoz/giris_0.png`; tur alp'i arenaya ışınladığı için görüldü
- Çelişki: Giriş sahnesi ekrandaki başlığı ve sözü silmiyor. Normal oyunda yalnızca söz sürerken arenaya girilirse olur.
- Önerilen düzeltme: Giriş başlarken başlık ve altyazı gizlensin.

### CL-57 Ödünç çizimler sürüyor: Tuğrul, Kara Kız, Üzüt, Balbal Beyi
- Kategori: Görsel
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `tugrul.tscn` (kuzgun, 2.2 kat), `kara_kiz.tscn` (ocak_iyesi), `uzut.tscn` (golge_klon), `balbal_beyi.tscn` (kara_golge, 1.35 kat)
- Çelişki: CLAUDE.md geçici olduğunu Kara Kız ve Üzüt için yazıyor, Tuğrul ile Balbal Beyi için yazmıyor. Büyütülen çizimlerin pikselleri öbürlerinden iri.
- Önerilen düzeltme: Önce Tuğrul, sonra ötekiler çizilsin.

### CL-58 Oba sahnesinde üst üste iki kopya düğüm
- Kategori: Teknik
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `yagmalanmis_oba.tscn:602` (`@StaticBody2D@2`, `ArenaMerdiveni` ile aynı yerde (1440, 880)), `:606` (`@Node2D@3`, `Balbal14` ile üst üste). `:521` (`@Node2D@2`) kopya değil, yalnızca adsız
- Çelişki: Betikle eklenen düğümler iki kez kaydedilmiş. Arenanın merdiveni ve bir balbalı iki kat.
- Önerilen düzeltme: İki kopya silinsin, adsız balbala ad verilsin.

### CL-59 Yedi test başarıdan sonra çöküyor
- Kategori: Teknik
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `qa/testler.txt`: kod 139: test_aldaci, test_asci_basi, test_atmosphere, test_dunya, test_enemies, test_mini_boss, test_movement
- Çelişki: Sonuç "BAŞARILI" ama program kapanırken bellek hatası veriyor; çıkış koduna bakan biri testi kalmış sanır.
- Önerilen düzeltme: Testler çıkmadan önce sahneyi boşaltıp bir kare beklesin.

### CL-60 Çıkışta kaynak sızıntısı uyarıları
- Kategori: Teknik
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: Boş açılışta bile "30 ObjectDB instances were leaked" ve "9 resources still in use"; testlerin neredeyse hepsinde (`qa/testler/`)
- Çelişki: Oyun sırasında uyarı ya da betik hatası yok; hepsi kapanışta. Gerçek bir sızıntıyı gizleyebilir.
- Önerilen düzeltme: `--verbose` ile kaynak adları çıkarılıp tutan autoload bulunsun.

### CL-61 Kullanılmayan çizim kaynakları
- Kategori: Teknik
- Önem: Düşük
- Kesinlik: Kesin (kanıtlı)
- Kanıt: `assets/sprites/kara_kus_firtina_glow_frames.tres`, `tepegoz_glow_frames.tres` (`qa/referanslar.txt`)
- Çelişki: Üretiliyorlar ama hiçbir sahne kullanmıyor.
- Önerilen düzeltme: Bağlansın ya da üretim listesinden çıkarılsın.

### CL-62 Demircideki ok işareti yazı tipinde yok
- Kategori: Teknik
- Önem: Düşük
- Kesinlik: Şüpheli (oynayarak doğrulanmalı)
- Kanıt: `scenes/ui/smith_menu.gd:85` ("→ +%d"); Godot'nun varsayılan yazı tipinde bu karakter yok
- Çelişki: Windows'ta sistemin yazı tipinden geliyor; Linux ya da macOS'ta boş kutu çıkabilir.
- Önerilen düzeltme: Ok yerine ">" ya da çizim kullanılsın.

## Önerilen düzeltme sırası

1. **Altyazı ve giriş yazıları** (CL-03, CL-24, CL-25, CL-56): Aynı HUD düğümleri; tek seferde yapılmalı.
2. **Heybe ve dükkân panelleri** (CL-02, CL-09, CL-10, CL-46): Kaydırılan liste üçünü birden çözer. Yeni takı ya da eşya eklenmeden önce yapılmalı.
3. **Tuş yazıları** (CL-08): Sonraki bütün istem metinlerini etkiler.
4. **Demir Asa** (CL-04): Tek satırlık düzeltme.
5. **Sırrın açılma sırası** (CL-05, CL-42), ardından **sözler ve terimler** (CL-15, CL-16, CL-17, CL-40, CL-41, CL-43, CL-44, CL-45, CL-47): Metinler birlikte gözden geçirilmeli.
6. **Tin özelliği** (CL-01), ardından **denge** (CL-27, CL-28, CL-48, CL-49): Tin yükseltilebilir olunca Erlik savaşının dengesi değişir; `test_erlik_savas.gd` yeniden çalıştırılmalı.
7. **Boss okunurluğu** (CL-21, CL-22, CL-23, CL-54): Kara Kuş'un kamerası ve dalış dibi birbirine bağlı.
8. **Saat ve ışık** (CL-06, CL-07, CL-52, CL-55): Güneş ve ay aynı hava katmanından geliyor; tek tek değil birlikte bakılmalı.
9. **Bayterek ve Yer Ucu** (CL-12, CL-13, CL-14, CL-26): Gövde rengi, yön ve kuşun taşıması; ışıktan sonra.
10. **Tamu** (CL-18, CL-19, CL-37, CL-39, CL-53): Ocak nesnesi, köprü kuralı, taht ve zemin bir arada.
11. **Harita** (CL-11, CL-38): `tools/ui/build_map.gd` yeniden çalıştırılacağı için bölge değişikliklerinden sonra.
12. **Müzik ve sesler** (CL-20, CL-51): Bağımsız.
13. **Teknik temizlik** (CL-50, CL-57, CL-58, CL-59, CL-60, CL-61, CL-62): Bağımsız.
14. **Belgeler** (CL-29, CL-30, CL-31, CL-32, CL-33, CL-34, CL-35, CL-36): En sonda, düzeltmelerin son hâline göre.
