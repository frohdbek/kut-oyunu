# KUT

![KUT ana menüsü](docs/gorsel/ana_menu.jpg)

**Türk ve Altay mitolojisinden doğan, 2D pixel art bir souls-like.**
Bir **Kuzgan Works** oyunu.

**[English below](#english)**

Hayat Ağacı Bayterek'in kökü çürüyor. Bir gece obanın kutlu kayını devrilir, oba yanar, genç bir alpin kutu bedeninden kopar. Kutu gitmiştir ama soluğu durur. Bir bozkurdun ardından bozkıra düşer: önce göğe, sonra yerin altına.

## [⬇ Oyunu indir (Windows)](https://github.com/frohdbek/kut-oyunu/releases/latest)

1. Son sürümün `.zip` dosyasını indirip bir klasöre çıkar.
2. `KUT.exe`'yi çalıştır. `KUT.pck` ile aynı klasörde durmalı.
3. Oyun imzalı olmadığı için Windows uyarı gösterebilir: **Ek bilgi → Yine de çalıştır**.

Klavye ya da gamepad ile oynanır. Oyun Türkçe ve İngilizcedir; dil Ayarlar'ın Görüntü sekmesinden değişir.

## Oyunda ne var?

- **Bedeninden ayrıl.** Ruhunu çıkar, bedeninin geçemediği yerlerden geç, düşmanın kutunu kopar. Ruhun dışarıdayken bedenin savunmasızdır.
- **Zor ama okunan dövüş.** Takla, savuşturma, dayanıklılık. Her saldırı önce kendini belli eder. Kolay, Orta ve Zor arasında oyun içinde geçebilirsin.
- **Mitolojiden gelen bosslar.** Albastı, Yelbegen, Tepegöz, Kara Kuş ve Erlik Han. Hiçbiri aynı yolla yenilmez.
- **Kam büyüleri.** Davulunu bul, alazı, yeli ve bozkurdu çağır.
- **Boz At.** Gün batımında yılkıyla koş, bölgelerin arasındaki bozkırı dörtnala geç, at sırtında dövüş.
- **Bakarak çözülen yerler.** Ay gölü, peri pınarı, kıl köprüler, kara deniz.
- **Az söz, çok iz.** Hikâye yazıtlarda, taşlarda ve eşyalarda saklıdır. Birden çok sona varır.

| | |
|---|---|
| ![Gün batımında dörtnal](docs/gorsel/gun_batimi.jpg) | ![Yanan çadır](docs/gorsel/yanan_cadir.jpg) |
| ![Albastı ile savaş](docs/gorsel/albasti.jpg) | ![Yelbegen ile savaş](docs/gorsel/yelbegen.jpg) |
| ![Tepegöz ile savaş](docs/gorsel/tepegoz.jpg) | ![Kara Kuş ile savaş](docs/gorsel/kara_kus.jpg) |

## Temel tuşlar

| Eylem | Klavye | Gamepad |
|---|---|---|
| Yürü / zıpla | A D / Space | Sol çubuk / A |
| Takla (basılı tut: koş) | Shift | B |
| Hafif / ağır saldırı | J / K | X / Y |
| Blok, savuştur | L | LB |
| Kımız iç | R | RB |
| Ruhunu ayır, geri dön | Q | LT |
| Büyü yap / değiştir | C / V | RT / Sol ok |
| Etkileşim, ata bin | E | Yukarı ok |
| Atı çağır | H | Aşağı ok |
| Heybe / harita | I / M | Select / Sağ çubuğa bas |

Bütün tuşlar Ayarlar'dan değiştirilebilir.

## Kaynak koddan çalıştırma

Oyun [Godot](https://godotengine.org) 4.7 ile yapıldı. Depoyu indir, `project.godot` dosyasını Godot'da aç, çalıştır. Çizimler, sesler ve müzik `tools/` içindeki betiklerle üretilir.

Yazı tipleri New Rocker, Fira Sans Condensed ve Alegreya'dır (SIL Open Font License, metinleri `assets/fonts/kut/` içinde).

Mitolojik unsurların kaynakları [docs/kaynakca.md](docs/kaynakca.md) içindedir.

> **Uyarı:** `docs/` klasöründeki tasarım belgeleri hikâyeyi ve sonları açıkça anlatır.

---

## English

![KUT main menu](docs/gorsel/en_menu.jpg)

**A 2D pixel art souls-like born of Turkic and Altaic mythology.** Playable in English and Turkish.

The root of Bayterek, the Tree of Life, is rotting. One night the sacred birch of a steppe camp falls, the camp burns, and the kut of a young warrior, the soul that binds him to life, is torn from his body. His kut is gone, yet he still breathes. He follows a wolf out onto the steppe: first to the sky, then beneath the earth.

### [⬇ Download (Windows)](https://github.com/frohdbek/kut-oyunu/releases/latest)

Extract the `.zip` into a folder and run `KUT.exe`, keeping `KUT.pck` next to it. The game is not signed, so Windows may warn you: **More info → Run anyway**. The language follows Windows on first launch; change it in Settings, on the Display tab.

- **Leave your body.** Send out your spirit, pass where your body cannot, tear the kut from your enemies. Your body is defenceless meanwhile.
- **Hard but readable combat.** Rolls, parries, stamina. Every attack announces itself. Switch between Easy, Medium and Hard at any time.
- **Bosses out of myth.** Albastı, Yelbegen, Tepegöz, Kara Kuş and Erlik Han. No two fall the same way.
- **Ride Boz At.** Gallop across the steppe between the regions and fight from the saddle.
- **Few words, many traces.** The story hides in inscriptions, stones and items, and has more than one ending.

| | |
|---|---|
| ![Fighting a boar from the saddle](docs/gorsel/en_domuz.jpg) | ![The burning forest](docs/gorsel/en_orman.jpg) |
| ![The saddlebag](docs/gorsel/en_heybe.jpg) | ![The map](docs/gorsel/en_harita.jpg) |

Keyboard or gamepad; every key can be changed in Settings. The basics: **A D** walk, **Space** jump, **Shift** roll (hold to run), **J / K** light and heavy attack, **L** block and parry, **R** heal, **Q** send out your spirit, **E** interact.

> **Spoilers:** the design documents in `docs/` (in Turkish) reveal the story and its endings.

© 2026 Kuzgan Works
