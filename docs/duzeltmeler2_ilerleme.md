# Düzeltmeler 2 ilerlemesi

Kullanıcının ikinci oyun testinden çıkan maddeler (`.claude/commands/duzeltmeler-2.md`). Her madde bitince işaretlenir; commit `[OD2-xx]` ile başlar.

## A. Hatalar
- [x] OD2-01 Bezirgan bedava satıyor; demirciyi de denetle
- [x] OD2-02 Kurgan Yazısı'nın mezar odasından yüzeye dönüş
- [ ] OD2-03 Duvardan geçme: bütün geçitlerin denetimi, kalıcı test
  - [ ] OD2-03a Tepegöz'ün Mağarası çıkışı: gök renkli sis kapı
  - [ ] OD2-03b Bayterek'in Dalları girişinin üstündeki duvar
  - [ ] OD2-03c Tamu girişinin karoları ve arka planı
- [ ] OD2-04 Ak Yazı'da at: çağırma, yolda düşme
- [ ] OD2-05 Bayterek'in ilk dinlenme ağacı kalksın
- [ ] OD2-06 Kara Orman'ın ilk okçusunun basamağı
- [ ] OD2-07 Eşya düşme oranı

## B. Albastı
- [ ] OD2-08 Büyük arena
- [ ] OD2-09 Oba'nın hayaletleri vurabilsin
- [ ] OD2-10 Üç form
- [ ] OD2-11 Çıkışta basamak merdiveni

## C. Kara Orman
- [ ] OD2-12 Ulu Arçura: kapan kalksın, boyu büyüsün
- [ ] OD2-13 Yelbegen'in ikinci forma geçişi
- [ ] OD2-14 Kalkanlı Gölge takla atanı geri savursun

## D. Kapak taşı
- [ ] OD2-15 Taşı açan eşya

## E. Çevre
- [ ] OD2-16 Kırılabilir nesneler

## F. Bayterek'in Dalları
- [ ] OD2-17 Tüy atışı
- [ ] OD2-18 Kara Kuş'un ikinci formu

## G. Tamu ve Erlik Han
- [ ] OD2-19 Örs Kurbağası'nın zehri ve karşı eşya
- [ ] OD2-20 Erlik Han'ın üç formu
- [ ] OD2-21 Kut ile bedenin birliği
- [ ] OD2-22 Savaşın dengesi ve kazanılabilirlik testi

## Kararlar
- **OD2-02:** Dromosun basamakları 2 karoydu ama tavan 4 karo yükseklikteydi: zıplayan alp'in başı tavana çarpıyor, basamağa yetişemiyordu. Tavan her basamağın önünde yükseltildi (en az 5 karo açıklık). Kapı zaten çalışıyordu. Önceki test alp'i kapının yanına ışınladığı için bunu görmemişti; yeni `tests/pilot.gd` alp'i tuşlarla yürütür, mezar odasından yüzeye çıkışı böyle denetler.
- **OD2-01:** Kod doğruydu, hata yalnızca **paketlenmiş oyundaydı**: Godot dışa aktarırken metin sahneleri ikiliye çeviriyor, alt sahnede verilen `Packed…Array` değerleri (Bezirgan'ın fiyatları ve sözleri, Tarkan'ın sözleri, Siyah Tilki'nin durakları) bölümdeki kopyada boşalıyordu; fiyat 0 sayılıyordu. Çevirme kapatıldı (`editor/export/convert_text_resources_to_binary = false`). `tools/export_check.gd` paketi projeyle karşılaştırır; paketleme adımına girdi. Ayrıca fiyatı olmayan mal artık satılmaz, Kut yetmeyen satır soluktur, alışverişin bedeli yazılır. Demirci denetlendi: Kut ve polad alıyor, testi var; yalnızca sözleri pakette boştu.

## Kullanıcıya sorular

## Ertelenenler
