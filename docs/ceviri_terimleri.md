# Çeviri terimleri (Türkçe → İngilizce)

İngilizce metinler `assets/ceviri/en.po` içindedir; anahtar, oyundaki Türkçe sözün kendisidir. Aynı Türkçe kelime her yerde aynı İngilizceyle karşılanır. `tests/test_ceviri.gd` aşağıdaki iki tabloyu okur ve bütün sözlerde denetler.

**Tablonun okunuşu:** *Yazılış* Türkçe sözde aranan kelimelerdir (`*` sonek yerine geçer). O kelime geçiyorsa İngilizcesinde *Aranan* sütunundakilerden biri bulunmalıdır. *Dışında* sütununda geçen söz parçaları denetlenmez (kelime orada başka anlamdadır).

## İlkeler

- Kısa, ağır, destansı. Kelime kelime çevrilmez, kısaltma (don't, it's) kullanılmaz.
- Türkçesi kapalı bırakıyorsa İngilizcesi de kapalı bırakır. Kesen, veren, satan için cinsiyet belli olmadıkça *he* yazılmaz: *whoever*, *the one who*.
- **Kayın Alp** adının içindeki "kayın" (birch) İngilizcede açıklanmaz. Obanın ağacı her yerde *birch* diye geçer; bağı kuran oyuncudur.
- Can bağı olan **kut** küçük, toplanan para olan **Kut** büyük harfle yazılır, Türkçesindeki gibi.
- Boss adları, yaratık adları ve Boz At çevrilmez. «…» yerine “…” kullanılır.

## Terimler

| Türkçe | Yazılış | İngilizce | Aranan | Dışında |
|---|---|---|---|---|
| kut | kut, kutu, kutun, kutunu, kutunun, kutuna, kutunla, kutlar, kuta | kut | kut | |
| tın | tin, tını*, tının | tın | tın | |
| kam | kam, kamın, kamı, kama, kamlar* | kam | kam | |
| alp | alp, alpın, alpı, alpına, alplar* | alp | alp | |
| Bayterek | bayterek* | Bayterek | bayterek | |
| Tamu | tamu | Tamu | tamu | |
| balbal | balbal* | balbal | balbal | |
| tamga | tamga* | tamga | tamga | |
| damga | damga* | mark | mark | |
| yarmak | yarmak, yarmağın, yarmağını | yarmak | yarmak | |
| kımız | kımız | kımız | kımız | |
| töz | töz, tözü | töz | töz | |
| kurgan | kurgan* | kurgan | kurgan | |
| Umay | umay | Umay | umay | |
| Ülgen | ülgen | Ülgen | ülgen | |
| Erlik | erlik | Erlik | erlik | |
| Albastı | albastı | Albastı | albastı | |
| al karısı | al karısı | the al-wife | al-wife | |
| Yelbegen | yelbegen | Yelbegen | yelbegen | |
| Tepegöz | tepegöz | Tepegöz | tepegöz | |
| Kara Kuş | kara kuş | Kara Kuş | kara kuş | |
| Boz At | boz at | Boz At | boz at | |
| han | han, hanın, hanını, hanımız, hanının | khan | khan | erlik han, boğaç han |
| bey | bey, beyin, beylerin | bey | bey | |
| oba | oba, obanın, obayı, obada, obadan, obayla, obasını, obanın | camp | camp | |
| boy | boyun damgası, boyunu, boyundan, boylar, boylara, boyumuzu, boyumuzun | clan | clan | |
| yurt, çadır | çadır, çadırın, çadırda | tent | tent | |
| otağ | otağ, otağın | the great tent | great tent | |
| ata | ataların, atalarını, atalarının, atalarından, ataya, ata tılsımı*, ata ruhları | ancestor | ancestor | |
| ruh | ruh, ruhun, ruhunu, ruhunla, ruhlar, ruhları, ruhu | spirit | spirit | |
| beden | beden, bedenin, bedenine, bedenini, bedenden | body | body | |
| soluk | soluk, soluğu, soluğun | breath | breath | |
| can | can, canın, canı, canımı, canım | life | life, live | al karısı lohusanın |
| kök | kök, kökü, kökün, köke, kökler, köklerin, kökleri | root | root | |
| kayın | kayın, kayını, kayına, kayından, kayınından, kayınını | birch | birch | kayın alp |
| dal | dallarında, dalların, dala | bough | bough | |
| düğüm | düğüm, düğümü, düğümün, düğümünü, düğüme | knot | knot | |
| düğümü çözmek | düğümü çöz, düğümünü çöz | untie | untie | |
| perde | perde, perdenin, perdeden | veil | veil | |
| ip | ip, ipi, ipini | cord | cord | |
| adak, adamak | adadı, adadım, adağını, adağımı, adağından, adaklar*, adakların* | pledge | pledge | |
| borç | borç, borcu, borcunu | debt | debt, debtor | |
| alacaklı | alacaklı | creditor | creditor | |
| suç | suç, suçu, suçunu | crime | crime | |
| çentik, kertik | çentik*, kertik*, kertiğe | notch | notch | |
| taş | taş, taşı, taşın, taşlar, taşları, taşlarda | stone | stone, balbal shard, inscription | |
| kaya | kaya, kayaya, kayada, kayasından, kayadaki | rock | rock | |
| kuyu | kuyu, kuyunun, kuyusu, kuyudan | well | well | |
| yarık | yarık, yarıktan, yarığa | cleft | cleft | |
| eşik | eşik | threshold | threshold | |
| ocak | ocak, ocağı, ocağın, ocağında, ocakta, ocaktaki, ocakları, ocağını | hearth | hearth | |
| kazık | kazık*, kazığı, kazığa, kazığın | post | post | |
| yılkı | yılkı, yılkının | herd | herd | |
| orman | orman, ormanda, ormanın, ormandan | wood | wood | |
| kütük | kütük, kütüğü | log | log | |
| gölge | gölge, gölgeye, gölgenin, gölgeden, gölgesini | shade | shade | |
| suret | suret* | likeness | likeness | |
| kefe | kefe, kefede, kefeye, kefeyi | pan | pan | |
| yiğit | yiğit, yiğide, yiğidin, yiğitlerin, yiğitleri | brave | brave | |
| dev | dev, devin, deve | giant | giant | |
| demirci | demirci | smith | smith | |
| bezirgan | bezirgan, bezirgana, bezirgandan | merchant | merchant | |
| davul | davul* | drum | drum | |
| büyü | büyü, büyüler | spell | spell | |
| alaz | alazlama, alazı | cleansing fire | cleansing fire | |
| tılsım | tılsım, tılsımı, tılsımları | talisman | talisman | |
| kara polad | kara polad | black steel | black steel | |
| keçe külü | keçe külü* | felt ash | felt ash | |
| ardıç | ardıç, ardıca, ardıçla | juniper | juniper | |
| merhem | merhem, merhemi | salve | salve | |
| heybe | heybe, heybeye, heybeyi, heyben, heybenin | saddlebag | saddlebag | |
| kemer | kemer, kemere, kemerdeki, kemerde | belt | belt | |
| zırh | zırh, zırhı | armor | armor | |
| kılıç | kılıç, kılıcı, kılıcın, kılıçla, kılıcını, kılıçtan | sword | sword | kılıç kesmesin |
| mızrak | mızrak, mızrağın | spear | spear | |
| balta | balta, baltayı, baltanın, baltası | axe | axe | |
| yay | yay, yayını, yayı | bow | bow | |
| ok | ok, oku, okun, okları, okunu | arrow | arrow | sağ ok, sol ok |
| dayanıklılık | dayanıklılı* | stamina | stamina | |
| kutsal ağaç | kutsal ağaç* | sacred tree | sacred tree | |
| düşman | düşman, düşmanı, düşmandan, düşmanım, düşmanlarını, düşmanlardan, düşmanlar | foe | foe | düşman değil, düşman kesmedi |
| Kazık Yolu | kazık yolu | The Post Road | post road | |
| Yer Ucu | yer ucu | Earth's End | earth's end | |

Yön tuşu olan "ok" (*arrow*) ile yaydan çıkan "ok" İngilizcede de aynı kelimedir. "Düşman değil" kalıbı (*no enemy*) yalnızca Asena'nın, ölü kamın ve yankının üç sözündedir; orada kelime tek bir savaşçıyı değil düşmanlığı anlatır.

## İlk geçtiği yerde sezdirme

Ayrı sözlük ya da parantez yoktur; anlam, kelimenin oyuncunun karşısına ilk çıktığı sözün içindedir.

| Kelime | Türkçe sözün başı | Sezdiren |
|---|---|---|
| Bayterek | Bayterek'in dallarında kutlar doğar. | the Tree of Life |
| kut | Bayterek'in dallarında kutlar doğar. | the soul that binds us to life |
| tın | Kutun gitti, tının duruyor. | your tın, your breath |
| alp | Alp'in eğri kılıcı. | a young warrior of the steppe |
| kam | Doğuda, taş dizisinin sonunda bir kam yatar. | one who walks between the worlds |
| tamga | Tamgalı yarmak: boyunun gömdüğü para. | your clan's mark, its tamga |
| kımız | Boyun azığından bir tulum. | fermented mare's milk |
| balbal | «Düşmanımı yendim, balbal dizdim. | a stone for each |
| Umay | Oğlumu yanıma koydular. | who guards the newborn |
| Ülgen | Ülgen ayın yarasını sarardı. | lord of the sky |
| Albastı | Albastı ışıkta görünür. | the demon of the childbed |
| Tamu | Burada ağaç yok. | Tamu, the land below |
| Yelbegen | Ayı yiyen yedi baş | Moon-Eater |
| Tepegöz | Çobanın suçu, perinin oğlu | A Shepherd's Crime, a Peri's Son |
| Kara Kuş | Ağacın tepesindeki göz | The Eye Atop the Tree |
| Erlik | Alacaklı | The Creditor |

## Emin olunmayan sözler

Kitaptan gelen ya da Türkçesinde iki anlam taşıyan sözler. Kaynaklar `docs/kaynakca.md` içindedir.

1. **Kayın Alp.** Ad çevrilmediği için kayın ağacı ile Kayın Alp arasındaki bağ İngilizcede duyulmaz. Bilerek açıklanmadı.
2. **"Adını de. Alp erden adını saklamak ayıptır."** (Dede Korkut, Basat ile Tepegöz) → "To hide one's name from an alp is shame." Kitaptaki söz hem saklayanı hem kendisinden saklananı er sayar; İngilizcede yalnız ikincisi kaldı.
3. **"Gök bana da hakan demişti."** (Erlik, Altay yaratılış anlatısı) → "The sky called me khagan too." Boyun hanından (*khan*) ayrılsın diye *khagan* dendi; halk ile boy arasındaki fark (*people / clan*) da buna bağlıdır.
4. **"Ata basınca kaçılmaz."** (İnan, kamlığın gelişi) → "When an ancestor presses down on you…" "Basmak" ruhun insana çökmesidir. İngiliz okur bunu bedene binen ağırlık sanabilir; yazıttaki "the sky did not press down" ile aynı fiil bilerek korundu.
5. **"Gök basmadı, yer delinmedi."** (Orhun) → "The sky did not press down, the earth did not split." *Delinmek* için *split* seçildi; yazıt çevirilerinde *pierced* de geçer.
6. **"Kimin kalıntısısın, kimin torunusun?"** (Yayuçı) → "Whose remnant are you, whose grandchild?" *Kalıntı* burada soydan artakalan demektir; *remnant* daha karanlık durur.
7. **"Al karısı"** → "the al-wife". İngilizcede yerleşik karşılığı yoktur. İlk geçişte Albastı "the demon of the childbed" diye tanıtılır.
8. **"Eskiler ataya töz derdi. Töz, kök demektir."** → "Töz means root." Oyundaki kök ile töz arasındaki bağ yalnız bu sözle kurulur.
9. **"Oğuz'un yayı buyururdu, okları elçi olup giderdi."** → "The bow of the Oğuz commands, its arrow is an envoy." Heybe'ye sığması için kısaldı.
10. **"Her kamın bir ana-hayvanı vardır."** → "mother-beast". *Animal mother* de denebilir.
11. **"Tın soluk demektir, rüzgâr demektir."** (Yel Soluğu) → "Tın means breath, and it means wind." Oyuncu tın'ı Oba'da soluk olarak öğrenir; rüzgâr anlamı ilk burada açılır.
12. **"Öksüzün anası, yoksulun atası olacağım."** (kam andı, İnan) → "a mother to the orphan / a father to the poor". *Ata* burada *father* oldu, öbür yerlerde *ancestor*dır.
