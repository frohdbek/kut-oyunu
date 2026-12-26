# KUT — Dünya planı

Bu dosyanın iki işi var. **Bölüm A**, dünyanın bugünkü hâlinin dökümü: haritalar, odalar, düşmanlar, eşyalar ve bağlantılar. **Tasarım bölümleri** (öneriler, öncelik sırası, uygulama maddeleri) bu dökümün üstüne sonra eklenecek. Sayılar sahne dosyalarından ve `tools/environment/level_map.gd` dökümünden alındı; elle tahmin edilmedi.

**Okuma kuralları:** Karo 16 px. Konumlar karo cinsindendir: `x` soldan, `y` yukarıdan. Bir düğümün `y` değeri ayağının bastığı karonun üst kenarıdır (zemin çizgisi). "x 120–170" uçlar dahil demektir. Kapılardaki "tek yön", kapının hangi taraftan açıldığını gösterir (`ShortcutGate.opens_from`, varsayılan `1` = sağdan).

---

## Bölüm A — Döküm (Aralık 2026)

### A.1 Haritalar

#### A.1.00 Gün batımı (OT-93)

Gözcü Sırtı'ndan önceki akşam: obanın önünden batıya, gözcü ateşine (1600 × 39, sağdan sola). Haritada görünmez, dönüş yoktur. Parçaları `docs/giris_bolumu.md` içinde.

#### A.1.0 Gözcü Sırtı (giriş bölümü, OT-78)

Oba'nın batısında, tek yönlü giriş bölümü (382 × 60). Odaları, öğrettikleri ve hikâyesi `docs/giris_bolumu.md` içinde; sonu Oba'nın başına açılır, dönüş yoktur.

#### A.1.1 Yağmalanmış Oba (Bölge 1)

| | |
|---|---|
| Sahne | `scenes/levels/oba/yagmalanmis_oba.tscn` |
| Boyut | 194 × 66 karo = 3104 × 1056 px |
| Saat / hava | Gece; `oba.tres` (yüzey), ay açısı 40°, `deep_y` 432 px (y 27'den aşağısı yeraltı) |
| Boss | **Albastı** (`AlbastiArena`, konum (576, 880) px = karo (36, 55)). `bounds` varsayılan 560 × 224 px: **x 36–70, y 41–54, zemin y 55** (35 × 14 karo). Giriş sisi x 35.5, çıkış kapısı (`ExitDoor`) x 71.5; üç mangal |
| Bağlantılar | `oba_mezar`: `ExitToMezar` karo (108, 55) → `mezar_yolu.tscn` `ExitToOba` (GN-04; `oba_orman` kalktı) · `oba_yazi`: `ExitToYazi` karo (186, 20) → `kurgan_yazisi.tscn` `ExitToOba` |
| Dinlenme | `TreeEntrance` "giris" (34, 20), `TreeSteppe` "bozkir" (159, 20) |
| At | OT-52 ile kalktı: Oba'da at, kazık ve ata binilen yer yok; bozkır ağacının yanında boş kazık ve doğuya giden izler |

Yüzey düz zemini **y 20**. İki tepe: x 46–60 (tepe y 18, kesik kayın) ve x 117–130 (tepe y 18, kazıklı tepe). Altta kurgan tüneli (tavan y 29, zemin y 35), en altta mezar odası.

| Kimlik | Ad | Karo aralığı (x, y) | İçindekiler | Not |
|---|---|---|---|---|
| OBA-01 | Giriş Ağacı | x 4–45, y ≤ 20 | Doğuş (22, 20), **TreeEntrance** (34), Balbal1, Tuğ1, yanmış çadır 1, Ateş1, çit 1, gölcük; 4 ipucu yazısı | Sol kenar x 0–3 duvar. Sol kuyunun ağzı x 4–13 |
| OBA-02 | Kesik Kayın Tepesi | x 46–62, tepe y 18 | Kesik kayın + `LoreSpot` (`oba:kesik_kayin`), yankı "Kim kesti, kime verdi?", Tuğ2, Balbal2, **Kara Gölge ×1** | |
| OBA-03 | Yanmış Oba | x 63–83, y 20 | Çit 2, yanmış çadır 2–3, Ateş2, **Kara Gölge ×1** | 21 karoda tek düşman |
| OBA-04 | Gözcü Kulesi | x 84–112, y 20 | Tahta iskeleler: x 84–89 (y 17), x 91–95 (y 14), x 98–103 (y 14 ve y 17). **Kutas** (92, 14), **Abası Okçu ×1** (99, 14), **Kara Gölge ×2** (87, 105), Tuğ3, çadır 4, Ateş3, gölet, su birikintisi | Haritanın en yüksek yürünebilir yeri y 14 |
| OBA-05 | Kazıklı Tepe | x 113–133, tepe x 117–130 y 18 | Çit 3–5, **Kalkanlı Gölge ×1** (124), **Balta** (`PlantedAxe`, 126, 18) | |
| OBA-06 | Bozkır | x 134–171, y 20 | **Kara Kurt ×3** (138, 141, 144), Balbal3–4, gölet, yankı "Kaçan delirir, dönen kam olur", Tuğ4, Ateş4, **Boz At** ve kazığı, **TreeSteppe** (159) | Sağ kuyunun ağzı x 162–171 (tahta basamak x 166–167) |
| OBA-07 | Doğu Ucu | x 172–193, y 20 | Yalnızca `ExitToYazi` (186) | Kenar duvarı yok, Kurgan Yazısı'na açılır |
| OBA-08 | Sağ Kuyu | x 162–171, y 20–34 | Her üç satırda tahta basamak | Tünele iniş |
| OBA-09 | Doğu Tüneli | x 131–161, y 29–34 (zemin 35) | **Kara Gölge ×2** (143, 150), Mangal5, birikinti; x 136–139 y 33–34 taş blok | |
| OBA-10 | Ölümcül Çukurlar | x 113–135, y 27–34 | İki dipsiz çukur: **x 120–123** ve **x 128–130** (y 35'ten harita dibine y 65), Mangal4 (117) | Tavan x 116–132'de y 27'ye yükselir |
| OBA-11 | Taş Oda | x 76–112, y 27–34 | **Kara Kurt ×2** (83, 87), **Kalkanlı Gölge ×1** (103), **Abası Okçu ×1** (112), Balbal8–9, Mangal3, birikinti; x 92–95 y 33–34 taş blok | Tavan x 76–95'te y 27 |
| OBA-12 | Batı Tüneli | x 16–75, y 29–34 | **Kara Gölge ×1** (50), **Kalkanlı Gölge ×1** (60), Balbal5–7, Mangal1–2, birikintiler | Mezar odası kuyusu x 27–30 (y 35–41) |
| OBA-13 | Sol Kuyu ve Kısayol Kapısı | x 4–15, y 20–34 | `ShortcutGate` "kurgan" (15, 35), **yalnızca sağdan (tünelden)** açılır | Kuyuda tahta basamaklar (y 23, 26, 29, 32) |
| OBA-14 | Ata Odası | x 14–33, y 22–25 (zemin 26) | Ruh perdesi (19), mühür `ata_muhru` (23, 23), 2 yankı, Balbal13, **Kalkanlı Gölge ×1** (28), **ata tılsımı** `ata_odasi` (32) | Bedenden ayrılmanın öğretildiği yer |
| OBA-15 | Mezar Odası Önü | x 22–35, y 41–49 (zemin 50) | Tahta basamaklar (y 44, 47) | Kuyudan iniş sahanlığı, boş |
| OBA-16 | Albastı Arenası | x 36–71, y 41–54 (zemin 55) | Albastı, 3 mangal, `ExitDoor` | Duvarda Göktürk yazısı |
| OBA-17 | Mezar Koridoru | x 88–111, y 50–54 | `ExitToMezar` (108, 55) | Zaferle açılır |

- **Düşmanlar (18):** Kara Gölge 7, Kara Kurt 5, Kalkanlı Gölge 4, Abası Okçu 2. Boss: Albastı.
- **Tuzak:** Yok (yalnızca OBA-10'daki iki dipsiz çukur).
- **Eşya ve nesneler:** Kutas, Balta, ata tılsımı, Boz At + kazık, kesik kayın yazısı, 4 yankı, 2 mühür (`ata_muhru`, `boz_at`), ruh perdesi, kısayol kapısı, 2 ağaç, 6 su (2 gölet, 4 birikinti).
- **Boş ve zayıf alanlar:**
  - **OBA-07, x 172–193:** 22 karo düz bozkır, yalnızca geçit. Atlı varış yeri olduğu için açık kalmalı ama hiç işaret yok.
  - **Yeraltında büyük taş kütle, x 79–175, y 36–65:** Yaklaşık 97 × 30 karo. İçinde yalnızca iki ölüm çukuru var. Mezar odası x 22–78'e sıkışmış. İkinci bir yeraltı odası ya da çukurların dibinde gizli bir yer için en büyük yuva burası.
  - **Gökyüzü, y 0–13:** Yalnızca gözcü kulesi y 14'e uzanıyor. Kesik kayının (x 46–60) ve kazıklı tepenin üstü boş.
  - **OBA-03, x 63–83:** 21 karoda tek Kara Gölge var, hikâye işareti yok.
  - **OBA-15, x 22–35:** Boss öncesi sahanlık boş, ağaç da yok.
  - Bölgede hiç tuzak yok. Bu yalnızca Bölge 1'e özgü.

#### A.1.2 Kurgan Yazısı (bozkır geçidi 1)

| | |
|---|---|
| Sahne | `scenes/levels/yazi/kurgan_yazisi.tscn` |
| Boyut | 380 × 29 karo (y 17–45) = 6080 × 464 px; `sky_top` 0 |
| Saat / hava | Yıldızlı gece, Kuş Yolu; `yazi_gece`, ay açısı 30°, `deep_y` 400 px (y 25) |
| Boss | Yok |
| Bağlantılar | `oba_yazi`: `ExitToOba` (5, 20) → Oba · `yazi_orman`: `ExitToForest` (374, 20) → `kara_orman.tscn` `ExitToYazi` (ormandaki `YaziGate` yüzünden ormandan açılana kadar kapalı) |
| Dinlenme | `TreeKurgan` "kurgan_yazisi" (150, 20) |
| At | `HorseZone` merkez (3040, 252), 5952 × 150 px → **x 4–376**. Kazıklar `kurgan_bati` (16, 20), `kurgan_agac` (156, 20). Boz At (14, 20), `needs_seal = false` |

| Kimlik | Ad | Karo aralığı | İçindekiler | Not |
|---|---|---|---|---|
| KY-01 | Batı Kazığı | x 0–40, y 20 | `ExitToOba` (5), doğuş (9), Boz At (14), kazık `kurgan_bati` (16), Yılkı1 (40) | |
| KY-02 | Eski Tümsekler | x 41–99, y 20 | Tümsek x 60–68 (tepe y 18) + Balbal10 (65, 19), toygarlar (81) | 59 karoda tek tümsek |
| KY-03 | Zafer Yazıtı ve Balbal Dizisi | x 100–125, y 20 | Yazıt (`Stele` + `LoreSpot` `yazi:han_yazit`, 100), Balbal1–9 (103–122), yankı (114) | |
| KY-04 | Kurgan Ağacı | x 126–175, y 20 | **TreeKurgan** (150), kazık `kurgan_agac` (156) | x 126–149 ve x 157–175 boş |
| KY-05 | Gizli Kurgan Tümseği | x 176–202, tepe y 17 | Tümsek x 178–200; yankı (181), mühür `kurgan_kapagi` (185, 14), kapak taşı `KapakTasi` (188, 17); kuyu x 187–189 (y 17–25) | |
| KY-06 | Mezar Odası | x 176–214, y 26–29 (zemin 30) | **ata tılsımı** `kurgan_yazisi` (178), kemik yığını ×2, yankı (190), **Kalkanlı Gölge ×1** (196), **Yele Bağı** (205) | |
| KY-07 | Dromos | x 211–226, y 20–25, basamaklı (x 219–222 y 24, x 223–226 y 22) | `KurganGate` "kurgan_yazisi_kapi" (216, 26), **yalnızca soldan (içeriden)** açılır (`opens_from = -1`) | Yüzeye çıkış |
| KY-08 | Issız Oba | x 227–260, y 20 | Kerege (232), yankı (236), yanmış çadır (241) | |
| KY-09 | Doğu Düzlüğü | x 261–379, y 20 | Toygarlar (268), tümsek x 292–302 (tepe y 18) + Balbal11 (297), Yılkı2 (331), `ExitToForest` (374) | 113 karo |

- **Düşmanlar (1):** Kalkanlı Gölge 1 (yalnızca mezar odasında). Yüzeyde hiç düşman yok.
- **Eşya ve nesneler:** Yele Bağı, ata tılsımı, hanın yazıtı, 11 balbal, 4 yankı, kapak taşı + mühür, tek yönlü dromos kapısı, 2 kazık, 2 yılkı sürüsü, 2 toygar sürüsü.
- **Boş ve zayıf alanlar:**
  - **KY-09, x 261–373:** 113 karo düz. Tek tümsek ve tek balbal var, sürü ve kuşlar dekor. Haritanın en büyük boşluğu.
  - **KY-01/02, x 17–99:** 83 karo, tek tümsek, hiç hikâye işareti yok.
  - **KY-04, x 126–149 ve x 157–175:** Ağacın iki yanında 24 ve 19 karo boş.
  - **Yeraltı, y 30–45:** Mezar odası dışında tamamen dolu toprak (380 × 16 karo). Başka kurgan odaları için yer var.

#### A.1.3 Kara Orman (Bölge 2)

| | |
|---|---|
| Sahne | `scenes/levels/orman/kara_orman.tscn` |
| Boyut | 240 × 58 karo = 3840 × 928 px |
| Saat / hava | Alacakaranlık ve pus; `orman.tres` / `kok.tres`, ay açısı −35°, `deep_y` 480 px (y 30) |
| Boss | **Yelbegen** (`YelbegenArena`, (3104, 384) px = karo (194, 24)). `bounds` 640 × 384 px: **x 194–233, y 0–23, zemin y 24** (40 × 24 karo). Çıkış kapısı x 233.5; üç mangal |
| Bağlantılar | `mezar_orman`: `ExitToMezar` (4, 24) → Mezar Yolu · `yazi_orman`: `ExitToYazi` (3, 15), kayanın üstünde → Kurgan Yazısı · `orman_magara`: `ExitToMagara` (237, 24) → `tepegoz_magarasi.tscn` |
| Dinlenme | `TreeEdge` "orman_agzi" (22, 24), `TreeDeep` "orman_ici" (150, 24) |

Yüzey zemini y 24. x 45–60'ta y 22/20'ye, x 67–101'de y 20'ye yükselir. Kök geçidi y 29–36, kök tüneli y 34–42 (zemin 43).

| Kimlik | Ad | Karo aralığı | İçindekiler | Not |
|---|---|---|---|---|
| ORM-01 | Mağara Ağzı | x 0–18, y 24 | `ExitToOba` (4), mağara oyuğu x 4–12 y 19–23 (yazılı duvar), doğuş (9), Balbal1, mantar ×2, tahta basamaklar (x 13–16 y 18, x 15–18 y 21) | Sol duvar x 0–1 |
| ORM-02 | Kurgan Kapısı (kaya üstü) | x 2–12, y 15 | `ExitToYazi` (3, 15), `YaziGate` "yazi_kapisi" (9, 15), **yalnızca sağdan (ormandan)** açılır | |
| ORM-03 | Orman Ağzı Ağacı | x 19–40, y 24 | **TreeEdge** (22), gölet (33), kapan 1 (34), kütük 1, çamlar | |
| ORM-04 | Kapan ve Kurtlar | x 41–60, y 24→20 | **Kara Kurt ×2** (42, 45), kapan 2 (54), kütük 2, **Arçura ×1** (57) | |
| ORM-05 | Kazıklı Çukur | x 61–66, zemin y 23 | Kazık ×3 (62, 64, 66), çürük tahta ×2 (62, 65 y 20), mantar | |
| ORM-06 | Sallanan Kütükler ve Okçu Kulesi | x 67–101, y 20 | Kütük 1–2 (74, 81; çerçeve tepe y 12), kütük 3 + düğüm `kutuk_3` (99), kapan 3 (68), **Arçura ×1** (87), **Kara Gölge ×1** (90), okçu kulesi x 89–93 (y 16) + **Abası Okçu ×1** (91, 16) | |
| ORM-07 | İlk Kuyu | x 102–121, y 24; kuyu x 112–121 y 24–36 | **Kalkanlı Gölge ×1** (105), kapan 4 (108), kütük; kuyu ağzında tahta (y 26, x 112–116 ve x 119–121) | Kuyunun üstü atlanarak geçilir |
| ORM-08 | Kök Geçidi | x 81–119, y 29–36 (zemin 37) | Dipsiz çukur **x 94–103** (harita dibine), kök köprü + düğüm `kok_kopru` (99 / 93), düğümlü kütük 5 + `kutuk_5` (86), süreli düğüm `kok_perde` (107, `hold_time` 3.2), 2 yankı, mantarlar | İsteğe bağlı, yalnızca ruhla |
| ORM-09 | Perde Ardı | x 60–78, y 31–36 (zemin 37) | Ruh perdesi (80), **ata tılsımı** `kok_gecidi` (61), **Abası Okçu ×1** (64), **Kalkanlı Gölge ×1** (69), **Muska** (75), Balbal4–5, birikinti | x 79–80 y 31–32 lento, perde altında |
| ORM-10 | Kök Tüneli | x 110–165, y 34/37–42 (zemin 43) | Kazık çukuru **x 126–129** (zemin y 46, kazık ×2), kütük 4 + `kutuk_4` (134), kapan 7 (132), dipsiz çukur **x 144–152** + çürük tahta ×3, **Arçura ×2** (118, 140), **Kara Gölge ×1** (142), **Abası Okçu ×1** (154), **Kalkanlı Gölge ×1** (161), kütük ×3, mantarlar | Tavan x 127–142'de y 34 |
| ORM-11 | İkinci Kuyu | x 156–165, y 24–36 | Tahta basamaklar | Yüzeye çıkış |
| ORM-12 | Kurt Cebi | x 122–138, y 24 | **Kara Kurt ×3** (128, 133, 136), kapan 5–6, kütük 6 | Çıkmaz cep: doğusu kapı, batısı kuyu |
| ORM-13 | Kısayol Kapısı | x 139–143 | `ShortcutGate` "orman_kapisi" (141), **yalnızca sağdan** açılır; üstü harita tepesine kadar kaya | |
| ORM-14 | Orman İçi Ağacı | x 144–165, y 24 | **TreeDeep** (150), Balbal2, çamlar | |
| ORM-15 | Dikenli Duvar Önü | x 166–189, y 24 | Balbal3, kütük 10, kapan 8 (174), **Arçura ×1** (177), yankı (180), **dikenli duvar** (183), düğüm `diken` (187, 21), birikinti | |
| ORM-16 | Taş Geçit | x 190–193 | Kaya sütunu, geçit y 19–23 | |
| ORM-17 | Yelbegen'in Açıklığı | x 194–233, y 0–23 | Yelbegen, 3 mangal, Balbal6–7, gölet, çamlar | |
| ORM-18 | Mağara Yolu | x 234–238, y 19–23 | `ExitToMagara` (237) | Zaferle açılır |

- **Düşmanlar (18):** Kara Kurt 5, Arçura 5, Abası Okçu 3, Kalkanlı Gölge 3, Kara Gölge 2. Boss: Yelbegen.
- **Tuzaklar (23):** Kapan 8, kazık 5, çürük tahta 5, sallanan kütük 5 (3'ü düğümlü).
- **Eşya ve nesneler:** Muska, ata tılsımı, 6 mühür (`kok_kopru`, `kutuk_5`, `kok_perde` süreli, `kutuk_3`, `kutuk_4`, `diken`), ruh perdesi, kök köprü, dikenli duvar, 2 kapı, 3 yankı, 7 balbal, 6 su.
- **Boş ve zayıf alanlar:**
  - **Yeraltı, x 0–59 y 25–57** (60 × 33 karo) ve **x 166–239 y 25–57** (74 × 33 karo): Tamamen taş. Tünelin iki yanı da kullanılmıyor.
  - **ORM-15, x 166–182:** Boss önü düzlük, tek Arçura var.
  - **ORM-12, x 122–138:** Ödülsüz bir çıkmaz cep. Kısayol açılınca anlamı kalmıyor.
  - **Gökyüzü, y 0–11:** Yalnızca kütük çerçeveleri y 12'ye çıkıyor.

#### A.1.4 Tepegöz'ün Mağarası (Bölge 3)

| | |
|---|---|
| Sahne | `scenes/levels/magara/tepegoz_magarasi.tscn` |
| Boyut | 196 × 78 karo = 3136 × 1248 px |
| Saat / hava | Dağ eteği şafak (`dag.tres`), mağara `magara.tres`; `deep_y` 500 px (y 31) |
| Boss | **Tepegöz** (`TepegozArena`, (1616, 1152) px = karo (101, 72)). `bounds` 800 × 256 px: **x 101–150, y 56–71, zemin y 72** (50 × 16 karo). Ocak x 138, gölcük x 143, kınsız kılıç x 148.5 (y 62.6'da asılı), çıkış kapısı x 150.5 |
| Bağlantılar | `orman_magara`: `ExitToForest` (4, 24) → Kara Orman · `magara_yazi`: `ExitToYazi` (155, 72) → `ak_yazi.tscn` `ExitToCave` |
| Dinlenme | `TreeFold` "agil" (16, 24), `TreeCave` "magara_ici" (110, 54) |

Yüzey: dağ eteği x 0–98, batıdan doğuya y 24 → 26 → 28 → 30'a iner. Mağara ağzı x 99 (y 26–29). Üst mağara basamak basamak iner (y 30 → 33 → 36 → 39 → 42). Derin geçit y 48–53 (zemin 54), en altta Tepegöz'ün yatağı (zemin 72). Kayalık dağ kütlesi x 100–195 y 0–25.

| Kimlik | Ad | Karo aralığı | İçindekiler | Not |
|---|---|---|---|---|
| MAG-01 | Orman Çıkışı ve Ağıl | x 0–35, y 24 | `ExitToForest` (4), oyuk x 4–12 y 19–23, Balbal2, **TreeFold** (16), çit ×2, kemik ×2, yanmış çadır | Sol uçta x 0–12 yalçın kaya |
| MAG-02 | Ağıl Kuyusu | x 36–39, y 24–61 | Tahta basamaklar; derin geçidi (y 48–53) keser, dibi alt yol (y 62) | Kısayol kuyusu |
| MAG-03 | Kayalık Yamaç | x 40–98, y 24→30 | **Kara Kurt ×2** (48, 53; y 26), kemik, kaya x 64–67 (y 25) + **Abası Okçu ×1** (65), **Kara Gölge ×1** (86), **Kalkanlı Gölge ×1** (93), Balbal1 (96) | Çukurlar x 59–63 ve x 68–72 (y 28) |
| MAG-04 | Mağara Ağzı | x 99–126, y 26–31 (zemin 30 / 33) | **Kazancı ×1** (120, 33), kemik | |
| MAG-05 | Sarkıt İnişi | x 127–140, zemin y 36 | Sarkıt 1 (133) | |
| MAG-06 | Kemik Odası | x 141–160, zemin y 39 | Kemik ×2, mangal, **Kalkanlı Gölge ×1** (150), sarkıt 2 (150), **demir kuyak** (`FallenKuyak`, 159) | |
| MAG-07 | Alt Basamak ve İniş Kuyusu | x 161–186, zemin y 42; kuyu x 183–186 y 42–47 | Kemik, **Kara Gölge ×1** (170), birikinti | |
| MAG-08 | Derin Geçidin Doğusu | x 167–190, y 48–53 (zemin 54) | Mangal (172), sarkıt 3 (175), **Kazancı ×1** (178) | |
| MAG-09 | Kemik Köprü | x 158–166 | Dipsiz yarık (y 54'ten harita dibine), çürük tahta ×3 (159, 162, 165), sarkıt 4–5 (151, 155) | |
| MAG-10 | Okçu Kayası | x 128–157, y 42/48–53 | Kaya x 130–134 (tepe y 51) + **Abası Okçu ×1** (132), kemik | Tavan x 128–146'da y 42 |
| MAG-11 | Mağara Ağacı | x 100–127, zemin y 54 | **TreeCave** (110), birikinti, **Kalkanlı Gölge ×1** (122); dar kuyu x 98–100 (y 54–71) | Tavan x 92–114'te y 44 |
| MAG-12 | Batı Geçidi | x 66–97, zemin y 54 | Mangal (94), yankı "Aşağıda tek göz uyur" (95), kemik (88), sarkıt 6–7 (86, 71), **Kara Gölge ×1** (80) | |
| MAG-13 | Kazıklı Çukur ve Kapı | x 40–65, zemin y 54 | Kazıklı çukur **x 62–65** (y 57, kazık ×2), mangal (56), **Kalkanlı Gölge ×1** (50), `ShortcutGate` "magara_kapisi" (41), **yalnızca sağdan (içeriden)** açılır | |
| MAG-14 | Dar Yarık | x 14–35, y 48–53 | Dar yarık `rock_crack` (30, yalnızca ruh geçer), yankı (27), düğüm `kaya_tikaci` (20, 51), kemik | İsteğe bağlı |
| MAG-15 | Alt Yol | x 14–35, y 58–61 (zemin 62) | Kaya tıkacı (33, `roll_distance` −60), **ata tılsımı** `magara_yarigi` (17), **Kara Gölge ×1** (24), kemik | Ruhla açılır |
| MAG-16 | Tepegöz'ün Yatağı | x 101–150, y 56–71 | Tepegöz, ocak ve kızgın şiş, gölcük, kınsız kılıç ve düğümü, mangal, kemik ×2 | |
| MAG-17 | Doğu Tüneli | x 151–156, y 68–71 | `ExitToYazi` (155) | Zaferle açılır |

- **Düşmanlar (14):** Kara Gölge 4, Kalkanlı Gölge 4, Kara Kurt 2, Abası Okçu 2, Kazancı 2. Boss: Tepegöz.
- **Tuzaklar (12):** Sarkıt 7, çürük tahta 3, kazık 2.
- **Eşya ve nesneler:** Demir kuyak, ata tılsımı, Peri Yüzüğü (boss ödülü), kınsız kılıç (arenada), dar yarık, kaya tıkacı + mühür, kapı, 2 yankı, 13 kemik yığını, 5 mangal, 3 su.
- **Boş ve zayıf alanlar:**
  - **Dağ kütlesi, x 100–195 y 0–25:** 96 × 26 karo dolu toprak. Dağ eteğinin "tepesi" yok.
  - **Doğu kaya, x 167–195 y 54–77**, ve **batı alt kaya, x 0–99 y 62–77** (alt yol dışında): Tamamen taş.
  - **MAG-08, x 167–190:** Derin geçidin girişinde tek Kazancı var.
  - **MAG-03, dağ eteği x 40–98:** 59 karo yamaçta yalnızca hayvanlar ve iki gölge var, hiç hikâye işareti yok. Bölüm "çoban ağılı" diye anılıyor ama ağılda yankı yok.
  - **MAG-07:** Kuyu öncesi basamakta yalnızca bir Kara Gölge var.

#### A.1.5 Ak Yazı (bozkır geçidi 2)

| | |
|---|---|
| Sahne | `scenes/levels/yazi/ak_yazi.tscn` |
| Boyut | 380 × 41 karo = 6080 × 656 px |
| Saat / hava | Sabah sisi; `yazi_sabah`, ay (güneş) açısı −55°, `deep_y` 100000 (yeraltı yok) |
| Boss | Yok |
| Bağlantılar | `magara_yazi`: `ExitToCave` (6, 20) → Mağara. Doğu ucunda **kök kapısı** (`RootGate`, 367, 20): `LevelExit` değil, dekor + `LoreSpot` `yazi:kok_kapisi`. Bölge 4 için ayrılmış |
| Dinlenme | `TreeRoot` "ak_yazi" (325, 20) |
| At | `HorseZone` x 4–376; kazıklar `ak_bati` (18, 20), `ak_dogu` (331, 20); Boz At (16, 20) |

| Kimlik | Ad | Karo aralığı | İçindekiler | Not |
|---|---|---|---|---|
| AY-01 | Mağara Ağzı ve Batı Kazığı | x 0–40, y 20 | Taş saçak x 0–15 (y 0–19), `ExitToCave` (6), doğuş (11), Boz At, kazık `ak_bati` (18) | |
| AY-02 | Batı Düzlüğü | x 41–110, y 20 | Yılkı1 (50), toygarlar (81), yankı (103) | 70 karo |
| AY-03 | Hendek | x 111–118, zemin y 23 | Boş | Batı duvarı 3, doğu duvarı 4 karo (64 px). Zıplama yüksekliği 56 px (`jump_height`); doğu duvarına yaya çıkamaz |
| AY-04 | Sırt ve Issız Oba | x 119–150, y 19 | Tuğ (125), kerege (132), **kırık tamga** (136) | Yalnızca dörtnalda atlanır |
| AY-05 | Orta Düzlük | x 151–260, y 20 | Yankı (187), Yılkı2 (231) | 110 karo |
| AY-06 | Balballar | x 261–300, y 20 | Balbal1–2 (268, 271), toygarlar (275) | |
| AY-07 | Kök Ağacı | x 301–345, y 20 | **TreeRoot** (325), kazık `ak_dogu` (331) | |
| AY-08 | Kök Kapısı | x 346–379, y 20 | Kök kapısı + yazı (367), doğu duvarı x 376–379 | Kapalı |

- **Düşmanlar:** Yok.
- **Eşya ve nesneler:** Kırık tamga, 2 yankı, 2 balbal, kök kapısı yazısı, 2 kazık, 2 sürü, 2 kuş sürüsü.
- **Boş ve zayıf alanlar:**
  - **AY-05, x 151–260:** 110 karo düz, yalnızca bir yankı.
  - **AY-02, x 19–102:** 84 karo, yalnızca sürüler.
  - **x 276–320:** Balballarla ağaç arasında 45 karo boş.
  - **Yeraltı, y 21–40:** Tamamen toprak (380 × 20 karo). Ak Yazı'nın hiç yeraltı yok.
  - Haritada hiç düşman, tuzak, takı ve ata tılsımı yok.

---

### A.2 Bütün eşyalar

| Tür | Eşya | Nerede / nasıl | Olasılık |
|---|---|---|---|
| Silah | **Kılıç** (`sword.tres`, `kilic`) | Başlangıç | — |
| Silah | **Balta** (`axe.tres`, `balta`) | Oba, OBA-05 kazıklı tepe, `PlantedAxe` (126, 18) | Kesin |
| Silah | **Mızrak** (`spear.tres`, `mizrak`) | Kalkanlı Gölge düşürür | 0.12 |
| Silah | Yay | CLAUDE.md §4'te var, **veride yok** | — |
| Zırh | **Kürk yakalı kaftan** (savunma 0, hafif) | Başlangıç | — |
| Zırh | **Keçe aba** (0.08, hafif, ok savunması 0.4) | Abası Okçu düşürür | 0.12 |
| Zırh | **Gölge zırhı** (0.16, orta, `rip_cost_scale` 0.6) | Kalkanlı Gölge düşürür | 0.10 |
| Zırh | **Demir kuyak** (0.30, ağır) | Mağara, MAG-06 kemik odası (159, 39) | Kesin |
| Takı | **Kutas** (kritik +0.5, öldürme +6 Tin) | Oba, OBA-04 gözcü kulesi tepesi (92, 14) | Kesin |
| Takı | **Muska** (boş beden savunması 0.5) | Orman, ORM-09 perde ardı (75, 37) | Kesin |
| Takı | **Yele Bağı** (`ride_guard` 1) | Kurgan Yazısı, KY-06 mezar odası (205, 30) | Kesin |
| Takı | **Peri Yüzüğü** (silah savunması 0.25, ruhu kapatır) | Tepegöz'ün ödülü (`taki:peri_yuzugu`) | Kesin |
| Sarf | **Kımız tulumu** | Başlangıç, 3 yudum (`FlaskComponent.max_charges`), ağaçta dolar | — |
| Tılsım | **Ata tılsımı** ×4 (Tin kalıcı artar) | `ata_odasi` (Oba OBA-14), `kok_gecidi` (Orman ORM-09), `magara_yarigi` (Mağara MAG-15), `kurgan_yazisi` (Kurgan KY-06). Dördü de ruh mekaniğinin ardında | Kesin |
| Hikâye | **Kırık tamga** (`GoodsData`) | Ak Yazı, AY-04 sırt (136, 19) | Kesin |
| Görev (envantere girmez) | Kınsız kılıç, kızgın şiş | Tepegöz arenası | — |
| Okunan yerler | Kesik kayın (`oba:kesik_kayin`), hanın yazıtı (`yazi:han_yazit`), kök kapısı (`yazi:kok_kapisi`) | `LoreSpot` | — |

Bossların kendisi eşya düşürmez: Albastı 500 Kut, Yelbegen 900 Kut, Tepegöz 1200 Kut + Peri Yüzüğü.

### A.3 Düşmanlar

| Düşman | Can / Kut | Bölgeler (adet) | Toplam | Düşürdükleri |
|---|---|---|---|---|
| Kara Gölge | 80 / 40 (varsayılan) | Oba 7, Orman 2, Mağara 4 | **13** | — |
| Kara Kurt | 40 / 25 | Oba 5, Orman 5, Mağara 2 | **12** | — |
| Kalkanlı Gölge | 90 / 60 | Oba 4, Orman 3, Mağara 4, Kurgan Yazısı 1 | **12** | Mızrak 0.12, Gölge zırhı 0.10 |
| Abası Okçu | 45 / 35 | Oba 2, Orman 3, Mağara 2 | **7** | Keçe aba 0.12 |
| Arçura | 110 / 70 | Orman 5 | **5** | — |
| Kazancı | 115 / 60 | Mağara 2 | **2** | — |
| Gölge Klon | 1 / 0 | Albastı çağırır | — | — |
| **Albastı** (boss) | 560 / 500 | Oba | 1 | — |
| **Yelbegen** (boss) | 780 / 900 | Orman | 1 | — |
| **Tepegöz** (boss) | 820 / 1200 | Mağara | 1 | Peri Yüzüğü (ödül) |

Toplam **51** sıradan düşman: Oba 18, Orman 18, Mağara 14, Kurgan Yazısı 1, Ak Yazı 0. Kara Gölge, Kara Kurt, Kalkanlı Gölge ve Abası Okçu üç bölgede de tekrar ediyor. Bölgeye özgü düşman yalnızca iki tane: Arçura (Orman) ve Kazancı (Mağara). Üç düşmanın düşürdüğü bir şey var, üçü de Bölge 1 düşmanı.

### A.4 Bağlantı diyagramı

Kenarlar: `-->` normal yol · `-.->|tek yön|` yalnızca bir yandan açılan kapı (ok, açılan yandan öteye) · `==>|ruh|` ruhla açılan · `-->|boss sonrası|` zaferle açılan (kızıl, kalın) · `-.-|at|` atlı geçiş ve Kazık Yolu · `<-->|exit_id|` bölgeler arası `LevelExit`.

```mermaid
flowchart LR
    subgraph OBA["Yağmalanmış Oba"]
        OBA_01["OBA-01 Giriş Ağacı"]
        OBA_02["OBA-02 Kesik Kayın Tepesi"]
        OBA_03["OBA-03 Yanmış Oba"]
        OBA_04["OBA-04 Gözcü Kulesi"]
        OBA_05["OBA-05 Kazıklı Tepe"]
        OBA_06["OBA-06 Bozkır"]
        OBA_07["OBA-07 Doğu Ucu"]
        OBA_08["OBA-08 Sağ Kuyu"]
        OBA_09["OBA-09 Doğu Tüneli"]
        OBA_10["OBA-10 Ölümcül Çukurlar"]
        OBA_11["OBA-11 Taş Oda"]
        OBA_12["OBA-12 Batı Tüneli"]
        OBA_13["OBA-13 Sol Kuyu ve Kapı"]
        OBA_14["OBA-14 Ata Odası"]
        OBA_15["OBA-15 Mezar Odası Önü"]
        OBA_16["OBA-16 Albastı Arenası"]
        OBA_17["OBA-17 Mezar Koridoru"]
        MEZ["Mezar Yolu (ayrı sahne)"]
    end
    subgraph KY["Kurgan Yazısı"]
        KY_01["KY-01 Batı Kazığı"]
        KY_02["KY-02 Eski Tümsekler"]
        KY_03["KY-03 Balbal Dizisi"]
        KY_04["KY-04 Kurgan Ağacı"]
        KY_05["KY-05 Gizli Kurgan Tümseği"]
        KY_06["KY-06 Mezar Odası"]
        KY_07["KY-07 Dromos"]
        KY_08["KY-08 Issız Oba"]
        KY_09["KY-09 Doğu Düzlüğü"]
    end
    subgraph ORM["Kara Orman"]
        ORM_01["ORM-01 Mağara Ağzı"]
        ORM_02["ORM-02 Kurgan Kapısı"]
        ORM_03["ORM-03 Orman Ağzı Ağacı"]
        ORM_04["ORM-04 Kapan ve Kurtlar"]
        ORM_05["ORM-05 Kazıklı Çukur"]
        ORM_06["ORM-06 Sallanan Kütükler"]
        ORM_07["ORM-07 İlk Kuyu"]
        ORM_08["ORM-08 Kök Geçidi"]
        ORM_09["ORM-09 Perde Ardı"]
        ORM_10["ORM-10 Kök Tüneli"]
        ORM_11["ORM-11 İkinci Kuyu"]
        ORM_12["ORM-12 Kurt Cebi"]
        ORM_13["ORM-13 Kısayol Kapısı"]
        ORM_14["ORM-14 Orman İçi Ağacı"]
        ORM_15["ORM-15 Dikenli Duvar Önü"]
        ORM_16["ORM-16 Taş Geçit"]
        ORM_17["ORM-17 Yelbegen'in Açıklığı"]
        ORM_18["ORM-18 Mağara Yolu"]
    end
    subgraph MAG["Tepegöz'ün Mağarası"]
        MAG_01["MAG-01 Orman Çıkışı ve Ağıl"]
        MAG_02["MAG-02 Ağıl Kuyusu"]
        MAG_03["MAG-03 Kayalık Yamaç"]
        MAG_04["MAG-04 Mağara Ağzı"]
        MAG_05["MAG-05 Sarkıt İnişi"]
        MAG_06["MAG-06 Kemik Odası"]
        MAG_07["MAG-07 Alt Basamak ve Kuyu"]
        MAG_08["MAG-08 Derin Geçidin Doğusu"]
        MAG_09["MAG-09 Kemik Köprü"]
        MAG_10["MAG-10 Okçu Kayası"]
        MAG_11["MAG-11 Mağara Ağacı"]
        MAG_12["MAG-12 Batı Geçidi"]
        MAG_13["MAG-13 Kazıklı Çukur ve Kapı"]
        MAG_14["MAG-14 Dar Yarık"]
        MAG_15["MAG-15 Alt Yol"]
        MAG_16["MAG-16 Tepegöz'ün Yatağı"]
        MAG_17["MAG-17 Doğu Tüneli"]
    end
    subgraph AY["Ak Yazı"]
        AY_01["AY-01 Batı Kazığı"]
        AY_02["AY-02 Batı Düzlüğü"]
        AY_03["AY-03 Hendek"]
        AY_04["AY-04 Sırt ve Issız Oba"]
        AY_05["AY-05 Orta Düzlük"]
        AY_06["AY-06 Balballar"]
        AY_07["AY-07 Kök Ağacı"]
        AY_08["AY-08 Kök Kapısı (kapalı)"]
    end
    KAZIK(("Kazık Yolu"))

    %% Zaferle açılanlar (linkStyle 0-2)
    OBA_16 -->|"boss sonrası"| OBA_17
    ORM_17 -->|"boss sonrası"| ORM_18
    MAG_16 -->|"boss sonrası"| MAG_17

    %% Yağmalanmış Oba
    OBA_01 --> OBA_02 --> OBA_03 --> OBA_04 --> OBA_05 --> OBA_06 --> OBA_07
    OBA_06 --> OBA_08 --> OBA_09 --> OBA_10 --> OBA_11 --> OBA_12
    OBA_12 -.->|"tek yön"| OBA_13
    OBA_01 --> OBA_13
    OBA_13 ==>|"ruh"| OBA_14
    OBA_12 --> OBA_15 --> OBA_16

    %% Kurgan Yazısı
    KY_01 --> KY_02 --> KY_03 --> KY_04 --> KY_05 --> KY_08 --> KY_09
    KY_05 ==>|"ruh"| KY_06
    KY_06 --> KY_07
    KY_07 -.->|"tek yön"| KY_08

    %% Kara Orman
    ORM_01 --> ORM_03 --> ORM_04 --> ORM_05 --> ORM_06 --> ORM_07
    ORM_01 --> ORM_02
    ORM_07 --> ORM_12
    ORM_07 --> ORM_10
    ORM_10 --> ORM_08
    ORM_08 ==>|"ruh"| ORM_09
    ORM_10 --> ORM_11 --> ORM_14
    ORM_14 -.->|"tek yön"| ORM_13
    ORM_13 --> ORM_12
    ORM_14 --> ORM_15
    ORM_15 ==>|"ruh"| ORM_16
    ORM_16 --> ORM_17

    %% Tepegöz'ün Mağarası
    MAG_01 --> MAG_03 --> MAG_04 --> MAG_05 --> MAG_06 --> MAG_07 --> MAG_08
    MAG_08 --> MAG_09 --> MAG_10 --> MAG_11 --> MAG_12 --> MAG_13
    MAG_13 -.->|"tek yön"| MAG_02
    MAG_01 --> MAG_02
    MAG_02 ==>|"ruh"| MAG_14
    MAG_14 ==>|"ruh (kaya tıkacı)"| MAG_15
    MAG_11 --> MAG_16

    %% Ak Yazı
    AY_01 --> AY_02 --> AY_03
    AY_03 -.-|"at (dörtnal)"| AY_04
    AY_04 --> AY_05 --> AY_06 --> AY_07 --> AY_08

    %% Bölgeler arası geçitler
    OBA_07 <-->|"oba_yazi"| KY_01
    OBA_17 <-->|"oba_mezar"| MEZ
    MEZ <-->|"mezar_orman"| ORM_01
    KY_09 <-->|"yazi_orman"| ORM_02
    ORM_18 <-->|"orman_magara"| MAG_01
    MAG_17 <-->|"magara_yazi"| AY_01

    %% Kazık Yolu (at bulunmuşsa)
    OBA_06 -.-|"at"| KAZIK
    KY_01 -.-|"at"| KAZIK
    KY_04 -.-|"at"| KAZIK
    AY_01 -.-|"at"| KAZIK
    AY_07 -.-|"at"| KAZIK

    linkStyle 0,1,2 stroke:#b0283c,stroke-width:3px
    classDef boss fill:#3a1020,stroke:#b0283c,color:#f0e6d0
    classDef gizli fill:#132a3a,stroke:#6aa8d8,color:#e0f0ff
    classDef kapali fill:#222,stroke:#888,stroke-dasharray:4 3,color:#bbb
    class OBA_16,ORM_17,MAG_16 boss
    class OBA_14,KY_06,ORM_09,MAG_14,MAG_15 gizli
    class AY_08 kapali
```

Diyagramın notları:
- `ORM-02` kapısı (`yazi_kapisi`) ormandan açılır. Kurgan Yazısı'ndan gelen alp, kapı açılana kadar kayanın batı ucunda (x 2–8) kalır. `KY_09 <--> ORM_02` kenarı bu yüzden ilk gidişte geri dönmekle sonuçlanır.
- `ORM-08` içindeki kök köprü ve düğümlü kütük de ruhla açılır. Diyagramda yalnızca perde (`ORM_08 ==> ORM_09`) gösterildi.
- Kazık Yolu Kara Orman'a ve Mağara'ya uğramaz. Ak Yazı'ya kazıkla gitmek için önce `ak_bati` ya da `ak_dogu` kazığına dokunmak gerekir.

### A.5 Genel gözlemler

**Ölçüler**

| Bölüm | Karo | Piksel | Ekran (480 × 270) | Sıradan düşman | 100 karo genişliğe düşen |
|---|---|---|---|---|---|
| Yağmalanmış Oba | 194 × 66 | 3104 × 1056 | 6.5 × 3.9 | 18 | 9.3 |
| Kurgan Yazısı | 380 × 29 | 6080 × 464 | 12.7 × 1.7 | 1 | 0.3 |
| Kara Orman | 240 × 58 | 3840 × 928 | 8.0 × 3.4 | 18 | 7.5 |
| Tepegöz'ün Mağarası | 196 × 78 | 3136 × 1248 | 6.5 × 4.6 | 14 | 7.1 |
| Ak Yazı | 380 × 41 | 6080 × 656 | 12.7 × 2.4 | 0 | 0 |

İki bozkır geçidi, üç savaş bölgesinin toplam genişliğine (630 karo) yakın (760 karo), ama içlerinde yalnızca 1 düşman var.

**Dinlenme ağaçları** (8 tane; yatay karo uzaklığı, yürünen yol değil)
- Oba: giriş 34 → bozkır 159 (**125**). Bozkır ağacından Kurgan ağacına 27 + 145 = **172**.
- Kurgan Yazısı: tek ağaç (150). Oradan ormanın ilk ağacına 224 + yaklaşık 19 = **~243**. Arada Kazık Yolu da yok, bu en uzun ağaçsız atlı yol.
- Kara Orman: orman ağzı 22 → orman içi 150 (**128**, ama yol kök tünelinden geçer). Orman içinden Yelbegen'e **44**.
- Mağara: ağıl 16 → mağara içi 110 (yatayda **94**, ama yol x 186'ya kadar gidip geri döner: yaklaşık **246 karo** ve 30 karo iniş). Mağara içinden Tepegöz'e yaklaşık 12 karo + 18 karo iniş.
- Mağara içi ağacından Ak Yazı'nın tek ağacına: 45 + 319 = **~364**. Dünyadaki en uzun ağaçsız yol bu. Ama savaş yok ve batı kazığı (x 18) var.
- Boss'a en yakın ağaç: Albastı (kısayol açıksa giriş ağacından yaklaşık 25 karo yatay + 35 karo iniş; açık değilse bütün halka), Yelbegen 44, Tepegöz yaklaşık 12 + 18 iniş.

**Düşman yoğunluğu ve çeşitliliği**
- 51 düşmanın 37'si (%73) dört ortak türden: Kara Gölge, Kara Kurt, Kalkanlı Gölge, Abası Okçu. Mağara'da 14 düşmandan yalnızca 2'si bölgeye özgü (Kazancı).
- Kalkanlı Gölge her ata tılsımı odasında ya da yanında: OBA-14, ORM-09, KY-06. MAG-15'te bunun yerine Kara Gölge var. Ödül odalarının hepsi "ruh + Kalkanlı Gölge" kalıbında.
- Oba'nın kurgan tünelinde 8 düşman var; Orman'da en yoğun yer kök tüneli (5).

**Tekrar eden oda tipleri**
- **Kuyu iniş:** Oba 3 (sol, sağ, mezar), Orman 2, Mağara 3 (ağıl, iniş kuyusu, dar kuyu), Kurgan 1. Hepsi 3 satırda bir tahta basamaklı dikey kuyu.
- **Dipsiz çukur + çürük tahta:** Oba 2 çukur, Orman 2 (kök geçidi, kök tüneli), Mağara 1 (kemik köprü).
- **Kazıklı çukur:** Orman 2, Mağara 1. Hepsi 4–6 karo genişliğinde, 3 karo derinlikte.
- **Tek yönlü kısayol kapısı:** 5 tane (`kurgan`, `orman_kapisi`, `yazi_kapisi`, `magara_kapisi`, `kurgan_yazisi_kapi`). Hepsi sağdan açılıyor, yalnızca dromos kapısı soldan.
- **Ruh ödül odası:** Perde/yarık/kapak → Kalkanlı Gölge → ata tılsımı (4 kez), yanında çoğu zaman bir takı.
- **Arena:** Üçü de düz zeminli dikdörtgen (35 × 14, 40 × 24, 50 × 16 karo), soldan girilip sağdan zaferle çıkılıyor.

**Bozkırların düzlüğü** (yüzey yüksekliği, x'e göre; y küçüldükçe yüksek)
- **Kurgan Yazısı:** x 0–59 y 20 · x 60–61 y 19 · x 62–66 **y 18** · x 67–68 y 19 · x 69–177 y 20 · x 178–179 y 19 · x 180–182 y 18 · x 183–187 **y 17** · x 188–189 kuyu (zemin y 30) · x 190–195 y 17 · x 196–198 y 18 · x 199–200 y 19 · x 201–218 y 20 · x 219–222 y 24 ve x 223–226 y 22 (dromos ağzı) · x 227–291 y 20 · x 292–293 y 19 · x 294–300 **y 18** · x 301–302 y 19 · x 303–379 y 20. Toplam: 380 karonun **329'u (%87) tam y 20**. En yüksek fark 3 karo (48 px). Üç tümseğin genişliği 9, 23 ve 11 karo.
- **Ak Yazı:** x 0–15 taş saçak · x 16–110 y 20 · x 111–118 **hendek, y 23** · x 119–150 **sırt, y 19** · x 151–375 y 20 · x 376–379 taş duvar. Toplam: 360 yürünür karonun **320'si (%89) tam y 20**. Tek yükselti 1 karo, tek çukur 3 karo.
- İki geçitte de x 151–260 (Ak Yazı) ve x 227–291 / x 303–379 (Kurgan) gibi 65–110 karoluk kesintisiz düz şeritler var. Atlı dörtnal için iyi, ama gözün tutunacağı yer yok.

**Başka gözlemler**
- Bölge 1'de tuzak yok. Orman 23, Mağara 12 tuzakla geliyor.
- Ruh mühürleri: Oba 2, Orman 6, Mağara 1 (+ arenadaki kılıç düğümü), Kurgan 1, Ak Yazı 0. Mekanik ormanda yoğunlaşıp mağarada seyreliyor.
- Yankılar (15): Oba 4, Orman 3, Mağara 2, Kurgan 4, Ak 2. Kara Orman yüzeyinde (ORM-01…07) hiç yankı yok. Üçü de kök geçidinde ve dikenli duvarda.
- Su: Oba 6, Orman 6, Mağara 3. Hepsi dekor (gölet ve birikinti), hiçbiri oynanışa girmiyor.
- Ak Yazı'nın doğu ucu (kök kapısı, x 367) Bölge 4'e açılmayı bekliyor. Bayterek'e giden yol şimdilik burada bitiyor.

---

## Bölüm B — Tasarım (Aralık 2026)

Araştırma `docs/arastirma_dunya.md` (web) ve `docs/kaynak_notlari/` (kitaplar) içindedir. Her önerinin yanında **yer** (harita ve oda yuvası), **sistem** (kullandığı mevcut sistem ya da gereken yeni sistem) ve **kaynak** yazılıdır. Kaynak kısaltmaları `docs/kaynakca.md` ile aynıdır; oyuna giren her unsur uygulanırken kaynakçaya taşınır.

**Teknik ölçüler (tasarımın sınırı):** Karo 16 px; eğim karosu yok, her yükselti bir basamaktır. Yaya zıplama 56 px (3 karo), atlı zıplama yaklaşık 58 px ama dörtnalda (240 px/s) yaklaşık 10 karo uzağa düşer; yaya yaklaşık 5 karo. Ruh ipi 210 px (13 karo). Ekran 30 × 17 karo.

### B.0 Dünya yapısı

**Karar:** Mevcut zincir korunur, sonuna iki savaş bölgesi ve bir bozkır eklenir; dünyanın iki ucu Tamu'da birbirine bağlanır. Böylece yolculuk hikâyeyi izler (bozkır → orman → dağ → Bayterek'in dalları → kökün dibi → Tamu) ve son bölge oyuncuyu başladığı yere, hanın kurganının altına geri getirir.

| # | Bölge | Tür | Saat | Boss / mini boss | Değişiklik |
|---|---|---|---|---|---|
| 1 | Yağmalanmış Oba | savaş | gece | Albastı / **Balbal Beyi** | Korunur. Taş kütlenin içine gizli oda (B.2) |
| Y1 | Kurgan Yazısı | bozkır | yıldızlı gece | **Siyah Tilki** (kurtarılan tutsak, OT-58) | Arazi yeniden: sırtlar, hendekler, sapaklar (B.3) |
| 2 | Kara Orman | savaş | alacakaranlık | Yelbegen / **Ulu Arçura** | Korunur, düşman karışımı bölgeselleşir |
| 3 | Tepegöz'ün Mağarası | savaş | şafak / mağara | Tepegöz / **Aşçıbaşı** | Korunur, Kazancı ailesi büyür |
| Y2 | Ak Yazı | bozkır | sabah sisi | — | Arazi yeniden; yaya yolu açılır |
| 4 | **Bayterek'in Dalları** | savaş, dikey | öğle | Kara Kuş / **Tuğrul** | Yeni. Ak Yazı'nın kök kapısından girilir |
| Y3 | **Yer Ucu** | bozkır | kararmış gün | — | Yeni. Kökün doğusu, "yerin bittiği yer" |
| 5 | **Tamu** | savaş, katlı | günsüz | Erlik Han / **Yutpa**, **Temir Kan** | Yeni. Üst katı Oba'nın altına çıkar |

Neden böyle:
- **Savaş ↔ bozkır dönüşümü** korunur: 1 · Y1 · 2 · 3 · Y2 · 4 · Y3 · 5. (2 ile 3 arasında bozkır yok; dağ eteği kısa ve kuyulu kalır, bu kural CLAUDE.md'de zaten var.)
- **Bayterek'e dışarıdan girilir, kökten çıkılır.** Kam göğe ağacın basamaklarından çıkar (İnan s. 103, 106); Kara Kuş yeneni yutup yeryüzüne taşır (Ögel M1 s. 546–547). Kara Kuş yenilince alp'i köke, Yer Ucu'na bırakır. Ağaca geri dönüş Kazık Yolu ile olur.
- **Yer Ucu:** Yer Kara Alp "yerin bittiği yerde" oturur, yeraltı orada başlar (Ögel M2 s. 265). Kökün çevresindeki kararmış düzlük atla geçilir; doğu ucundaki uçurumun dibinde ata mağarası ve Tamu'nun ağzı vardır (Ergenekon motifi, Esin s. 169; Ögel M1 s. 61–63).
- **Tamu ↔ Oba kısayolu:** Tamu'nun üst katından çıkan tek yönlü kapı, Oba'nın taş kütlesindeki gizli odaya (B.2, `OBA-18`) açılır. Hanın kurganı Tamu'nun üstündedir; oyuncu son bölgede ilk bölgenin altına çıkar ("eve dönüş" anı, araştırma ilke 1-2).
- Kazık Yolu'na `bayterek_kok` (Ak Yazı kök kapısı önü) ve `yer_ucu` kazıkları eklenir.

```mermaid
flowchart LR
    OBA["1 Yağmalanmış Oba"] -->|oba_yazi| KY["Y1 Kurgan Yazısı"]
    KY -->|yazi_orman| ORM["2 Kara Orman"]
    ORM -.->|"yazi_kapisi (tek yön)"| KY
    OBA -->|"oba_mezar (Albastı sonrası)"| MEZ["1b Mezar Yolu"]
    MEZ -->|mezar_orman| ORM
    ORM -->|"orman_magara (Yelbegen sonrası)"| MAG["3 Tepegöz'ün Mağarası"]
    MAG -->|"magara_yazi (Tepegöz sonrası)"| AY["Y2 Ak Yazı"]
    AY -->|yazi_bayterek| B4["4 Bayterek'in Dalları"]
    B4 ==>|"Kara Kuş taşır (boss sonrası)"| YU["Y3 Yer Ucu"]
    AY -.-|"kök yolu (Kara Kuş sonrası açılır)"| YU
    YU -->|yer_tamu| T["5 Tamu"]
    KZ(("Kazık Yolu")) -.-|at| OBA
    KZ -.-|at| KY
    KZ -.-|at| AY
    KZ -.-|at| YU
    linkStyle 3,4,5,7 stroke:#c04036
```

### B.1 Bölgeye özgü düşmanlar

İlke: her bölgenin kendi ailesi olsun; ortak dört tür (Kara Gölge, Kara Kurt, Abası Okçu, Kalkanlı Gölge) hikâyedeki yerlerine çekilsin. Kara Gölgeler hanın zaferlerinin balbal ruhlarıdır (CLAUDE.md §2; Esin s. 165–167): kurgan ve oba çevresinde kalırlar. Kurtlar bozkırda ve orman kıyısında, okçular obada ve ormanda.

| Bölge | Kalan ortaklar | Yeni / bölgeye özgü | Çıkan |
|---|---|---|---|
| Oba, Kurgan Yazısı | Kara Gölge, Kalkanlı Gölge, Kara Kurt, Abası Okçu | **Üzüt**, **Azgın Ocak İyesi**; mini boss **Balbal Beyi**, **Siyah Tilki** | — |
| Kara Orman | Kara Kurt, Abası Okçu | Arçura, **Ulu Arçura** (mini boss) | Kara Gölge ormandan çekilir (2 → 0), yerine Arçura |
| Mağara | Abası Okçu (yamaçta) | Kazancı, **Aşçıbaşı** (mini boss) | Kalkanlı ve Kara Gölge mağaranın içinden azalır, yerine Kazancı |
| Bayterek | — | **Kuzgun**, **Kara Kız**, **Hollotuk**, mini boss **Tuğrul** | ortaklar yok |
| Tamu | Kalkanlı Gölge | **Yek**, **Örs Kurbağası**, **Kordoy**, **Aldaçı**; mini boss **Yutpa**, **Temir Kan** | |

**Üzüt** (serseri ölü ruhu) — Oba tüneli, Kurgan Yazısı gizli kurganları
- Kaynak: Altaylılar ölülerin serseri ruhuna üzüt der (İnan s. 177); ölmüş kamların ruhları da ruhlar arasına karışır (İnan s. 39).
- Görünüş: bedenken yarı saydam, sisli bir yüz ve uzun kollar; ruh çıkınca açıkça görünür (`spirit_sight`). Ayağı yere değmez, yavaş süzülür. `golge_klon.gd` çiziminden türer.
- Davranış: Bedene doğru süzülür; değince Tin emer (`TinComponent.drain`), alp'i yavaşlatır. Kılıç içinden geçer, yalnızca ruhla kutu koparılınca dağılır (ödül: Tin) ya da kam davulu büyüsüyle (B.6) dağılır.
- Ruh ilişkisi: Ruh dışarıdayken bedene yönelir — bedeni korumak için hızlı dönmek gerekir. Bulmaca: üzüt yolunu kapatırsa ruh çıkıp onu dağıtmak gerekir.
- Düşürdüğü: ardıç tütsüsü (0.1).
- Sistem: `Enemy` (yeni `uzut.gd`: yerçekimsiz süzülme, `hurtbox` yalnız ruha), `EnemyStats.can_be_ripped`.

**Azgın Ocak İyesi** — Oba'nın yanmış çadırları (OBA-03, KY-08 ıssız oba)
- Kaynak: az beslenen ocağın ruhu azgınlaşır, evi yakar; ocak ruhu ipek kaftanlı alevler ya da ak saçlı kadın olarak görülür (Ögel M2 s. 517–518); ilk lokma ocağın hakkıdır (M2 s. 514).
- Görünüş: sönmüş ocağın külünden doğrulan, ipek kaftan gibi dalgalanan kızıl alev.
- Davruş: Küllerin içinde bekler (`Rise` durumu, Arçura gibi); yakına gelene alev savurur (parry edilmez, kızıl parıltı), yere yanan iz bırakır (`BoilingSpill` benzeri).
- Etkileşim: Ocağına E ile **saçı** yapılırsa (bir kımız yudumu harcanır) yatışır, düşman olmaktan çıkar ve ocak dinlenmeye kadar alp'e küçük ısı (yavaş can) verir. Kutu koparılırsa söner.
- Sistem: `Enemy` + yeni `Offering` nesnesi (B.4).

**Balbal Beyi** (mini boss, Oba gizli odası OBA-18)
- Kaynak: Kök Türk mezarında öldürülen düşman sayısınca taş dikilir, balbal ruhları öbür dünyada ölüye hizmet eder (Esin s. 165–167; İnan s. 178). Hanın zafer yazıtı ve balbal dizisi oyunda var. Beyi [YORUM]: balbalların başı, hanın ilk öldürdüğü bey.
- Görünüş: Kara Gölge'nin iri (1.35 kat) ve taş kabuklu biçimi; boynunda kırık tamga.
- Davranış: Kara Gölge kombosu + yere vurup odadaki balbalları uyandırma (iki Kara Gölge doğar). Balballar ruhla koparılırsa uyanmaz.
- Ödül: Hanın balbal yazıtının ikinci yarısı (hikâye eşyası "Balbal Taşı Parçası") ve büyü **Davul** değil; **Kut Çekme** (B.6).
- Sistem: mevcut `kara_golge` sahnesi ölçeklenir, yeni `EnemyStats`; balbal uyandırma için küçük bir betik.

**Siyah Tilki** (Kurgan Yazısı; ilk tasarım atlı kovalamacaydı, OT-58 ile üç bağı ruhla çözülen tutsağa döndü)
- Kaynak: ölülerin hanı Irle Han'ın kızı siyah tilki kılığına girip yiğitleri yeraltına çeker (Ögel M2 s. 263); Kazak arvak inancında bir bilgenin eş-ruhu kızıl tilkidir (İnan s. 82).
- Davranış: Gece ufukta görünür, atlı alp'ten kaçar, tümseklerin arasında kaybolur. Üç kez yakalanırsa (atlı vuruş) gizli bir kurganın ağzını açar; yaya kovalanırsa alp'i dipsiz çukura çeker.
- Sistem: `kurt.gd` iskeletinden `tilki.gd`; `Herd` kaçış mantığı.

**Ulu Arçura** (mini boss, Kara Orman ORM-15)
- Kaynak: Arçura zaten var; Yakut avcıları dokuz orman tanrısı tanır, avcılar ormanda ölçülü olmalıdır (Ögel M2 s. 486, 489). Ulu [YORUM].
- Davranış: Dikenli duvarın önündeki büyük kütük; Arçura'nın kollarına ek olarak kök fırlatır (yerden çıkan kök, zıplanır). Kutu koparılınca kökleri kurur.

**Aşçıbaşı** (mini boss, Mağara MAG-08)
- Kaynak: kurban etini "kazancı" denen uzmanlar pişirir, kazana onlardan başkası yaklaşamaz (İnan s. 105); Yer Kara Alp'in bir aşçısı vardır (Ögel M2 s. 264–265); kutlu kazanlar dokuz kulpludur (M2 s. 585).
- Davranış: Kazancı'nın iri biçimi; iki kazan taşır, ikisini sırayla döker. Ruh birini koparır, öteki kalır.

**Bayterek düşmanları**
- **Kuzgun:** Kuzgun gök tanrısının kuşudur (Esin s. 88). Çürüyen dallarda kara kanatlılar: havadan dalar, bedenin başına konup gözünü oyar (kör ekran kenarı). Dar dallarda tehlikeli.
- **Kara Kız:** Kam göğe çıkarken Erlik'in kızları onu yolundan şaşırtır (İnan s. 40). Yalnızca ruh dışarıdayken saldırır; ruhun ipini dolar, ruhu yanlış yöne çeker. Bedenle vurulmaz, ruhla koparılır.
- **Hollotuk:** Hortumun içindeki ruh (Ögel M2 s. 307). Dallarda gezen hortum; bedeni savurur, ruh içine girip ortadaki iyeyi koparırsa dağılır.
- **Tuğrul** (mini boss): Anka gibi korkunç kuş (Ögel M2 s. 131–132); Kara Kuş'un kanat bekçisi.

**Tamu düşmanları**
- **Yek (kara neme):** Erlik'e bağlı kötü ruhların genel adı (İnan s. 41). Tamu'nun temel düşmanı; dört ayaklı, tavana ve duvara tutunan sürü yaratığı (OT-101).
- **Örs Kurbağası:** Erlik örse vurdukça kurbağa, yılan, ayı, domuz çıkar (İnan s. 17–18; Ögel M1 s. 462). Sıçrayıp üstüne iner, ölünce kızgın demire döner (basanı yakar).
- **Kordoy:** Erlik'in körüğünden doğan, bataklığı kokutan dişi kuş (Ögel M1 s. 462). Zehirli bulut bırakır.
- **Aldaçı:** Erlik'in elçisi; yaklaştığı yerde davul kirlenir (İnan s. 94–95). Yakınındayken büyüler susar.
- **Yutpa** (mini boss): "diri diri yutan" yeraltı canavarı (Ögel M1 s. 441). Alp'i yutar; ruh içeriden çıkıp kutunu koparmazsa beden sindirilir.
- **Temir Kan** (mini boss): Erlik'in oğullarından (İnan s. 40); demirhanenin bekçisi.

### B.2 Haritaların büyüklüğü ve çeşitliliği

- **Oba — gizli oda OBA-18 "Balbal Beyinin Odası"** (taş kütle x 79–175, y 36–65): Ölümcül çukurlardan birinin (x 128–130) duvarına bir çıkıntı ve kırılan duvar (B.4) eklenir. Çukura düşen ölür, ama duvara tutunup inen alp ağır vuruşla duvarı kırar ve uzun, alçak tavanlı bir mezar salonuna girer: balbal sırası, Balbal Beyi, sonunda Tamu'dan gelecek kısayolun kapısı (şimdilik kapalı). Ağır düşman için geniş arena, pusucu için alçak tavan.
- **Oba yüzeyi OBA-03:** Azgın Ocak İyesi ile canlanır (21 karoda tek düşman sorunu).
- **Kurgan Yazısı yeraltı (y 30–45):** Gizli kurganlar zinciri: Siyah Tilki'nin açtığı ikinci kurgan odası (KY-09 altında).
- **Ak Yazı yeraltı (y 21–40):** Sırtın altında kısa bir kurgan (kırık tamganın sahibinin mezarı) — atla bulunan sapak ödülü.
- **Bayterek'in Dalları:** Dikey harita (yaklaşık 110 × 170 karo). Katlar: Kök kapısı → gövdenin içi (dar, merdiven gibi dallar; İnan s. 103: dokuz kertikli kayın) → 1. kat bulut ve yıldırım (açık, rüzgârlı) → kaz geçidi (ruh) → 5. kat Demir Kazık ve Yayuçı (İnan s. 32, 106) → ay dalı → güneş dalı → yuva (Kara Kuş arenası). Her katın ışığı ve tehlikesi farklı; aynı oda tipi arka arkaya gelmez.
- **Tamu:** Üç kat (İnan s. 16): kıl köprüler katı (İnan s. 107, 125), Erlik'in demirhanesi (Temir Kan), Pay-Tengis kıyısı (Ögel M1 s. 441) ve Erlik'in otağı.

### B.3 Çevre düzenlemesi

**Bozkırlar (at için).** Dörtnalda 240 px/s ile 40–60 karo yaklaşık 3–4 saniyedir; her 40–60 karoda gözü tutan bir şey (balbal, tuğ, ocak kalıntısı, kurgan, sürü, ağaç), her 100–150 karoda yoldan sapınca bulunan bir ödül olur (araştırma ilke 7.x). Eğim olmadığından arazi **uzun basamaklarla** inip çıkar: bir karoluk yükselişler dörtnalda zıplanır, inişler akar. Hendekler 6–8 karo geniş, 3 karo derin: dörtnalda aşılır; yaya ortadaki basamaktan iner çıkar (hiçbir yer yalnızca atla erişilir olmamalı).

*Kurgan Yazısı yeni profili* (KY oda kimlikleri korunur):
- KY-02 (x 41–99): iki sırt ve aralarında ilk hendek; tümsekte balbal. Kurgan tümseklerine "selam" (B.4 Adak, Ögel M1 s. 325).
- KY-03/04: yazıt ve balbal dizisi alçak bir sırtın üstünde, ağaç onun doğu eteğinde (manzara: yazıt gökyüzüne karşı).
- KY-08/09 (x 227–379): üç dalga halinde inişli çıkışlı arazi; ortada yakılmış ölü yeri (Ögel M2 s. 522–523), taş yığını oba (M2 s. 463), Siyah Tilki'nin göründüğü yüksek tümsek, kurgan heykeline ok bırakma (İnan s. 179).
*Ak Yazı yeni profili:*
- AY-02: hafif dalgalar, bir ocak kalıntısı ve ateşi sönmüş kervan konağı (tüccar ilerde).
- AY-03 Hendek: ortasına basamak taşı (yaya yolu).
- AY-05 (x 151–260): iki sırt, aralarında kurumuş dere yatağı; sırtın altında küçük kurgan (sapak ödülü); kurt başlı tuğ (TKTG6 s. 309).
- x 276–320: Bayterek'e yaklaşırken toprak köklerle kabarır, yerden çıkan kökler basamak olur (ufuktaki ağaç büyür).
- Yılkı sürüleri düzlükte, toygarlar ot yamaçlarında kalır.

**Savaş bölgeleri.** Kara Orman yüzeyine yankı (ORM-03 ve ORM-12), dağ eteğine çoban ağılının yankısı (MAG-01: "Çoban peri kızını tuttu", DK s. 104–105), boss önlerine birer kısa, düşmansız gerilim koridoru (zaten var: OBA-15, ORM-16, MAG-11 kuyusu).

### B.4 Çevre etkileşimi

Genelleştirilen mevcut nesneler: `SpiritSeal` (ruh), `RockPlug` (yuvarlanan), `ThornWall` (beden durur, ruh geçer), tuzaklar (`traps`). Yeni nesneler aynı `open(instant)` sözleşmesine uyar ki mühürlerle ve kollarla bağlanabilsin.

| Nesne | Kim | Ne yapar | Kaynak | Sistem |
|---|---|---|---|---|
| **Adak** (`Offering`) | beden | E ile bir şey bırakılır: taş yığınına taş, balbala ya da taş heykele ok, ocağa kımız saçısı, ağaca bez. Bir kez: Tin, küçük kutsama ya da yol açar (`bound.open`) | Taş yığını oba (Ögel M2 s. 463); heykele ok bırakma (İnan s. 179); ocağa ilk lokma (M2 s. 514); ağaca bez (M2 s. 472) | Yeni, `Interactable` + `bound` |
| **Kırılan duvar** (`BreakableWall`) | beden | Ağır vuruş ya da balta ile kırılır, kayıtta açık kalır | [UYDURMA] (souls geleneği) | Yeni, `Hurtbox` |
| **Kol** (`Lever`) | beden | Çekilince bağladığını açar | [UYDURMA] | Yeni |
| **Ruhla birlikte kol** | ikisi | Kol çekilirken açılan kapı, ruh öbür yandaki düğümü tutmazsa geri kapanır (süreli düğüm + kol) | [YORUM] süreli düğümün tersi | `SpiritSeal.hold_time` + `Lever` |
| **Ocak / mangal yakma** | beden (alazlama büyüsüyle) | Yakılan ocak Albastı türü ruhları ve üzütleri uzak tutar; dikenleri yakar | Albastı ocaklı adamdan korkar (İnan s. 170–171); ateşle arıtma (İnan s. 68) | `FlickerLight` + yeni alan |
| **Rüzgâr esintisi** (`WindZone`) | ikisi | Bedeni biraz, ruhu çok iter; okları savurur | Yel hem rüzgâr hem cin (Ögel M2 s. 302) | Yeni (Bölge 4) |
| **Kıl köprü** | beden (hafif zırhla) / ruh | Ağır zırhlı beden geçerken kopar | Dokuz kıl köprü (İnan s. 107, 125) | Çürük tahta + `ArmorData.weight` (Tamu) |
| **Tuzaklar düşmana** | beden | Kütük, sarkıt ve kapan düşmanı da yaralar (zaten); düşmanı tuzağa çekecek yerleşim | — | mevcut |

### B.5 Eşya çeşitliliği

**Silahlar** (alp çizimi pahalı: her silah × 4 zırh sayfa; az ama farklı)
| Silah | Oynanış | Nerede | Kaynak |
|---|---|---|---|
| **Çomak** (eğri başlı) | Kısa, hızlı, her vuruş duruş kırar; kesmez, ezer (kalkanı sarsar) | Mağara dağ eteği, ağılda çobanın mezarı | "Vurmayı bilen yiğide çomak, ok ve kılıçtan iyidir" (DK s. 9); Karacık Çoban'ın çomağı (DK s. 24–25) |
| **Yay** | Uzak; ok sayısı sınırlı, ağaçta dolar; atlıyken de atılır | Tüccardan ya da Ak Yazı kurganı | Teke boynuzundan yay (DK s. 106); ak kirişli yay (DK s. 38) |
| **Altı Kanatlı Gürz** | Ağır, yavaş; her vuruş kalkan yarar ve sarsar, üçüncü vuruş yere serer | Bayterek | Beyrek'in seçtiği altı kanatlı gürz (DK s. 38–39) |

**Zırhlar**
| Zırh | Etki | Nerede | Kaynak |
|---|---|---|---|
| **Kam Elbisesi** (manyak) | Hafif; büyülerin Tin bedeli %20 az, ruh dışarıdayken Tin yavaş azalır; savunma düşük | Bayterek, Yayuçı'nın katı | Kam elbisesi, çıngıraklar ve dokuz kukla (İnan s. 91–92; TKTG8 s. 302) |
| **Kapama** (pamuk dolgulu kaftan) | Orta; oka ve darbeye karşı dengeli | Tüccar | Kapama, kemsel (TKTG5 s. 7) |

**Takılar** (çizim istemez, yalnızca simge; ucuz)
| Takı | Etki | Nerede | Kaynak |
|---|---|---|---|
| **Geyik Boynuzu Tokmak** | Büyülerin Tin bedeli %25 az | Kara Orman, ruhla erişilen dokunulmamış kayın | Tokmak sığın boynuzundan (İnan s. 95); davul ağacı dokunulmamış ağaçtan (İnan s. 94) |
| **Bakır Ayna** | Ruh ipi %30 uzun | Kurgan Yazısı gizli kurgan | Mezara konan bakır ayna ruha aydınlık verir (Esin s. 52–53) |
| **Dokuz Düğümlü Börk** | Süreli düğümler 1.6 kat uzun tutar, ruh Tin'i %20 yavaş harcar | Mağara dar yarığın ötesi | Kam külahının dokuz düğümü (İnan s. 93) |
| **Kızıl Şerit** | Ruhani düşmanlar (Albastı, klonlar, üzüt, kara kız) %20 az yaralar | Oba gizli odası | Albastı kırmızıdan korkar (İnan s. 170–171); ıdığın yelesine kızıl şerit (İnan s. 98–99) |

**Sarf malzemeleri** (Heybe'nin Eşyalar sekmesinden Enter ile kullanılır; oyun durmaz, kullanırken alp durur — souls bedeli)
| Sarf | Etki | Nereden | Kaynak |
|---|---|---|---|
| **Kurut** | 30 sn stamina daha hızlı dolar | Abası Okçu (0.12), tüccar | Kurut ordunun savaş ve kış azığı (TKTG4 s. 32–33) |
| **Kak Et** | 60 sn Güç +%15 | Kara Kurt (0.1), tüccar | Kak et, akın azığı (TKTG4 s. 379–380) |
| **Ardıç Tütsüsü** | Anında 40 Tin | Arçura (0.12), Üzüt | Davul ardıçla tütsülenir (İnan s. 94); ateşe artış otu atılır (İnan s. 67) |
| **Dağ Çiçeği Merhemi** | 8 sn içinde 60 can (kımızdan yavaş, sayısı sınırsız değil) | Mağara dağ eteği, tüccar | Dağ çiçeği ile ana sütü yaraya merhem (DK s. 18–19) |
| **Keçe Külü** | Anında 20 can, kanamayı (ileride) durdurur | Oba yanmış çadırları | Karacık Çoban keçe külünü yarasına basar (DK s. 25) |

**Hikâye eşyaları:** Balbal Taşı Parçası (hanın ikinci yazıtı, Oba gizli oda), Kazan Kulpu (Aşçıbaşı; "kazanın kulpunu tutmak toplulukta yer almaktır", Ögel M2 s. 585), Kartal Tüyü (Bayterek; kartal adına içilen and, İnan s. 118), Yada Taşı (Kara Kuş yuvası; İnan s. 160–164).

**Silah ve zırh geliştirme — Demirci "Tarkan Usta":** Mağara ağılında, Tepegöz'den kaçmış yaşlı demirci. Kut ve **kara polad** parçasıyla silahı +1…+5 güçlendirir (her kademe %8 hasar). Kaynak: kam ile demirci bir yuvadandır (Ögel M1 s. 68; İnan s. 84); Manas demircisine tarkan der (M1 s. 69); kara polad (TKTG6 s. 442). Kara polad parçaları mini bosslardan ve gizli odalardan çıkar.

### B.6 Büyüler ve kam yetenekleri

**Sistem:** Tin, bedenden ayrılmanın yanında kam yeteneklerinin de kaynağıdır (tın = nefes, İnan s. 176). Büyüler **üç yuvaya** (OT-42; ilk tasarımda iki) takılır (`GameManager.spell_slots`), Heybe'de yeni **Kam** sekmesinden seçilir. **C** (gamepad RT) yuvadaki büyüyü yapar, **V** (gamepad sol ok) yuvalar arasında geçer. Büyü yalnızca bedendeyken, yerde ve dururken başlar; hazırlığı vardır (kesilebilir, souls bedeli). Tin bedeli büyü başına; Tin bedendeyken ve kılıçla vurdukça dolduğu için büyü dövüşün içinden beslenir. İlke: **büyü hasar değil açık yaratır** (araştırma ilke 9): sersemletir, iter, korur, kutu çeker. Hasar kılıçta kalır.

| Büyü | Etki | Tin | Öğrenme | Dövüşte | Bulmacada | Kaynak |
|---|---|---|---|---|---|---|
| **Davul** | Çevredeki düşmanların duruşunu kırar (yakındakiler sendeler), üzüt ve klonları dağıtır | 35 | Kurgan Yazısı, balbal dizisinin dibindeki kam mezarı (ata yankısı verir) | Sürüden kurtulma, kalkanlıyı açma | Kütük kılığındaki Arçurayı ve uyuyan düşmanı uzaktan uyandırır (pusuyu bozar) | Davul ayinin taşıtı ve silahı (İnan s. 93–96); kopuz kötü ruhu kovar (TKTG9 s. 6, 12) |
| **Alazlama** | Çevrede kısa ateş halkası; ruhani düşmanları iter ve yakar, sönmüş ocakları ve mangalları yakar, dikenleri tutuşturur | 30 | Oba, ata odasının ocağında (Albastı'dan sonra) | Albastı ve klonlarına karşı | Ocak yakma, diken yakma | Yağlı paçavrayla ateşle arıtma (İnan s. 68); Albastı ateşten korkar (İnan s. 170–171) |
| **Aba Töz** | 5 sn gelen hasar %40 az, duruş kırılmaz | 40 | Kara Orman, ruhla erişilen ayı tözü | Ağır vuruşu karşılamak | Sallanan kütüğe dayanmak | Ayı tözü "aba tös" (İnan s. 45–46) |
| **Kut Çekme** | Kutu koparılmış düşmandan can çeker (kut başına 40 can) | 25 | Balbal Beyi | Bitiriciye seçenek: öldürmek yerine iyileşmek | — | Kurbanın kutu yakalanıp ekmeğe katılır (İnan s. 104) [YORUM] |
| **Yel Soluğu** | Önündeki düşmanı ve okları savurur | 30 | Kara Kuş yenilince yuvadan (OT-146) | Okçu ve sürüye | Bayterek'te rüzgâr düğümleri, Hollotuk | Tın rüzgâr demektir (İnan s. 176); Yelbegen |
| **Böri Çağrısı** | Asena'nın gölgesi ileri atılıp ilk düşmanı yere serer | 50 | Bayterek, Yayuçı ad sorusundan sonra | Açık yaratma (yere serme) | — | Ana-hayvan ije-kil (İnan s. 81); Kök Türk böri bayrağı (Esin s. 89–91) |

Yuva sayısı: 2 (Heybe'de değişir; dururken). Takı **Geyik Boynuzu Tokmak** ve zırh **Kam Elbisesi** bedeli düşürür. Yaşlı Kam (B.7) yuva sayısını 3'e çıkarabilir (kam bakşı toy ayini, İnan s. 76).

### B.7 Gelecek içerik ve sürpriz yenilikler

**Mini bosslar:** Oba — Balbal Beyi; Kurgan Yazısı — Siyah Tilki; Orman — Ulu Arçura; Mağara — Aşçıbaşı; Bayterek — Tuğrul; Tamu — Yutpa, Temir Kan. Hepsi yukarıda (B.1).

**NPC'ler**
| NPC | Nerede | Ne yapar | Kaynak |
|---|---|---|---|
| **Bezirgan** (tüccar) | Kurgan Yazısı, ıssız oba (KY-08); sonra Ak Yazı kervan konağı | Kut karşılığı sarf, ok, kapama, yay satar; sözleri tüccara güvensizliği ve kervan vergisini anar | Bezirgan kervanı (DK s. 38, 47; TKTG1 s. 375); arkış kervan ve vergi (TKTG1 s. 368) |
| **Tarkan Usta** (demirci) | Mağara ağılı (MAG-01) | Silah geliştirme | B.5 |
| **Yaşlı Kam** | Ak Yazı kök ağacı | Ruhların adlarını öğretir (yeni büyü yuvası), "ata" kam olur | İnan s. 76–78 |
| **Umay Ana** | Kara Orman, gizli kutsal kayın | Bir kez kutsama: Tin kalıcı artar | Umay iki kayınla iner (İnan s. 35); ayısıt kutu yapar (İnan s. 37) |

**Bulmacalar**
- **Ruh + kol** (Oba gizli oda): beden kolu tutarken kapı açık; ruh düğümü çözmezse kapanır.
- **Ocak yakma** (Oba, Tamu): alazlamayla ocakları sırayla yakıp karanlık geçidi aydınlatmak.
- **Yayuçı'nın sorusu** (Bayterek 5. kat): doğru soy sözü (oyun boyunca yankılardan toplanan) seçilmezse geçit kapanır (İnan s. 106).
- **Kartal sureti** (Bayterek yuvası; OT-152 ile kaldırıldı): kara düğümlü yavrunun düğümü, çürük ağaçtan yapılmış surete taşınarak çözülür (İnan s. 119).

**Sürpriz mekanikler (inançtan sisteme)**
1. **Adak / saçı** (B.4): kansız kurban — taş, ok, kımız, bez (İnan s. 98, 100).
2. **Ağaca bez bağlamak:** Her dinlenişte ağaca bir bez daha bağlanır; çok bezli ağaç görsel olarak eskir (Ögel M2 s. 472). Küçük, görsel.
3. **Ocak sönmesin:** Yanmış obadaki ocaklar beslenmezse azgın iyeye döner (B.1).
4. **Erlik'e borç:** Tamu'da her geçit bir bedel ister (can, Tin ya da Kut); ödenmeyen borç bir gölge olarak alp'i izler (İnan s. 39–40).
5. **Kutu uçmak:** Korkutulan düşman kaçar (davul büyüsünün ikinci etkisi; İnan s. 177).
6. **At sahibini diriltir:** Boz At bulunduktan sonra bir kez, ölüm yerine kazığında dirilme (Ögel M1 s. 545; M2 s. 586–587).
7. **Kara Kuş'a kendi etini vermek:** Kara Kuş'un uçuşunda Tin biter, alp canından verir (Ögel M1 s. 546–547).

**Bayterek'in Dalları ve Tamu (taslak)**
- *Bayterek:* giriş `yazi_bayterek` (Ak Yazı kök kapısı). Kutsal ağaçlar: gövde dibi, 5. kat. Düşmanlar Kuzgun, Kara Kız, Hollotuk; mini boss Tuğrul; boss Kara Kuş (yuvada kara düğümlü iki yavru; ruh düğümü çözünce ana iner; faz 2 fırtına; sonunda alp'i Yer Ucu'na taşır). Eşyalar: Kam Elbisesi, Altı Kanatlı Gürz, Kartal Tüyü, Yada Taşı, Böri Çağrısı.
- *Tamu:* giriş Yer Ucu'nun uçurumu, ata mağarası. Kutsal ağaç yok, yerine "ocak" (Erlik'in sönmez ateşi; İnan s. 17). Düşmanlar Yek, Örs Kurbağası, Kordoy, Aldaçı; mini boss Yutpa, Temir Kan; boss Erlik Han (alacaklı). Kısayol `tamu_oba`.

### B.8 Öncelik sırası

Önce oyuna en çok değer katan ve mevcut sistemlerle en kolay kurulanlar. Büyüklük: K (küçük), O (orta), B (büyük).

| Sıra | İş | Büyüklük | Neden önce |
|---|---|---|---|
| 1 | Ak Yazı yaya yolu (hendekte basamak) | K | Atı bulmamış oyuncu doğuya geçemiyor |
| 2 | Adak nesnesi (`Offering`) | K | Bozkır ilgi noktalarının ve saçının temeli |
| 3 | Kurgan Yazısı arazisi ve ilgi noktaları | O | Kullanıcının belirttiği en büyük sorun |
| 4 | Ak Yazı arazisi, ilgi noktaları, sapak kurganı | O | Aynı |
| 5 | Sarf eşyaları (kullanım + 5 sarf + ganimet) | O | Heybe hazır, dövüşe çeşit katar |
| 6 | Yeni takılar (Bakır Ayna, Dokuz Düğümlü Börk, Kızıl Şerit) | K | Ucuz, ruh oynanışını çeşitlendirir |
| 7 | Kam yetenekleri sistemi + Davul | O | Tin statının "ileride" kısmı |
| 8 | Alazlama, Aba Töz, Kut Çekme, Yel Soluğu | O | Sistem üstüne veri |
| 9 | Geyik Boynuzu Tokmak | K | Büyülerle anlamlı |
| 10 | Kırılan duvar + Oba gizli odası (OBA-18) | O | Boş taş kütlesi, sapak ödülü |
| 11 | Balbal Beyi (mini boss) | O | Gizli odanın ödülü |
| 12 | Üzüt | O | Bölgeye özgü aile, ruh-beden ikilemi |
| 13 | Azgın Ocak İyesi + ocağa saçı | O | OBA-03 zayıflığı |
| 14 | Düşman karışımının bölgeselleşmesi (Orman, Mağara) | K | Var olanla yapılır |
| 15 | Ulu Arçura, Aşçıbaşı | O | Mini boss her bölgede |
| 16 | Bezirgan (tüccar) | O | Sarfların kaynağı |
| 17 | Kol nesnesi ve ruh + kol bulmacası | K | Etkileşim çeşidi |
| 18 | Siyah Tilki | B | Bozkırda atlı içerik |
| 19 | Demirci ve geliştirme | B | Build derinliği |
| 20 | Çomak, Yay | B | Sprite maliyeti |
| 21 | Bayterek'in Dalları (iskelet → düşmanlar → Tuğrul → Kara Kuş) | B | Hikâye |
| 22 | Yer Ucu ve Tamu | B | Hikâye |
