# KUT

![KUT ana menüsü](docs/gorsel/ana_menu.jpg)

**Türk ve Altay mitolojisinden doğan, 2D pixel art bir souls-like.**

Hayat Ağacı Bayterek'in kökü çürüyor. Bir gece obanın kutlu kayını devrilir, oba yanar, genç bir alpin kutu bedeninden kopar. Kutu gitmiştir ama soluğu durur. Bir bozkurdun ardından bozkıra düşer: önce göğe, sonra yerin altına.

## [⬇ Oyunu indir (Windows)](https://github.com/frohdbek/kut-oyunu/releases/latest)

1. Son sürümün `.zip` dosyasını indirip bir klasöre çıkar.
2. `KUT.exe`'yi çalıştır. `KUT.pck` ile aynı klasörde durmalı.
3. Oyun imzalı olmadığı için Windows uyarı gösterebilir: **Ek bilgi → Yine de çalıştır**.

Klavye ya da gamepad ile oynanır. Oyunun dili Türkçedir.

## Oyunda ne var?

- **Bedeninden ayrıl.** Ruhunu çıkar, bedeninin geçemediği yerlerden geç, düşmanın kutunu kopar. Ruhun dışarıdayken bedenin savunmasızdır.
- **Zor ama okunan dövüş.** Takla, savuşturma, dayanıklılık. Her saldırı önce kendini belli eder.
- **Mitolojiden gelen bosslar.** Albastı, Yelbegen, Tepegöz, Kara Kuş ve Erlik Han.
- **Kam büyüleri.** Davulunu bul, alazı, yeli ve bozkurdu çağır.
- **Boz At.** Bölgelerin arasındaki bozkırı dörtnala geç.
- **Az söz, çok iz.** Hikâye yazıtlarda, taşlarda ve eşyalarda saklıdır. Üç ayrı sona varır.

| | |
|---|---|
| ![Albastı ile savaş](docs/gorsel/albasti.jpg) | ![Tepegöz ile savaş](docs/gorsel/tepegoz.jpg) |
| ![Boz At ile Ak Yazı](docs/gorsel/ak_yazi.jpg) | ![Kara Kuş ile savaş](docs/gorsel/kara_kus.jpg) |

## Temel tuşlar

| Eylem | Klavye | Gamepad |
|---|---|---|
| Yürü / zıpla | A D / Space | Sol çubuk / A |
| Takla (basılı tut: koş) | Shift | B |
| Hafif / ağır saldırı | J / K | X / Y |
| Blok, savuştur | L | LB |
| Kımız iç | R | RB |
| Ruhunu ayır, geri dön | Q | LT |
| Etkileşim | E | Yukarı ok |

Bütün tuşlar Ayarlar'dan değiştirilebilir.

## Kaynak koddan çalıştırma

Oyun [Godot](https://godotengine.org) 4.7 ile yapıldı. Depoyu indir, `project.godot` dosyasını Godot'da aç, çalıştır. Çizimler, sesler ve müzik `tools/` içindeki betiklerle üretilir.

Mitolojik unsurların kaynakları [docs/kaynakca.md](docs/kaynakca.md) içindedir.

> **Uyarı:** `docs/` klasöründeki tasarım belgeleri hikâyeyi ve sonları açıkça anlatır.
