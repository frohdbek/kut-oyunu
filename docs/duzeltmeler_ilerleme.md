# Düzeltmeler ilerlemesi

Kullanıcının oyun testinden çıkan düzeltme ve eklemeler (`.claude/commands/duzeltmeler.md`). Her madde bitince işaretlenir; commit `[OD-xx]` ile başlar.

## A. Hatalar
- [x] OD-01 Albastı → Kara Orman: merdiven, tepede geçit, savaşta mühürlü giriş
- [x] OD-02 Ak Yazı → Bayterek: görünür geçit
- [x] OD-03 Yelbegen'in ortasında vuruş işlemiyor
- [x] OD-04 Tepegöz'ün ortasında vuruş işlemiyor
- [ ] OD-05 Kara Orman: kurtların yanındaki kapanlar
- [ ] OD-06 Kara Orman girişi: üstteki duvar açık, kütükler ayrık

## B. Denge
- [ ] OD-07 Balta zayıflasın
- [ ] OD-08 Silah, zırh, takı düşme olasılığı %2
- [ ] OD-09 Balta Kara Orman'da, mızrak 3. ya da 4. haritada
- [ ] OD-10 Mağaraya özgü düşmanlar
- [ ] OD-11 Tamu'ya özgü düşmanlar ve mini bosslar (Örs Kurbağası, Kordoy, Aldaçı, Yutpa, Temir Kan)

## C. Bosslar
- [ ] OD-12 Albastı'nın gölge klonları yalnızca ruhla yok edilir
- [ ] OD-13 Boss giriş sahneleri
- [ ] OD-14 Yelbegen faz 2
- [ ] OD-15 Aşçıbaşı'na yeni saldırılar
- [ ] OD-16 Erlik Han arenası alevlerle aydınlanır

## D. At ve bozkır
- [ ] OD-17 Atı çağırma
- [ ] OD-18 At sesleri
- [ ] OD-19 Bozkır müziği
- [ ] OD-20 Kurgan Yazısı: yılkı azalsın, arka planda koşan sürü
- [ ] OD-21 Kurgan Yazısı'nın doğu kapısı anlamlı engel olsun
- [ ] OD-22 Kurgan Yazısı'nın ortasındaki aşağı kapı
- [ ] OD-23 Kurgan Yazısı'nın ortasındaki kaya

## E. Bölgeler ve çevre
- [ ] OD-24 Kara Kuş'tan sonra Yer Ucu'na görünür yol
- [ ] OD-25 Bayterek'in basamak ve zeminleri ak kayın
- [ ] OD-26 Tamu'da ruh ışığı

## F. Yeni sistemler
- [ ] OD-27 Düşme hasarı
- [ ] OD-28 Harita ekranı ve haritadan Kazık Yolu

## Kararlar

- **OD-01:** Arenanın sağ ucuna beş tahta basamaklı kuyu açıldı; tepesinde doğuya giden üç karo yüksekliğinde geçit, Kara Orman çıkışı geçidin ucunda. Geçit kurgan tünelinden iki sıra kayayla ayrık (çıkış alanı tünele taşmasın diye). Sihirli kapı olarak arenanın mevcut çıkış kapısı (sis) kuyunun ağzına taşındı ve gök rengine boyandı: savaştan önce ve savaş boyunca kapalı, zaferle açılır.

- **OD-02:** Kök kapısı ovanın ortasından doğu kayasının dibine taşındı; kayaya beş karo yüksekliğinde bir ağız açıldı, çıkış ağzın içinde. Kapıdan kayanın içine yürünür. Bayterek tarafında sol kenar zaten açıktı, dokunulmadı.
- **OD-03:** Yelbegen'in vuruş alanı yalnızca 46 px genişliğindeydi (çarpışma kutusuyla aynı); alp devin içine girince kılıç alanın dışında kalıyordu. Vuruş alanı gövdenin çizimine göre 92 × 120 px yapıldı, çarpışma kutusu değişmedi.
- **OD-04:** Tepegöz'de göz kuralı korundu; ortadaki vuruşun işlememesinin nedeni oyuncuya gösteriliyor. Gövdeye vuran her kılıç yüzükten seker: yüzük bedendeyken de parlar, genişleyen bir halka çizer ve çınlar (`ring_glance`). Böylece oyuncu "yüzük koruyor, ruhla koparmalı" ipucunu alır. Gövde vuruş alanı da 84 × 110 px'e genişletildi ki seken vuruş her yerde fark edilsin.

## Kullanıcıya sorular

## Ertelenenler
