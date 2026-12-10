# Dünya Tasarımı Araştırması (KUT için)

> Kapsam: Souls-like bölüm tasarımı, düşman, eşya, büyü/yetenek, çevre etkileşimi, 2D örnekler, at ve geniş alan.
> Yöntem: ~28 web araması (Aralık 2026). Kaynakların çoğu tasarım yazıları, geliştirici söyleşileri, eleştiriler ve wiki sayfalarıdır; akademik kaynak az. Sayısal değerler (bekleme süreleri, yuva sayıları) wiki kaynaklıdır, sürüme göre değişebilir.
> Her ilkenin altında "KUT'ta nasıl uygulanır" satırı, oyunun bugünkü sistemlerine (CLAUDE.md) göre yazıldı.
> Not: "Death's Gate" araması 1994 yapımı bir macera oyununa çıktı; ilgisiz olduğu için kullanılmadı.

---

## 1. Souls-like bölüm tasarımı

### 1.1 Birbirine bağlı dünya: ağ düzeyinde açık, an düzeyinde dar
Dark Souls'un dünyası tek bir ana yolu olan, ama sapaklarla dallanıp kısayol ve asansörlerle kendi üstüne kıvrılan bir labirent olarak anlatılır. Eleştirmenlere göre dünya "ağ düzeyinde açık, an düzeyinde kısıtlayıcıdır": oyuncu her an dar bir yolda baskı altındadır, ama büyük resimde her şey birbirine bağlıdır. Dark Souls II'nin çoğunlukla yatay genişlemesi ve az sayıda bölgeler arası kısayolu bu yüzden eleştirilmiştir.
Kaynaklar:
- [TheGamer](https://www.thegamer.com/dark-souls-1-fromsoftwares-magnum-opus-of-interconnected-level-design/)
- [Boss Keys: The World Design of Dark Souls (döküm)](https://amara.org/subtitles/4zZSGmv4Qxsz/en/1/download/The%20World%20Design%20of%20Dark%20Souls%20%20Boss%20Keys.en.txt)
- [Freedom251: tight routes](https://freedom251.com/dark-souls-level-design-how-tight-routes-create-constant-pressure/)
- [GameBanshee: Dark Souls II](https://www.gamebanshee.com/f4aq)

**KUT'ta nasıl uygulanır:** Bayterek'in Dalları tek bölüm değil, dal ve gövdenin birbirine dolandığı bir ağ olmalı: dalın üst ucundan gövdenin içine inen bir oyuk, Oba halkası gibi başlangıç ağacına geri bağlansın. Bölgeler arası da en az bir "beklenmedik" bağ düşünülmeli (ör. Tamu'nun bir kök tüneli, Ak Yazı'daki kök kapısının altına; kök kapısı yalnızca aşağıdan açılan bir `LevelExit` + kapı olur).

### 1.2 Kısayol = ilerlemenin ödülü ve eve dönüş hissi
Kısayollar yalnızca zaman kazandırmaz, keşfi ödüllendirir: Undead Burg örneğinde ilk ateş bölümün merkezi olarak durur ve açılan her kısayol oyuncuyu ona geri bağlar. Demon's Souls'un kısayolları "daha bilinçli" bulunur, çünkü her bölüm kendi başlangıcına dönen bir halkadır. Eve dönüş anı (tanıdık ağacı uzaktan görmek) tehlikeli yolculuğun duygusal kapanışıdır.
Kaynaklar:
- [Game Developer: Cutting through the fog, 1](https://www.gamedeveloper.com/design/cutting-through-the-fog-of-dark-souls-part-one-)
- [Game Developer: Cutting through the fog, 2](https://www.gamedeveloper.com/design/cutting-through-the-fog-of-dark-souls-part-two-)
- [Game Developer: Loopy design](https://gamedeveloper.com/design/loopy-design-encourages-longer-play-sessions)

**KUT'ta nasıl uygulanır:** Kısayol kapısı (Oba'daki "yalnızca tünel tarafından açılır" kalıbı) her bölgede sürsün, ama kapının açıldığı an görsel olarak tanıdık bir yere çıksın: kapı açılınca kutsal ağacın bezleri ya da Asena'nın ışığı aynı karede görünsün. Bayterek'te kısayol bir `RootBridge` olabilir: ruh mührü çözülünce köprü kök gibi uzanır ve en son dinlenilen ağaca geri bağlar.

### 1.3 Dinlenme noktalarının aralığı: gerilim bütçesi
Demon's Souls seyrek, Dark Souls daha sık kontrol noktası kullanır; uzun aralar oyuncuyu kaynak hesabına ve temkine zorlar, kısa aralar denemeyi ucuzlatır. Ağaçta dinlenmek düşmanları da geri getirdiği için "ilerle mi, dön mü" kararı doğar. Lords of the Fallen gibi yeni örnekler oyuncunun kendi kontrol noktasını kurmasını dener. Dark Souls III'te de kişinin kendi ateşini yakması planlanmış, sonra kesilmiştir.
Kaynaklar:
- [Cyberpost (Demon's Souls vs Dark Souls)](https://cyberpost.co/?p=233179)
- [Kotaku: Dark Souls is only kind to be cruel](https://kotaku.com/dark-souls-is-only-kind-to-be-cruel-5820760)
- [GamesRadar: Lords of the Fallen](https://www.gamesradar.com/lords-of-the-fallen-revives-the-place-your-own-bonfires-that-were-cut-from-dark-souls-3-with-a-twist)
- [PC Gamer: DS3 bonfire kesildi](https://www.pcgamer.com/uk/dark-souls-3-was-supposed-to-let-you-create-bonfires-anywhere-you-wanted)

**KUT'ta nasıl uygulanır:** Kural olarak "ağaçtan boss kapısına en fazla bir orta zorlukta karşılaşma + bir tuzak" ve "iki ağaç arası 3-5 dakikalık temiz oyun" hedeflenebilir. Kazık Yolu (`HitchingPost`) yolculuğu kaydettiği ama canı doldurmadığı için ara dinlenme gibi davranır; bunu bilinçli kullan: Bayterek'in uzun tırmanışında bir kazık yarı güvenlik verir, tam dinlenme ise yalnızca ağaçta.

### 1.4 Ufuk işaretleri (landmark / "weenie") ve manzara anları
Disney'den alınan "weenie" terimi, her yerden görülen ve oyuncuya bir hedef veren uzun yapıyı anlatır; Ghost of Tsushima ekibi bunları "bayrak" (gökyüzüne karşı yükselen) ve "ekmek kırıntısı" (yol boyu küçük işaretler) olarak ayırır. Upton'un beş kavramı (işaret, yol, kenar, düğüm, bölge) mekânı okunur kılar. Manzara (vista), kameranın ve geometrinin önemli bir şeyi çerçevelediği andır; oyuncuya nereye gideceğini söylemeden gösterir.
Kaynaklar:
- [Game Developer: A taxonomy of weenies](https://gamedeveloper.com/design/a-taxonomy-of-weenies-the-landmarks-that-define-i-ghost-of-tsushima-i-)
- [Tuts+: Views and vistas](https://code.tutsplus.com/level-design-views-and-vistas--cms-25036a)
- [Unity: Guiding players](https://unity.com/blog/level-design-basics)
- [Game Developer: Upton, landscaping game worlds](https://gamedeveloper.com/game-platforms/post-gdc-i-rainbow-six-i-s-upton-talks-landscaping-game-worlds)
- [Nisbet tezi (Alberta)](https://era.library.ualberta.ca/files/cgh93gz674/Nisbet_Brett_A_201604_MA.pdf)

**KUT'ta nasıl uygulanır:** Ufuktaki Bayterek (`Landmark`) zaten oyunun "bayrağı". Ekmek kırıntısı olarak balballar, kurganlar ve bez bağlı ağaçlar kullanılsın. Her bölgeye bir "manzara karesi" konsun: kamera sınırının açıldığı, alp'in durduğu bir kaya (ör. Bayterek'in dalında bulutların arasından aşağıda Oba'nın, Ak Yazı'nın küçücük göründüğü bir an). 480×270'te bu, arka plan katmanının bir kez kameraya tam sığdığı bir çıkıntı demek.

### 1.5 Dikey katmanlar ve gözetleme
Sekiro'da Miyazaki bölümleri kancaya göre kurduklarını, dikeyliği daha dinamik keşfetmek istediklerini söyler. Yükseklik oyuncuya ön gözetleme verir: devriyeyi görür, sessiz yolu seçer, tepeden saldırır. Düşme hasarının azlığı dikey keşfi cesaretlendirir.
Kaynaklar:
- [Stevivor: Miyazaki, Sekiro dikeylik](https://stevivor.com/features/interviews/hidetaka-miyazaki-on-sekiros-level-design-verticality)
- [Medium: Sekiro analizi](https://medium.com/@fayyadhaidad/sekiro-shadows-die-twice-review-an-analysis-of-good-game-design-dbdfbff9c035)
- [TweakTown](https://www.tweaktown.com/news/64498/sekiro-shadows-die-twices-verticality-adds-tons-freedom/index.html)
- [TechRaptor: Sekiro](https://techraptor.net/content/sekiro-shadows-die-twice-review-die-twice-by-the-sword)

**KUT'ta nasıl uygulanır:** Ruh, KUT'un "gözetleme kancası"dır: beden saklıyken ruh yukarı uçup ileriyi görebilir. Bayterek'te ruhun dalların arasından ilerideki pusuyu görmesi ve ancak ruhla görünen ata yankısının "yukarıda okçu var" uyarısı vermesi buna oturur. Dikey bölümlerde alt kat sonuçsuz düşüş olmasın: dalın altı bir alt yol olsun (dipsiz çukur yalnızca bulut boşluklarında).

### 1.6 Pusu, tuzak ve oyuncunun alışkanlığını kullanma
Sen's Fortress tuzak dolu bir koridor olarak anılır: sallanan tırpanlar, çukurlar, yuvarlanan kayalar. Mimik sandık, oyuncu her sandığı açmaya alıştıktan çok sonra gelir; yani pusu, öğretilmiş bir alışkanlığı bozduğu için etkilidir. Kale, ne işe yaradığını öğrenmeden önce defalarca uzaktan görülür.
Kaynaklar:
- [PC Gamer: Sen's Fortress](https://www.pcgamer.com/why-i-love-dark-souls-sens-fortress)
- [PC Gamer: Dark Souls şakacıları](https://www.pcgamer.com/au/the-dark-souls-creators-are-some-of-the-greatest-pranksters-in-game-development/)
- [Kotaku: What Dark Souls is really about](https://kotaku.com/what-dark-souls-is-really-all-about-5874599)
- [Fextralife: Illusory walls](https://darksouls.wiki.fextralife.com/Illusory+Walls)

**KUT'ta nasıl uygulanır:** Arçura'nın kütük kılığı bu kalıbın kendisi; Bölge 4 için benzer bir "öğretilmiş güveni bozan" düşman düşün: ör. bez bağlı sahte bir dilek ağacı (Albastı ailesinden), ya da ruhla bakınca kara düğüm taşıyan bir yavru kuş yuvası. Tuzaklar önce zararsız örnekte öğretilsin (çürük tahta güvenli yükseklikte), sonra dipsiz bulut boşluğunun üstünde tekrar edilsin.

### 1.7 Risk-ödül sapakları
Her bölümün bir ana yolu ve sayısız sapağı, gizli yeri vardır; sapaklar güçlü eşyayla ya da kısayolla ödüllendirilir. Oyuncu bir sapağa girerken kaynak (can, kımız) harcar ve geri dönüş yolunu hesaplar.
Kaynaklar:
- [TechRaptor: Dark Souls 10 yıl sonra](https://techraptor.Net/gaming/features/dark-souls-10-years-later)
- [Game Developer: Training day in the Souls series](https://www.gamedeveloper.com/design/training-day-in-the-souls-series)

**KUT'ta nasıl uygulanır:** Kök geçidi, dar yarık ve gizli kurgan bu kalıbı zaten kuruyor (isteğe bağlı, yalnızca ruhla, ödülü ata tılsımı ve takı). Bölge 4'te sapak ödülleri büyüsün: bir takı, bir yetenek (bkz. bölüm 4) ya da bir hikâye parçası. Kural: her bölgede 2-3 sapak, en az biri ruh mekaniğinin yeni bir kullanımını öğretsin.

### 1.8 Çevreden anlatılan hikâye
Smith ve Worch'un GDC 2010 konuşması, oyuncunun dağınık ayrıntılardan "burada ne oldu?" sorusunu kendisinin cevapladığı mekân düzenlemesini tanımlar. Öğeler oyunun merkezî önermesinden beslenmeli; anlamsız, isimsiz bir köşe kaçırılmış bir fırsattır. Araçlar: dekor, ışık, sahne kompozisyonu, küçük kurgulanmış olaylar.
Kaynaklar:
- [Nieman Storyboard: Harvey Smith](https://niemanstoryboard.org/2011/01/14/harvey-smith-on-environmental-storytelling-and-embedding-narrative/)
- [GDC Vault: What Happened Here?](https://www.gdcvault.com/play/1012647)
- [GMTK: How Level Design Can Tell a Story (döküm)](https://amara.org/subtitles/Lv64YfjMFhOC/en/1/download/How%20Level%20Design%20Can%20Tell%20a%20Story%20%20Game%20Makers%20Toolkit.en.txt)

**KUT'ta nasıl uygulanır:** Merkezî önerme "han kökü sattı". Her bölgede bu önermeyi yankılayan bir sahne olsun: Bayterek'in dalında kesik ve kararmış bir dal; kurban taşının üstünde hanın tamgası; Tamu'da kendi boyunun balbalları. `LoreSpot` az kullanılsın, sahne kendini anlatsın; yazı yalnızca bir yazıt ya da tamga olduğunda.

### 1.9 Boss öncesi gerilim koridoru
Klasik yapı: son ağaç, ardından kısa, sessiz, ama ipucu dolu bir yol ve kapı (sis kapısı). Oyuncu bossla tanışmadan önce izlerini görür (kemikler, pençe izleri), böylece savaş bir doruk gibi gelir. Boss öncesi tekrar yolu kısa tutulmalı, yoksa her denemede ceza olur.
Kaynaklar:
- [Game Developer: Boss battle design and structure](https://www.gamedeveloper.com/design/boss-battle-design-and-structure)
- [Game Developer: 3 elements every great boss fight needs](https://www.gamedeveloper.com/design/3-elements-that-every-great-boss-fight-needs)

**KUT'ta nasıl uygulanır:** Kara Kuş'tan önce düşmansız bir dal koridoru: kopmuş tüyler, kemiren rüzgâr, ruh çıkınca görünen kara düğümlü yavruların gölgesi. Ağaçtan arenaya 20-30 saniye, düşmansız. `BossArena` kapısından önce bir "son manzara" (Bayterek'in tepesi, yukarıda kuşun yuvası) koy.

---

## 2. Düşman tasarımı

### 2.1 Düşman, araziden daha çok tekrar kullanılır: "kurulum" (setup) düşün
Düşman türleri farklı grup bileşimleriyle döner; mekân benzer kalsa da karşılaşma değişir. "Trinity" yazı dizisi bir kurulumu "farklı arketipte düşmanların farklı araziye konması" olarak tanımlar ve her kurulumun oyuncuya bir soru sorması gerektiğini söyler. Dört temel arazi: düz, boşluk, çıkıntı, siper.
Kaynaklar:
- [Game Developer: Trinity part 5, setups](https://www.gamedeveloper.com/design/trinity-part-5-setups)
- [Game Developer: Level design for melee combat systems](https://gamedeveloper.com/design/level-design-for-melee-combat-systems)
- [Game Developer: Level design room shapes](https://www.gamedeveloper.com/design/level-design-room-shapes)

**KUT'ta nasıl uygulanır:** Bölge 4 karşılaşmalarını bir tabloda "düşman + arazi + soru" olarak yaz: "Kara Kurt sürüsü + dar dal = takla yerin yok, blok mu?", "Abası Okçu + iki dal arası boşluk = okçuya ancak ruhla mı ulaşırsın?". Aynı soruyu iki kez sorma.

### 2.2 Aynı düşman, farklı arazide farklı tehlike
Bir düşmanı iyi yapan şey yalnızca kendisi değil, kötü bir arenaya konduğunda bozulabilmesidir. Geometri yapay zekâ davranışını şekillendirir. Atlamaya zorlayan bir yerin iniş noktasına tehlike koymak, Castlevania 3 ve Souls serisinin bilinen kalıbıdır.
Kaynaklar:
- [Critpoints: Good enemy placement](https://critpoints.net/2018/02/18/goo)
- [80.lv: How an environment layout affects difficulty](https://80.lv/articles/how-an-environment-layout-affects-difficulty)
- [Game Developer: Incorporating level design in melee combat](https://gamedeveloper.com/design/incorporating-level-design-in-melee-combat-systems-)

**KUT'ta nasıl uygulanır:** Kalkanlı Gölge düz zeminde "arkasına dolaş" sorusudur; dar dalda arkasına geçilemez, oyuncu parry'ye ya da ruhla kut koparmaya zorlanır. Kazancı'nın kaynar çorbası eğimli dalda aşağı akabilir. Kurtlar bulutların arasındaki sıçrama noktalarının iniş yerinde beklesin. Böylece yeni düşman eklemeden Bölge 1-3 aileleri Bölge 4'te tazelenir.

### 2.3 Bölgeye özgü düşman aileleri
Hollow Knight'ta her bölgenin kendine ait görsel kimliği ve canlıları vardır; bir sonraki bölge, bir önceki bölgede o bölgenin dokusunu taşıyan tek bir odayla önceden sezdirilir. Böylece düşman ailesi hem dünyayı anlatır hem yönlendirir.
Kaynaklar:
- [Boss Keys: The World Design of Hollow Knight (döküm)](https://amara.org/subtitles/1YBjcP2T6VPf/en/1/download/The%20World%20Design%20of%20Hollow%20Knight%20%20Boss%20Keys.en.txt)
- [PC Gamer: How to design a great Metroidvania map](https://pcgamer.com/how-to-design-a-great-metroidvania-map)

**KUT'ta nasıl uygulanır:** Bölge 4 ailesi "gök düzeninin bozulmuşları" olsun: Kara Kuş'un kara düğümlü yavruları (uçan, dalış yapan), gök katının bozulmuş bekçileri, rüzgâr ruhları. Her ailenin hikâyedeki "bozulma" ile bağı tek cümlede söylenebilmeli. Ak Yazı'nın kök kapısının yakınına bir tane yavru tüyü ya da ölü yavru koyarak Bölge 4 önceden sezdirilsin.

### 2.4 Mini boss: tempo, çeşit, tırmanış
Mini bossların görevi zindan geçişine çeşit katmak ve tempoyu bölmektir; genelde bölümün ortasında, sıradan düşmandan güçlü, bosstan zayıf olurlar. Tekrar eden yükseltilmiş düşman istiyorsan onu mini boss olarak kur; aynı savaşı tekrarlamak etkiyi sulandırır. Oyuncular mini bossu tanıyınca kaynak biriktirmeye başlar.
Kaynaklar:
- [Zelda Dungeon: Crafting the greatest mini-boss](https://www.zeldadungeon.net/crafting-the-greatest-mini-boss/)
- [Giant Bomb: Mini Boss](https://giantbomb.com/wiki/Concepts/Mini_Boss)
- [Game Developer: 3 elements](https://www.gamedeveloper.com/design/3-elements-that-every-great-boss-fight-needs)
- [TV Tropes: Mini Boss](https://tvtropes.org/pmwiki/pmwiki.php/PlayingWith/MiniBoss)

**KUT'ta nasıl uygulanır:** Her bölgeye bir mini boss: bölgenin ortasında, bir ağaçtan sonra, ödülü bir silah ya da zırh (Kalkanlı Gölge'nin mızrağı gibi). Mini boss, boss'un mekaniğini küçük ölçekte öğretsin: Kara Kuş'tan önce bir "yaşlı yavru" dalıştan önce gölge düşürsün, oyuncu bu gölgeyi okumayı öğrensin. Ender Lilies'teki gibi mini bosslar ileride yetenek de verebilir (bkz. 4.3).

### 2.5 Her saldırının hazırlığı (telegraph) okunur olmalı
Bölümün ışığı ne olursa olsun saldırı hazırlığı okunmalı; Albastı'nın karanlıkta yanan gözleri bunun örneği. Nine Sols'ta parry penceresi dar (yaklaşık 0,13 sn), ama parlama işareti her zaman açık; geç parry bile işe yarar ama bedeli vardır.
Kaynaklar:
- [Switchblade: Nine Sols rehberi](https://www.switchbladegaming.com/action-rpg/nine-sols-guide/)
- [Prima: How to parry in Nine Sols](https://primagames.com/tips/how-to-parry-in-nine-sols-explained)
- [PC Gamer: Sekiro, Nine Sols, Clair Obscur parry'leri](https://www.pcgamer.com/games/action/mag-407-why-i-love-the-parries-and-timed-blocks-of-sekiro-nine-sols-and-clair-obscur-expedition-33)

**KUT'ta nasıl uygulanır:** Uyarı parıltısı (`AttackData.glint_offset`) kuralı Bölge 4'te gökten dalan düşmanlar için genişlesin: dalış noktası yerde gölgeyle işaretlensin (Albastı'nın kırmızı işaretinin kuş biçimi). Öğle ışığında (Bayterek) karakter boyasının kenar ışığı düşük kalacağı için tehlike çevresi daha kalın verilebilir.

---

## 3. Eşya tasarımı

### 3.1 Açıklama metni = hikâyenin asıl taşıyıcısı
Dark Souls'un anlatısı büyük ölçüde eşya açıklamalarındadır; her açıklama dünyaya küçük bir pencere açar. Oyuncu bunları teçhizatını düzenlerken okur, yani hikâye oyunun doğal akışında gelir ve istenirse atlanabilir. Kesin "doğru" yoktur; oyuncu parçaları kendisi birleştirir.
Kaynaklar:
- [Game Developer: Narrative design in Dark Souls](https://gamedeveloper.com/design/narrative-design-in-dark-souls)
- [PC Gamer: The art of flavour text](https://www.pcgamer.com/au/the-art-of-flavour-text)
- [First Person Scholar: Narration of Things](https://www.firstpersonscholar.com/?p=2844)
- [GDC 2017: Walantus (PDF)](https://media.gdcvault.com/gdc2017/GameNarrativeReview/Calvin_Walantus_UCSC_GDC_Narrative.pdf)

**KUT'ta nasıl uygulanır:** Heybe açıklamaları zaten bunu yapıyor. Kural: her açıklama üç katman: (1) ne işe yarar, tek cümle; (2) kimindi, ne oldu; (3) hanın suçuna dokunan tek ima. Bölge 4 eşyaları "kim yargılar" sorusunu taşısın (Kara Kuş'un tüyü, yavru düğümü). Aynı olayı iki eşya iki ayrı açıdan anlatsın; oyuncu birleştirsin.

### 3.2 Az ama anlamlı eşya: yuva bütçesi bir bulmacadır
Hollow Knight'ın tılsım sistemi bir "yuva bütçesi bulmacası"dır: 3 yuvayla başlanır, tılsımlar 1-5 yuva tutar, aşırı yükleme risk karşılığı mümkündür. Yazarlar yaklaşık 45 tılsımın binlerce eşleşme yarattığını, dengeyi tutmak için sistemin küçük kalması gerektiğini vurgular. Blasphemous'ta tespih taneleri, emanetler ve kalp gibi ayrı pasif katmanlarının "birbirinin aynı" hissettirdiği eleştirilir.
Kaynaklar:
- [Game Mechanics: Charms and notches](https://saschb2b.github.io/game-mechanics/games/hollow-knight/charms-and-notches)
- [Game Mechanics: Hollow Knight dersleri](https://saschb2b.github.io/game-mechanics/games/hollow-knight/lessons)
- [Geeks Under Grace: Blasphemous](https://www.geeksundergrace.com/gaming/review-blasphemous/)
- [Fextralife: Rosary Beads](https://blasphemous.wiki.fextralife.com/Rosary+Beads)

**KUT'ta nasıl uygulanır:** İki takı yuvası iyi bir başlangıç; yeni bir pasif katman (tespih gibi) ekleme. Bunun yerine takıları bedelli yap: Peri Yüzüğü'nün "ruh çıkamaz" bedeli gibi. Toplam takı sayısını oyun sonunda 10-14 arasında tut. Yuva sayısı belki üçe çıkabilir (bir bossun ödülü), ama her takının bir artısı ve bir eksisi olsun.

### 3.3 Build çeşitliliği: dallar, ama tek odak teşvikli
Salt and Sanctuary'nin büyük yetenek ağacı yüzlerce bileşim sunar; eleştirmenler bir ya da iki dala odaklanmanın verimli olduğunu, ama çeşitliliğin cezalandırılmadığını not eder. Ağaçtaki düğümler silah ve zırh basamaklarını da açar, böylece gelişim eşyayla iç içedir.
Kaynaklar:
- [Fextralife: Salt and Sanctuary Skills](https://saltandsanctuary.wiki.fextralife.com/Skills)
- [God is a Geek: Salt and Sanctuary](https://godisageek.com/reviews/salt-and-sanctuary-review/)
- [Wikipedia: Salt and Sanctuary](https://Www.wikipedia.org/wiki/Salt_and_Sanctuary)

**KUT'ta nasıl uygulanır:** KUT'un dört özelliği (Can, Güç, Dayanıklılık, Tin) yeterli; ağaç yerine silah + zırh ağırlığı + takı + Tin yatırımı ile üç belirgin oyun tarzı hedeflensin: "ağır zırhlı baltacı", "hafif mızraklı", "Tin'e yatırım yapan kam" (ruh ağırlıklı). Tin yatırımı, ileride gelecek yetenekleri güçlendirmeli ki gerçek bir yol olsun.

### 3.4 Sarf ve atılabilir eşyalar: ucuz, durumsal, ölçeklenen
Dark Souls'ta ateş bombası 50 ruha satılır, ucuzdur ama iyi hasar verir; kara ateş bombası nadir ve güçlüdür. Bazı atılabilirler oyuncuyu da etkiler (gübre topağı ikisini de zehirler), bazıları düşmanı çeker ya da iyileşmeyi engeller. Dark Souls II'de düşmanlar da bomba atar.
Kaynaklar:
- [Fextralife: Firebomb](https://darksouls.wiki.fextralife.com/Firebomb)
- [Fextralife DS3: Projectiles](https://darksouls3.wiki.fextralife.com/projectiles)
- [Prima DS3: Typical consumables](https://primagames.com/eguides/dark-souls-iii-eguide-steam/weapons-armor-magic-and-tools/tools/typical-consumables)
- [Wikidot: Dark Souls consumables](https://darksouls.wikidot.com/consumables)

**KUT'ta nasıl uygulanır:** `GoodsData` şimdi yalnızca hikâye taşıyor; birkaç kullanılır sarf eşya eklenebilir: **ateş kesesi** (Kazancı ailesine karşı, ama kuru otta yangın çıkar), **kurt kemiği** (atılınca kurtları çeker), **ardıç dumanı / alas** (kam arındırması; kısa süre ruhun Tin harcamasını durdurur), **kımız tortusu** (az iyileştirir). Kut ile satın alınsın (Yaşlı Kam veya bir tüccar), sayıları 3-10 ile sınırlı, ağaçta dolmasın. Heybe'ye "Eşyalar" sekmesinde kullanılabilir alt bölüm gerekir.

### 3.5 Eşyayı düşmandan ve yerden dağıtma ritmi
Ganimet düşük olasılıklı olunca düşman yeniden doğduğu için "avlanma" doğar; yerdeki eşya ise keşfin ödülüdür. Elden Ring'de Miyazaki, ruh küllerinin düşmanlardan seçildiğini ama asıl ölçünün oynanış olduğunu söyler.
Kaynaklar:
- [Xbox Wire: Miyazaki, Elden Ring geliştirme sırları](https://news.xbox.com/en-us/2022/05/27/from-softwares-hidetaka-miyazaki-on-the-secrets-of-elden-rings-development/)
- [Game Developer: How Elden Ring succeeds](https://www.gamedeveloper.com/blogs/how-elden-ring-succeeds-by-ignoring-20-years-of-open-world-design)

**KUT'ta nasıl uygulanır:** Bölge başına: 1 silah ya da zırh mini bossta, 1 düşük olasılıklı düşman ganimeti (~1/10), 1 takı sapakta, 1 ata tılsımı ruhla açılan yerde, 2-3 hikâye eşyası. Bu oran Bölge 1-3'te zaten oturmuş; Bölge 4-5'te aynı ritim korunmalı.

---

## 4. Büyü ve yetenek sistemleri

### 4.1 Kaynak, dövüşle beslensin
Hollow Knight'ta Soul düşmana vurarak dolar ve hem büyüye hem iyileşmeye harcanır; böylece "iyileşme sistemi dövüş sisteminin kendisi" olur ve her iyileşme önce kazanılması gereken bir açık andır. Büyü ve iyileşme aynı kaynaktan (33 Soul) yer, oyuncu sürekli seçer. Nine Sols'ta Qi yalnızca parry ile kazanılır ve tılsımlara harcanır: savuştur, işaretle, patlat.
Kaynaklar:
- [Game Mechanics: Soul and focus](https://saschb2b.github.io/game-mechanics/games/hollow-knight/soul-and-focus)
- [Hollow Knight Wiki: SOUL](https://hollowknight.wiki/w/SOUL)
- [Switchblade: Nine Sols vs Sekiro](https://www.switchbladegaming.com/action-rpg/vs-sekiro-2/)

**KUT'ta nasıl uygulanır:** Tin zaten kılıçla vurdukça doluyor ve kutas öldürmeye Tin bağlıyor; bu doğru yön. Gelecek kam yetenekleri Tin harcasın, böylece "ruhu çıkarmak mı, yetenek mi" seçimi doğar. Parry'ye de küçük bir Tin ödülü vermek Nine Sols'un "savunma kaynağı doğurur" döngüsünü KUT'a taşır ve parry'yi teşvik eder.

### 4.2 İki kısıt: yuva ve kaynak
Elden Ring'de büyüler hem hafıza yuvası hem FP harcar; büyük büyüler iki-üç yuva tutar, Hafıza Taşları yuva ekler. Oyuncu yorumlarına göre çoğu kişi zaten üç büyüden fazlasını kullanmaz; asıl bağlayıcı kısıt FP'dir. Ender Lilies'te ise kaynak yerine kullanım sayısı ve bekleme süresi vardır.
Kaynaklar:
- [Fextralife: Memory Slots](https://eldenring.wiki.fextralife.com/Memory+Slots)
- [Fextralife: Magic Spells](https://eldenring.wiki.fextralife.com/Magic+Spells)
- [Steam tartışması](https://steamcommunity.com/app/1245620/discussions/0/4333106230734105277)
- [GamesRadar: Elden Ring meta](https://gamesradar.com/elden-ring-players-are-shaping-the-meta-in-real-time-and-there-is-no-easy-mode)

**KUT'ta nasıl uygulanır:** Tek kaynak (Tin) + az yuva yeterli: **iki "kam yuvası"**, ağaçta değişir. Yuvayı artırmak yerine her yeteneğin Tin bedeli farklı olsun. Elden Ring'in çok yuvalı büyüleri gibi karmaşıklık gerekmez; 480×270 HUD'da iki simge okunur.

### 4.3 Ender Lilies: yenilen düşmanın ruhu çağrılır (KUT için kilit örnek)
Ender Lilies'te Lily silah kullanmaz; yenip arındırdığı boss ve mini bossların ruhları ona eşlik eder. Ana yetenekler sınırsız ve beklemesizdir (temel saldırı gibi), alt yetenekler ise büyü gibidir: bekleme süreleri ve sınırlı kullanım sayıları vardır, dinlenme noktasında (respite) dolar. Ruhlar dinlenme noktasında değiştirilir ve ayrı ayrı güçlendirilir: boss ruhları ve mini boss ruhları ayrı malzemelerle. Eleştiriler: kavram ilginç, birden çok ruh aynı anda sahaya sürülebiliyor; ama oyuncular az sayıda güçlü ruha yığılıyor ve ruhların "kişiliği" oynanışta kayboluyor. Devam oyunu Ender Magnolia bu sistemi "homunculus"larla değiştirdi.
Kaynaklar:
- [PC Invasion: Spirit skills](https://www.pcinvasion.com/ender-lilies-skills-relics-guide/2)
- [PC Invasion: Beginner's guide](https://www.pcinvasion.com/ender-lilies-beginners-guide-combat-bosses/2/)
- [KosGames: Spirits guide](https://kosgames.com/ender-lilies-spirits-guide-9914/)
- [Wireframe incelemesi](https://wireframe.raspberrypi.com/articles/ender-lilies-quietus-of-the-knights-review)
- [Russell Troxel incelemesi](https://russelltroxel.com/writing/2021/7/4/ender-lilies-quietus-of-the-knights-review)
- [Backloggd incelemesi](https://www.backloggd.com/u/djyunghoxha/review/753135/)
- [TV Tropes: karakterler](https://www.tvtropes.org/pmwiki/pmwiki.php/Characters/EnderLiliesQuietusOfTheKnights)

**KUT'ta nasıl uygulanır:** Bu, KUT'un kam omurgasına birebir oturur: alp kam olur, kam ise ruhları "tanır" ve çağırır. Öneri: yenilen bossların ve kutu koparılıp bitirilen mini bossların kutu, alp'e bir **ata yardımcısı** olarak katılır. Albastı → kısa gölge ışınlanması; Yelbegen → bir anlık soluk (düşmanı sersemleten rüzgâr); Tepegöz → kaya fırlatma. Ender Lilies'in iki zaafından ders al: (1) çok sayıda ruh değil, **her bossa bir tane**, her biri farklı bir soruya cevap (savunma, hareket, uzak saldırı); (2) ruhun kişiliği korunsun: çağrılınca kısa bir ses, kısa bir söz, ilk çağrıldığında bir yankı. Kullanım sayısı + Tin bedeli, ağaçta dolar. Yaşlı Kam "ruhların adlarını öğretir" (CLAUDE.md, Aşama 7): yetenek ancak adını öğrenince açılsın.

### 4.4 Çağrılan yardımcı yere bağlı olsun
Elden Ring'de ruh külleri yalnızca Yeniden Doğuş Anıtı çevresinde çağrılabilir; sınırına yaklaşınca can barları titrer, çıkınca kaybolurlar. Birçok boss odası anıtsız da çağırmaya izin verir; HUD'daki simge kuralı gösterir.
Kaynaklar:
- [Fextralife: Rebirth Monuments](https://eldenring.wiki.fextralife.com/Rebirth+Monuments)
- [Elden Ring Wiki: Spirit Ashes](https://eldenring.wiki.gg/wiki/Spirit_Ashes)
- [TheGamer: Spirit ashes breakdown](https://www.thegamer.com/elden-ring-spirit-ashes-breakdown/)

**KUT'ta nasıl uygulanır:** KUT'ta güçlü ata çağrıları her yerde değil, **balbal taşlarının ve kurganların yanında** yapılabilsin: ataların yeri. Bu hem hikâyeye uyar (balballar ruh taşıdır) hem dengeyi kurar. Yerde bir "ata sınırı" `HorseZone` gibi dikdörtgen bir alanla verilir. Küçük yetenekler (4.3'teki) her yerde, büyük çağrı yalnızca ata yerinde.

### 4.5 Öğrenme yolları: NPC, eşya, keşif
Hollow Knight'ta büyüler dünyada bulunur (ör. Vengeful Spirit gizli bir mezarlıktan); Salt and Sanctuary'de inanç (creed) seçimi tapınaklardaki tüccarları ve sonları değiştirir, bir tapınağı kirletmek o inancın bütün tapınaklarını düşman yapar. Ender Lilies'te yetenek doğrudan boss zaferinden gelir.
Kaynaklar:
- [Hollow Knight Wiki: Vengeful Spirit](https://hollowknight.wiki/w/Vengeful_Spirit?oldid=194738)
- [Fextralife: Creeds](https://saltandsanctuary.wiki.fextralife.com/Creeds)
- [TV Tropes: Salt and Sanctuary](https://tvtropes.org/pmwiki/pmwiki.php/VideoGame/SaltandSanctuary)

**KUT'ta nasıl uygulanır:** Üç yol: **boss zaferi** (ana ata ruhları), **Yaşlı Kam** (adı öğrenmek; Kut ile değil, bulunan "ad" eşyalarıyla), **keşif** (ruhla açılan sapakta bir ata yankısı küçük bir yetenek öğretir). Salt and Sanctuary'nin creed fikri "Ülgen'e mi, Erlik'e mi kurban" seçimi olarak Üç son'a bağlanabilir: kutsal ağaca bağlanan bezin rengi ileride yön seçimi olur.

### 4.6 Büyü dövüşü ezmesin
Elden Ring'in ilk büyük dengesinde çok sayıda büyünün FP maliyeti düşürülmüş, bazı büyülerin (çok yuvalı) oyunu kırdığı tartışılmıştır. Blasphemous'ta dua (prayer) sistemi tek yuvalı ve çeşitsiz bulunarak eleştirilmiştir: büyü ne çok güçlü ne de sıkıcı olmalı.
Kaynaklar:
- [Push Square: Patch 1.07](https://www.pushsquare.com/news/2022/10/elden-ring-update-1-07-buffs-magic-and-abilities-rebalances-pvp-damage-more)
- [TV Tropes: Elden Ring game breakers](https://tvtropes.org/pmwiki/pmwiki.php/GameBreaker/EldenRing)
- [PC Gamer: Blasphemous incelemesi](https://www.pcgamer.com/au/blasphemous-review)

**KUT'ta nasıl uygulanır:** Kam yetenekleri doğrudan hasar değil, **açık yaratır**: sersemletme, kalkan düşürme, ışınlanma, sesle dikkat çekme. Hasar kılıçta kalsın. Bu, "kut koparma = sıradaki vuruş kritik" ilkesinin genişlemesidir ve souls hissini korur. Bosslar `can_be_ripped` gibi her yeteneğe ayrı bağışıklık bayrağı taşısın.

---

## 5. Çevre etkileşimi

### 5.1 Kırılan duvar iki tarafı da değiştirmeli
İyi bir kırılan duvar, kırılmadan önce neyi kapattığını ve kırıldıktan sonra neyi açtığını tasarlayarak kurulur: yeni bir yol, yeni bir görüş hattı ya da düşmanın yeni cevabı. Yalnızca yok olan engel gösteriden ibarettir. Küçük başla: bir iki önemli parça.
Kaynaklar:
- [Seeles: Environmental destruction (öneri yazısı)](https://www.seeles.ai/resources/blogs/how-to-add-environmental-destruction-that-changes-tactics-to-your-twin-stick-shooter-with-ai)
- [Game Design Skills](https://gamedesignskills.com/?p=31318)

**KUT'ta nasıl uygulanır:** `RockPlug` zaten bu: düğüm çözülür, kaya yuvarlanır, alt yol açılır. Bölge 4'te karşılığı **çürük dal**: ağır saldırıyla ya da baltayla kırılır, kırılınca hem aşağıdaki odaya yol açar hem üstündeki düşmanı düşürür. Kırılabilirlik çizimde okunsun (çatlak kabuk, açık renkli öz).

### 5.2 Etkileşim önceden okunur olsun
Çatlak duvar kırılabilirliği, kol ya da tekerlekli sandık hareketi söyler. Adil olması için etkileşimin işareti, düşmanın tutarlı tepkisi ve oyuncuya değişen arenayı kullanacak zaman verilmelidir. Dark Souls'un gizli duvarları ise sayıca azdır ve bu nadirlik onları değerli kılar.
Kaynaklar:
- [Xboxplay: Environmental interaction](https://xboxplay.games/exploration-worldbuilding/how-to-improve-environmental-interaction-in-games-69997)
- [Vice: Elden Ring gizli duvarlarının tarihi](https://broadly.vice.com/en/article/qjbm8p/be-wary-of-liar-the-weird-history-behind-elden-rings-illusory-walls)
- [Seeles: Puzzle platformer etkileşimleri](https://www.seeles.ai/resources/blogs/how-to-add-environmental-interactions-that-change-combat-to-your-puzzle-platformer-with-ai)

**KUT'ta nasıl uygulanır:** Ruh düğümleri (`SpiritSeal`) zaten tek bir dil: ruh görünce parlar, `spirit_sight` grubu ruh çıkınca gösterir. Bu dili bozma; her yeni etkileşim ya "ruh düğümü" ya da "fiziksel çatlak" olsun, üçüncü bir dil ekleme. Gizli geçitler bölge başına bir-iki ile sınırlı kalsın.

### 5.3 Çevreyi düşmana karşı kullanmak
Klasik örnekler: patlayan fıçılar (Doom), düşmanı ezen düşen nesneler. Sen's Fortress'in yuvarlanan kayası oyuncuyu da düşmanı da ezer. KUT'ta tuzaklar zaten düşmanları da yaralıyor.
Kaynaklar:
- [Giant Bomb: Environment as Weapons](https://giantbomb.com/wiki/Concepts/Environment_as_Weapons)
- [PC Gamer: Sen's Fortress](https://www.pcgamer.com/why-i-love-dark-souls-sens-fortress)
- [Wikiwand: Destructible environment](https://mobileapps.wikiwand.com/en/Deformable_terrain)

**KUT'ta nasıl uygulanır:** Sallanan kütüğün düğümü çözülünce "altındakini ezer" kuralını bilinçli kullan: Bölge 4'te bir Kalkanlı Gölge tam düşen kütüğün altında beklesin. Sarkıtın "yürüyen yaralanır" kuralı düşmana da işlesin; kurtları sarkıtın altına çekmek bir taktik olur. Kazancı'nın döktüğü çorba diğer düşmanları da haşlasın.

### 5.4 Rüzgâr, ateş, su: bölgenin öğesi bir mekanik olsun
Her bölgenin bir öğesi varsa, o öğe hem atmosfer hem oynanış olur. Kontrol edilemeyen öğe (rüzgâr) ritim verir; kontrol edilebilen öğe (ateş) araçtır. Bir öğe hem oyuncuya hem düşmana aynı kuralla işlemeli.
Kaynaklar:
- [Game Design Skills: çevre etkileşimi](https://gamedesignskills.com/?p=31318)
- [Xboxplay](https://xboxplay.games/exploration-worldbuilding/how-to-improve-environmental-interaction-in-games-69997)

**KUT'ta nasıl uygulanır:** Bölge 4 = **rüzgâr**. Belli aralıklarla esen gök rüzgârı (görsel olarak otlar ve bezler önce eğilir, telegraph) zıplamayı uzatır, okları saptırır, ruhu iter. Ruhun ipini rüzgâr gerer; rüzgâra karşı uçmak Tin'i hızlı yer. Yaşayan dünyanın `wind_wave` değeri burada gerçek bir kuvvete bağlanabilir. Tamu = **ateş ve kara su**: Erlik'in nehri bedeni yaralar ama ruhu geçirir (`body_only` katmanının tersi).

### 5.5 Kollar ve kapılar: tek yönlü açılış
Souls kısayolları çoğunlukla "yalnızca bir taraftan açılan" kapı ya da asansördür; bu, oyuncuya kapının ardını görmeden önce önünden dolaşma hikâyesi yaşatır.
Kaynaklar:
- [Game Developer: Cutting through the fog, 1](https://www.gamedeveloper.com/design/cutting-through-the-fog-of-dark-souls-part-one-)
- [Boss Keys: Dark Souls (döküm)](https://amara.org/subtitles/4zZSGmv4Qxsz/en/1/download/The%20World%20Design%20of%20Dark%20Souls%20%20Boss%20Keys.en.txt)

**KUT'ta nasıl uygulanır:** KUT'un ek katmanı: **kapıyı yalnızca ruh açabilir** (öte tarafta düğüm). Ruh duvardan geçemez ama perdeden geçer; perde arkasındaki kol ruhla çekilsin. Süreli düğüm (`hold_time`) ile "ruh açar, beden koşar" bulmacası Bölge 4'te dikey hâle getirilsin: ruh dalın tepesinde düğümü çözer, beden kapanmadan aşağıdan tırmanır.

---

## 6. 2D örnekler

### 6.1 Hollow Knight: merkez + dallanan bölgeler, yumuşak kapı
Team Cherry, Forgotten Crossroads'u dünyanın kavşağı olarak tasarlamıştır: solda mantar diyarı, sağda çöl, altta Gözyaşı Şehri. Oyun önce doğrusal görünür ama hep birden fazla yol vardır. Geliştiriciler sert kapıların çoğunu zamanla yumuşatıp birçok gücü isteğe bağlı yapmıştır. Bölgeler, önceki bölgede bir odaya serpiştirilen dokuyla önceden sezdirilir.
Kaynaklar:
- [PC Gamer: How to design a great Metroidvania map](https://pcgamer.com/how-to-design-a-great-metroidvania-map)
- [Boss Keys: Hollow Knight (döküm)](https://amara.org/subtitles/1YBjcP2T6VPf/en/1/download/The%20World%20Design%20of%20Hollow%20Knight%20%20Boss%20Keys.en.txt)
- [Cornell: Hollow Knight ağları](https://blogs.cornell.edu/info2040/2022/09/12/networks-in-the-game-hollow-knight)
- [GameDev.net: Hollow Knight eleştirisi](https://www.gamedev.net/articles/game-design/game-design-and-theory/hollow-knight-design-critique-r4996/)

**KUT'ta nasıl uygulanır:** KUT'un merkezi Bayterek'tir: üstte dallar (Bölge 4), altta kök ve Tamu (Bölge 5). Ak Yazı'daki kök ağacı bu kavşağın kapısıdır. Bölge 4 ile 5 arasında sıra zorunlu olmasın; ama Tamu'ya erken giren oyuncu ancak kenarlarını gezebilsin (yumuşak kapı: ör. Erlik'in nehri ancak bir takı ile geçilir).

### 6.2 Blasphemous: önce doğrusal öğret, sonra dünyayı aç
Seviye tasarımcısı Enrique Colinet, Cvstodia'yı beyaz tahtadan başlayarak 2D alanları inandırıcı bir 3D yerleşime oturttuklarını ve ilk bölümleri savaşı ve platformu öğretmek için bilinçli olarak doğrusal tuttuklarını anlatır. Eleştirmenler haritanın birbirine bağlılığını ve kısayolları över, ama tek vuruşta öldüren çukurların fazlalığını eleştirir. Blasphemous II'nin haritası Dark Souls'tan beri en iyi bağlı dünya olarak anılır.
Kaynaklar:
- [Game Developer: Blasphemous seviye tasarımı](https://gamedeveloper.com/design/how-i-blasphemous-i-level-design-iterates-on-classic-metroidvanias)
- [Game Developer: Blasphemous II](https://www.gamedeveloper.com/design/making-huge-genre-specific-swings-in-blasphemous-ii)
- [GamesRadar: Blasphemous 2 haritası](https://gamesradar.com/blasphemous-2-has-the-best-interconnected-map-ive-seen-since-dark-souls)
- [TechRaptor: Blasphemous](https://techraptor.net/gaming/reviews/blasphemous-review)
- [Nintendo World Report](https://nintendoworldreport.com/51743)

**KUT'ta nasıl uygulanır:** Dipsiz çukurları Bayterek'te dikkatli kullan: bulut boşluğuna düşen oyuncu ölmek yerine bir alt dala düşsün ve yaralansın; ölümcül boşluk yalnızca açıkça işaretlenmiş yerlerde. Bölgeleri birbirine bağlarken gerçek bir harita taslağı (yukarıdan Bayterek kesiti) çiz ki 2D bölümler inandırıcı bir bütün olsun.

### 6.3 Salt and Sanctuary: tapınak = kontrol noktası + inanç
Kontrol noktaları tapınaklardır; her tapınak bir inanca aittir ve inancın tüccarlarını, tekliflerini, sonlarını belirler. Başka inancın tapınağını kirletmek o inancın tüm tapınaklarını düşman yapar, günah tuzla bağışlatılır. Gelişim büyük bir yetenek ağacındadır; bir iki dala odaklanmak verimli bulunur. Eşya açıklamaları da hikâye taşır.
Kaynaklar:
- [Fextralife: Creeds](https://saltandsanctuary.wiki.fextralife.com/Creeds)
- [Epic Games: Salt & Sanctuary](https://store.epicgames.com/en-US/news/salt-sanctuary-is-the-faithful-2d-soulslike-you-didn-t-know-you-needed)
- [GameSpot incelemesi](https://Gamespot.com/reviews/salt-and-sanctuary-review/1900-6416407/)
- [Steam tartışması: açıklamalarda hikâye](https://steamcommunity.com/app/211420/discussions/0/350540973990319971/?l=greek)

**KUT'ta nasıl uygulanır:** Kutsal ağaçların bezleri bir "inanç" katmanı olabilir: Ülgen'e (ak bez), Umay'a, ya da Erlik'e (kara bez) adanmış ağaçlar. Bez seçimi küçük bir pasif ve sonlara etki versin (Aşama 8 "Üç son"). Kirletme mekaniği gerekmez; ama Erlik'e adanmış bir ağaçta dinlenmenin bedeli (ör. Kut'un yarısı düşer) hikâyeye uyar.

### 6.4 Ender Lilies: düşmanların ruhu oyuncunun silahı
Ender Lilies'te Lily'nin tüm saldırıları ruhlardır; ruhlar yenilen ve arındırılan boss ile mini bosslardan gelir. Ana ruhlar temel saldırı gibi sınırsız, alt ruhlar bekleme süreli ve dinlenmede dolan sınırlı kullanımlıdır. Emanetler (relic) pasif destek verir, ancak dinlenme noktasında takılır. Dinlenmek can, dua ve ruh kullanımlarını doldurur, sıradan düşmanları geri getirir. Bir önizleme onu "hiç gelmeyen Salt and Sanctuary devamı" diye anar.
Kaynaklar:
- [PC Invasion: Spirit skills ve relics](https://www.pcinvasion.com/ender-lilies-skills-relics-guide/3)
- [Ninewiki: Ender Lilies](https://ninewiki.com/?p=2098)
- [God is a Geek önizleme](https://www.godisageek.com/2021/01/ender-lilies-is-like-the-salt-sanctuary-sequel-we-never-got-early-access-preview/)
- [Inverse](https://inverse.com/gaming/ender-lilies-playstation-plus)
- [Filibuster Blog: Ender Magnolia](https://thefilibusterblog.com/ender-magnolia-a-captivating-adventure-review/)

**KUT'ta nasıl uygulanır:** Bkz. 4.3. Ek olarak: KUT'ta ruh zaten bedenden çıkan **oyuncunun kendisi**. Ender Lilies'te ruhlar yanında savaşır; KUT'ta ise ata ruhları ruh hâlindeyken alp'e eşlik etsin ve kut koparmanın türünü değiştirsin (ör. Albastı'nın ruhu yanındayken kut koparma düşmanı karanlıkta kör eder). Böylece mekanik ana fikri (bedenden ayrılma) besler, yerine geçmez.

### 6.5 Nine Sols: savunmadan doğan kaynak, kültürel kimlik
Nine Sols, Taoculuğu siberpunkla birleştiren "Taopunk" bir dünya kurar; sanat yönetimi övülür ama iki tarzın kaynaşmadığı, bazı bölgelerin tekdüze ve haritanın odaları iyi göstermediği eleştirilir. Dövüşte parry Qi kazandırır, Qi tılsımla düşmana yapıştırılıp patlatılır; geç parry de işe yarar ama oyuncuya iç hasar verir.
Kaynaklar:
- [Xbox Wire: Nine Sols Taopunk dünyası](https://news.xbox.com/en-us/2024/09/27/nine-sols-how-we-brought-a-taopunk-world-to-life/)
- [Nintendo Life incelemesi](https://www.nintendolife.com/reviews/switch-eshop/nine-sols)
- [Prima incelemesi](https://primagames.com/reviews/nine-sols-review)
- [Ginx: parry açıklaması](https://ginx.tv/en/nine-sols/parrying-mechanic-explained)

**KUT'ta nasıl uygulanır:** Kültürel kimlik tutarlı kalsın: KUT'ta her öğe tek bir kaynaktan (Türk-Altay inançları) gelir, `docs/kaynakca.md` bunu denetler; Nine Sols'un "iki tarz kaynaşmıyor" eleştirisinden kaçınmak için Bölge 4'ün gök katı da balbal, tamga, keçe dokusu taşısın, "bulut sarayı" gibi yabancı motiflere kaymasın. Büyük bölgelerde oda tekdüzeliğine karşı her 2-3 ekranda bir ayırt edici nesne koy.

### 6.6 Ortak 2D dersi: kamera ve okunurluk
Yan görünüşlü oyunlarda kamera, ileriye bakma (look-ahead), paralaks ve sarsıntı ile hız ve tehlike hissini kurar. Itay Keren'in derlemesi klasik ve modern örneklerle bu teknikleri sınıflar.
Kaynaklar:
- [Game Developer: Scroll Back (Keren)](https://www.gamedeveloper.com/design/scroll-back-the-theory-and-practice-of-cameras-in-side-scrollers)
- [Game Design Skills: 2D kamera tasarımı](https://gamedesignskills.com/game-design/camera-design-2d-side-scroller-games/)

**KUT'ta nasıl uygulanır:** Bayterek'in dikey bölümlerinde kamera yukarı ve aşağı da önden bakmalı (dalış yapan kuş ekranın üstünden gelmeden görünmeli). Boss arenalarında kamera sabitlensin, ruh çıkınca hafif uzaklaşsın.

---

## 7. At ve geniş alan

### 7.1 Binek neden var: büyüklüğü yaşanır kılmak
Miyazaki'ye göre Torrent, Lands Between'in büyüklüğü karşısında oyuncuya pratik bir dolaşma yolu gerektiği için doğmuştur; hayalet at olması anında çağırıp göndermek içindir. Eleştirmenler haritanın asıl gücünün büyüklük değil yoğunluk olduğunu söyler (yaklaşık 80 km² ile çağdaşlarından küçük).
Kaynaklar:
- [Famitsu (İng.): Elden Ring söyleşisi](https://s.famitsu.com/en/news/202201/27249109.html)
- [PlayStation Blog: Miyazaki söyleşisi](https://blog.playstation.com/2022/01/28/an-interview-with-fromsoftwares-hidetaka-miyazki/)
- [Game Developer: How Elden Ring succeeds](https://www.gamedeveloper.com/game-platforms/how-elden-ring-succeeds-by-ignoring-20-years-of-open-world-design)

**KUT'ta nasıl uygulanır:** Bozkır geçitleri yalnızca ata göre ölçeklenmeli: yaya için uzun, atlı için akıcı. Boz At'ın gerçek bir at olması (hayalet değil) KUT'ta bir bedeldir: kazığına döner, kaçar. Bu bedeli koru; Torrent gibi her yerde çağırma ekleme, ama Kazık Yolu'yla erişimi kolaylaştır (zaten var).

### 7.2 Yoğunluk: az ama kaliteli ilgi noktası
Elden Ring diğer açık dünyalardan çok daha az yan uğraş sunar ama her ilgi noktasının kalitesi çok daha yüksektir. Shadow of the Erdtree'de harita ilgi noktaları ve küçük zindanlarla iğne iğne işlenmiştir; FromSoftware "tam açık alan da değil, tam eski zindan da değil" bir karışım istemiştir. Eleştiriler: at bir yerden ötekine gitmeyi zamanla sıkıcı kılabilir; bazı oyuncular hiçbir şeyi kaçırmamak için yürümeye döner.
Kaynaklar:
- [Game Developer: How Elden Ring succeeds](https://www.gamedeveloper.com/blogs/how-elden-ring-succeeds-by-ignoring-20-years-of-open-world-design)
- [PC Gamer: Shadow of the Erdtree haritası](https://pcgamer.com/games/rpg/with-shadow-of-the-erdtree-fromsoftware-wanted-to-build-a-map-thats-not-quite-open-field-and-not-quite-legacy-dungeon-but-instead-blends-the-two-together)
- [PC Gamer: yoğun, zindan ağırlıklı harita](https://pcgamer.com/games/rpg/shadow-of-the-erdtree-s-dense-dungeon-heavy-map-made-me-wish-again-in-spite-of-its-upsides-that-elden-ring-didn-t-go-open-world)
- [AV Club: Elden Ring yorucu](https://www.avclub.com/elden-ring-is-exhausting)
- [GameStar: açık dünya ve dikkat](https://www.gamestar.de/artikel/elden-ring-analysiert-wie-uns-die-open-world-zu-mehr-aufmerksamkeit-erzieht,3380028.html)

**KUT'ta nasıl uygulanır:** Bozkır geçidinde dörtnalla her 15-25 saniyede bir "bakılacak şey" (yazıt, balbal dizisi, ıssız oba, yılkı sürüsü), her 60-90 saniyede bir "inilecek şey" (gizli kurgan, kırık tamga, ağaç). Atlıyken görülen ama atsız girilen sapak (gizli kurgan kalıbı) yürüme ile binişi birbirine bağlar ve "at sıkıcılaşıyor" sorununu önler.

### 7.3 Boşluk bilinçli olabilir: yalnızlık ve yolculuk
Shadow of the Colossus'ta Agro tek yoldaştır ve dünyanın boşluğu yalnızlık duygusunu kurar; at boşluğu geçilebilir kılar ama boşluğun kendisi tasarımın parçasıdır. Ueda, gerçek bir atın her zaman söz dinlemediğini söyleyerek Agro'nun inatçılığını bilinçli yapmıştır. Elden Ring'in Famitsu söyleşisinde de "yalnızlıkta romantizm" tonundan söz edilir.
Kaynaklar:
- [Wikipedia: Shadow of the Colossus](https://en.wikipedia.com/wiki/Shadow_of_the_Colossus)
- [Game Developer: The art of SotC, Agro'yu tasarlamak](https://gamedeveloper.com/design/the-art-of-shadow-of-the-colossus-3-6-designing-agro)
- [Siliconera: Colossi nasıl doğdu](https://www.siliconera.com/how-shadow-of-the-colossus-colossi-came-to-life/)
- [Team Ico Wiki: Agro](https://teamico.fandom.com/wiki/Agro)
- [Game Developer: SotC sonuç](https://gamedeveloper.com/design/shadow-of-the-colossus-6-6-conclusion)

**KUT'ta nasıl uygulanır:** Bozkır geçitleri savaşsızdır; bu doğru, boşluğu doldurma. Ama boşluk "ölü" olmasın: rüzgâr dalgası, toygarlar, Kuş Yolu'nda kazlar (zaten var). Boz At'a küçük bir inat ekle: ilk binişte ya da ruh çıkınca huysuzlansın; kutu koparılmış bir hayvan olduğu için hikâyeye de oturur. Asena'nın geçit ortasındaki ağaçta beklemesi yalnızlığa ölçü koyar.

### 7.4 Hız katmanları ve ivme
Binek tasarımında yürüme, koşu ve dörtnal eşikleri; hız arttıkça dönüş hızının düşmesi; yürüyüş tipinin (gait) gerçek hıza göre animasyonu seçmesi önerilir (Red Dead Redemption 2'de her yürüyüşün en az, ideal ve en çok hızı vardır). Paralaks ve kamera yumuşatması hız hissinin büyük kısmını taşır.
Kaynaklar:
- [Game Developer: Rockstar'ın at arayışı](https://gamedeveloper.com/design/rockstar-s-quest-for-the-ultimate-video-game-horse)
- [Conan Exiles binek wiki](https://conanexiles.com/wp-content/wiki/1070301191.html)
- [Unreal forumu: yan kaydırma hareket teorisi](https://forums.unrealengine.com/t/shipscroller-side-general-movement-theory/1525866.md)
- [The Mane Quest: oyuna at eklemek](https://www.themanequest.com/blog/2024/7/16/adding-horses-to-your-game-tips-resources-dos-and-donts)

**KUT'ta nasıl uygulanır:** `Ride` zaten yavaş hızlanma ve dönmeden önce yavaşlama içeriyor. Eksik olan: dörtnalda kameranın ileriye bakma mesafesinin hızla büyümesi (480 piksel genişlikte en az 150-180 piksel ileri) ve dörtnalda paralaks katmanlarının belirginleşmesi. Hendek atlama (Ak Yazı) gibi "yalnızca dörtnalda" engeller hızın kendisini bir anahtar yapar; Bölge 4-5'e geçmese de bozkırda her geçide en az bir tane.

### 7.5 Atlı dövüş ve görüş mesafesi
2D atlı dövüş için kalkan konumu, mızrak konumu ve at hızının dengelenmesi önerilir (Nidhogg örnek gösterilir). Agro'da at üstünden dövüş bazı devleri yenmenin ana yoludur. Bir eleştirmen Torrent ile "hemen her şeyden kaçılabildiğini" not eder: binek dövüşü bozabilir.
Kaynaklar:
- [GameDev.net: 2D platformda binicilik ve atlı dövüş](https://ehe.gamedev.net/forums/topic/708388-riding-and-mounted-combat-in-2d-platformer)
- [Giant Bomb: Agro](https://giantbomb.com/wiki/Characters/Agro)
- [Game Developer: How Elden Ring succeeds](https://www.gamedeveloper.com/blogs/how-elden-ring-succeeds-by-ignoring-20-years-of-open-world-design)

**KUT'ta nasıl uygulanır:** Atlı vuruşun hasarı hıza bağlı (zaten var) ve vurulunca düşmek iyi bir bedel. Kaçış sorununa karşı: `HorseZone` dışında binilemez, bu yüzden boss ve zindanlar ata kapalı kalsın. Aşama 8 "Binişi derinleştirme" için öneri: atlı bir mini boss (ör. hanın atlı balbal ruhu) yalnızca bozkırda, at üstünden yenilen bir karşılaşma: SotC'nin "at dövüşün aracıdır" fikri.

### 7.6 Açık alanda yön bulma: uzak hedef + yakın kırıntı
Geniş alanda oyuncu harita yerine uzak bir işarete ve yol boyu küçük işaretlere göre yürür; bir akademik çalışma Elden Ring'i Tim Ingold'un "yolculayarak yön bulma" kavramıyla okur.
Kaynaklar:
- [Images (AMU): Elden Ring ve Ingold](https://pressto.amu.edu.pl/index.php/i/article/download/38613/32894/85045)
- [Game Developer: weenie taksonomisi](https://gamedeveloper.com/design/a-taxonomy-of-weenies-the-landmarks-that-define-i-ghost-of-tsushima-i-)

**KUT'ta nasıl uygulanır:** Bozkırda Bayterek uzak hedef, balbal dizisi yakın kırıntı. Kaz sürüsünün Bayterek'e uçması (GooseFlock) bir yön oku olarak bilinçli kullanılsın: kazlar her zaman geçidin "ileri" yönüne uçsun.

---

## Özet: KUT için en önemli 12 çıkarım

1. **Ağ gibi dünya, dar yol:** Bayterek'in Dalları ve Tamu birbirine ve eski bölgelere en az bir beklenmedik kısayolla bağlansın; her bölge kendi başlangıç ağacına dönen bir halka olsun.
2. **Kısayol eve dönüş anıdır:** Kısayol açıldığında tanıdık ağaç ya da Asena aynı karede görünsün; Bayterek'te kısayol ruhla açılan `RootBridge` olsun.
3. **Ağaç aralığı bir gerilim bütçesidir:** İki ağaç arası 3-5 dakika, ağaçtan boss kapısına düşmansız 20-30 saniyelik gerilim koridoru.
4. **Her bölgenin bir manzara karesi ve kırıntıları:** Ufuktaki Bayterek bayrak; balbal, kurgan ve bez bağlı ağaç ekmek kırıntısı.
5. **Ruh, KUT'un gözetleme ve keşif aracıdır:** Pusu ve sapaklar ruhla önceden görülebilsin; her bölgede en az bir sapak ruh mekaniğinin yeni bir kullanımını öğretsin.
6. **Düşmanı değil kurulumu tasarla:** Eski aileleri (Kalkanlı Gölge, kurt, okçu, Kazancı) dar dal, bulut boşluğu ve rüzgârla yeni sorulara dönüştür; her bölgeye bir mini boss.
7. **Bölge 4'ün öğesi rüzgâr:** Önceden okunan esintiler zıplamayı, okları ve ruhun ipini etkilesin; aynı kural düşmana da işlesin.
8. **Ender Lilies dersi, kam yorumuyla:** Yenilen her boss bir ata ruhu (tek, kişilikli, farklı bir soruya cevap) verir; Tin + kullanım sayısı ile çalışır, ağaçta dolar, adını Yaşlı Kam öğretir.
9. **Yetenekler hasar değil açık yaratsın:** Kut koparma ilkesinin genişlemesi; hasar kılıçta kalsın, souls hissi korunsun.
10. **Eşya azdır ve bedellidir:** İki-üç takı yuvası, her takının artısı ve eksisi; yeni pasif katman ekleme. Birkaç ucuz, sınırlı sarf eşya (ateş kesesi, kurt kemiği, ardıç dumanı) Heybe'ye girsin.
11. **Açıklama üç katmanlı:** İşlev, sahip, hanın suçuna bir ima; aynı olayı iki eşya iki açıdan anlatsın.
12. **Bozkırda yoğunluk ritmi:** Dörtnalla 15-25 saniyede bir bakılacak şey, 60-90 saniyede bir inilecek sapak; boşluk bilinçli, at gerçek ve biraz inatçı, kamera hızla ileriye baksın; boss ve zindanlar ata kapalı kalsın.
