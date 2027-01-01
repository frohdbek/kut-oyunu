# Proje: KUT — Türk Mitolojisi 2D Pixel Art Souls-like

> Bu dosya projenin ana tasarım belgesidir. Her oturumda önce bunu oku.
> Kodu yazarken buradaki kurallara uy. Tasarım değişirse bu dosyayı da güncelle.

## 1. Özet

- **Tür:** 2D yandan görünüşlü (side-scroller) aksiyon, souls-like
- **Görsel:** Pixel art, karanlık ve atmosferik, sınırlı renk paleti
- **Tema:** Türk ve Altay mitolojisi
- **Motor:** Godot 4.x (GDScript)
- **Platform:** PC (Windows / Linux / macOS), klavye + gamepad
- **Hedef:** Önce oynanabilir bir "dikey kesit" (1 bölge + 1 boss), sonra genişletme

## 2. Hikâye

Evren üç katmandan oluşur: **Gök** (Ülgen'in katı), **Yer** (insanların dünyası) ve **Yeraltı** (Erlik Han'ın ülkesi). Katmanları evrenin ortasındaki **Bayterek** (Hayat Ağacı) bağlar. Kutlar dallarında doğar, boylar kökünden türemiştir.

Bayterek'in kökü çürüyor. Katmanlar arasındaki sınır çözülmüş, kutlar yerlerinden kopmuş, yeryüzü kara yaratıklarla dolmuştur. Herkes bunu Erlik'in işi sanır.

Oyuncu, kutu bedeninden kopmuş ama ölmeyen genç bir **alp**tir. Bozkurt **Asena**'nın rehberliğinde bozkırdan Bayterek'in dallarına çıkar, sonra köküne iner ve Erlik Han'la yüzleşir.

### Hikâyenin omurgası (oyuncu parça parça öğrenir)
> Son hâli, üç son ve uygulama sırası: `docs/hikaye_son.md`. Ana çizgi **sayılan taşlar**: han insanları taş diye saydı, sonunda kendi halkını da. 
- **Kam sınavı:** Alp'in kutu bir lanetle kopmadı. Kam soyundan gelir, ata kamların ruhu ona "bastı" (İnan). Kamlık öğrenilmez, seçer; kaçan delirir, dönen kam olur. Bedenden ayrılmak, alp'in farkında olmadan geçtiği kam sınavıdır. Ata yankıları onu seçen ruhlardır. Sınavın sonu kesik başla dünyayı seyretmektir: bedenini bırakıp katmanlar arasında yol bulmak
- **Asıl sır:** Kökü Erlik bozmadı. Alp'in kendi boyunun **hanı** (adı anılmaz, "boyun hanı"), savaşları kazanmak için Erlik'e "kökü ve kutu" adadı, kimin olduğunu söylemedi. Vade gelince Erlik "ya sen, ya onlar" dedi; han boyunu verdi, boyun adını yazıttan sildi ve obanın kutlu kayınını **kendi eliyle kesti**. Ata ruhları adandı ama teslim olmadı, son tuttukları kişi alp'tir. Han suçunu gizlediği için kendisi de Erlik'in oldu. Erlik yalnızca kendisine verileni alıyor. Alp'in adı (**Kayın Alp**) yalnızca Kam sonunda söylenir. Alp ile han yalnızca aynı boydandır
- **Bosslar bozulmanın sonuçlarıdır:**
  - **Albastı:** Kutu taşıyan ve çocuğu koruyan Umay, kurbanla kesilen kayından elini çekti. Al karısı o boşlukta serbest kaldı
  - **Yelbegen:** Gök düzeni çözüldü. Ülgen ayın yaralarını artık saramıyor, yedi baş ayı yiyor
  - **Tepegöz:** Ondan eskidir. Bir çobanın suçu Oğuz'a dev doğurdu (Dede Korkut). Han'ın suçuna tutulan aynadır; bozulma onu yeniden uyandırdı
  - **Kara Kuş:** Ağacın tepesindeki gök kuşu. Kökü satan boyu suçlu görür, alp'i de boyuyla yargılar. Yavrularındaki kara düğümü ruh çözünce suçun alp'te olmadığını anlar (Bölge 4)
  - **Erlik Han:** Saf kötü değil, **alacaklıdır**. Kötü ruhların başıdır ama Tanrının sözüyle "günahını gizleyen onun halkıdır". Han'ın kendisine verdiğini alıyor. Ülgen'le eski dostluğu, eski düzenin bir parçası olduğunu gösterir
- **Asena'nın sırrı:** Boyun ata kurdudur ve alp'in kam olarak ana-hayvanıdır. Ataları bir zaman ilk çıkılan yerden, kökün dibindeki ata mağarasından çıkarmıştı (Ergenekon motifi). Alp'i şimdi oraya geri götürüyor
- **Öğrenme sırası:** Oba'da oyuncu bunu bir lanet sanır. Kara Orman'da ataların onu çağırdığını, Tepegöz'ün Mağarası'nda bir suçun dev doğurduğunu öğrenir. Bayterek'in Dalları'nda suçun boyda olduğu, Tamu'da hanın ne verdiği ortaya çıkar

**Anlatım tarzı:** Az konuşma, çevreden ve eşya açıklamalarından anlaşılan hikâye (souls tarzı). Diyaloglar kısa ve gizemli. Hikâye hiçbir yerde doğrudan anlatılmaz.

| Parça | Nerede | Durum |
|---|---|---|
| "Kutun gitti, tının duruyor. Soluğu olan ölmez" | Oba giriş ağacı, Asena'nın ilk sözü | Var |
| "Seni çağıran düşman değil, ataların" | Oba giriş ağacı, Asena | Var |
| Kaçan delirir, dönen kam olur | Oba bozkırı, Boz At'ın düğümünün yanında yankı | Var |
| Ata tılsımı: kam soyunun kutu | Eşya açıklaması | Var |
| Kara Gölgeler: hanın zaferlerinin balbal ruhları | Gölge zırhı açıklaması | Var |
| Umay'ın eli çekildi | Orman ağzı ağacı, Asena | Var |
| Ülgen ayın yarasını saramıyor | Orman içi ağacı, Asena | Var |
| Bir çobanın suçu dev doğurdu, bir hanın suçu ne doğurur? | Mağara ağacı, Asena | Var |
| Kesik kutlu kayın kütüğü, "kim kesti, kime verdi?" | Oba yüzeyi, yankı | Var |
| Balbal dizisi ve hanın zafer yazıtı: adak, silinen ad, damganın izi | Kurgan Yazısı | Var |
| Dizinin sonunda yüzü boş taş | Kurgan Yazısı | Var |
| Gömülen satırın iki yarısı: "Kökü adadım, kutu adadım" (`KirikYazit`, `GoodsData.completed`) | Oba'nın gizli odası ve Tamu, adakların odası | Var |
| "Töz, kök demektir. Han ağacı değil, bizi adadı" | Tamu, adakların odası, ata yankısı | Var |
| Boyun damgalı son taşlar: "Yine de saydım" | Tamu, adakların odası | Var |
| Göçen obanın ocakta bıraktığı kırık tamga | Ak Yazı, eşya açıklaması | Var |
| Kara düğümlü yavrular, suç kimde | Kara Kuş'un yuvası, yada taşı açıklaması | Var |
| Erlik: "Adadı, bekledim. Günü geldi, sordum. Seçti." | Tamu otağı, yankı | Var |
| Hanın ruhu: "«Ya sen, ya onlar» dedi. Ne dediğimi sorma." | Tamu otağı, zincirli han; ruh yaklaşınca | Var |
| Ölü kam: üç karşılaşma, "Biz gitmedik. Son tuttuğumuz sensin", kamlık andı | Kurgan Yazısı, Kara Orman'ın kök geçidi, Yer Ucu; yalnızca ruh görür | Var |
| Asena: "Seni buraya ilk ben getirmedim. Atalarını buradan ben çıkarmıştım" | Kökün dibi | Var |

**Kaynaklar:** Mitolojik unsurların kaynakları ve denetimi `docs/kaynakca.md` içindedir. Yeni bir unsur eklenince oraya kaynağı (yazar, kitap, sayfa) ya da `[YORUM]` / `[UYDURMA]` etiketiyle yazılır. Odak İslam öncesi Orta Asya, Göktürk, Uygur, Oğuz ve Altay-Sibirya inançlarıdır

## 3. Temel Oynanış Döngüsü

Keşfet → Düşmanlarla savaş → **Kut** topla → Kutsal ağaçta dinlen → Gelişim yap → Boss'u yen → Yeni bölgeyi aç

## 4. Mekanikler

### Hareket
- Yürüme, koşma, zıplama. Zıplamak stamina harcar (`jump_stamina_cost`), stamina bitince zıplanmaz; atın zıplaması bedelsizdir
- **Platformdan inme:** Aşağı + zıpla (`Player.try_drop`); ayağın altı bütünüyle tek yönlü platformsa içinden iner, sağlam zeminde olağan zıplamadır
- **Düşmanın bedeni yol keser** (`Player._stop_at_enemies`, `Enemy.blocks_body`): yürüyerek, koşarak ya da saldırarak içinden geçilmez, üstünden zıplanır, takla geçer. Ruhani ve uçan yaratıklarda `EnemyStats.blocks_body` kapalıdır. Boss da keser; hayalet Albastı kesmez
- **Takla / kaçınma (dodge roll):** Kısa süreli dokunulmazlık (i-frame, ~0.25 sn)
- **Geri takla:** Bakılan yönün tersine atılan takla arkaya gider, alp dönmez (`back_roll_window`)
- Merdiven / sarmaşık tırmanma
- **Düşme hasarı** (`Player._track_fall`, `PlayerStats` "Düşme" grubu): 14 karoya kadar yaralamaz, 30 karoda öldürür; atta düşüşün %60'ı sayılır ve yaralayan iniş attan düşürür. `Level.fall_scale` bölümün payıdır (Bayterek 0.5). Haritayı değiştirince `tools/environment/fall_audit.gd` ile yüksek inişlere bak; `tests/test_dusme.gd` denetler
- Kenara tutunma (ileride)

### Dövüş
- **Hafif saldırı** (üç vuruşluk kombo, üçüncüsü yere serer) ve **ağır saldırı** (şarj edilebilir)
- **Duruma bağlı saldırılar:** Havada (yere basmadan bir kez, isabet oyuncuyu kaldırır), koşarken (atılarak) ve takladan çıkarken. Havadan vuruş %45 daha ağırdır (`PlayerStats.air_power`). Hepsi hafif saldırı tuşuyla; her silah kendi saldırılarını `WeaponData` içinde verir
- **Bitirici vuruş:** Kutu koparılmış düşmanın yanında hafif saldırı. Oyuncu bu sırada yaralanmaz, vuruş kritiktir, Tin kazandırır
- **Kalkan / savuşturma (parry):** Doğru zamanlamada düşmanı sersemletir, ardından kritik vuruş
- **Dayanıklılık (stamina):** Saldırı, takla, koşma ve blok stamina harcar; kendiliğinden dolar
- Saldırılar iptal edilemez, animasyona bağlıdır (souls hissi için önemli)
- **Darbe gücü** (`AttackData.force`): `LIGHT` sarsar, `HEAVY` daha uzun sendeletir, `LAUNCH` savurup yere serer (`Fallen` durumu). Tepki için önce düşmanın duruşu (`poise`) kırılmalı. Yatan düşman yaralanır ama yeniden savrulmaz. Bosslarda `Fallen` yoktur, serilmezler
- **Alp'in savrulması** üç kademedir: hafifte sarsılır, ağırda ayağı kayar, en ağırda havalanıp yere çarpar ve doğrulur; baş, saç ve kumaş gecikmeli gelir. Kontrol üçünde de 0,35 sn'de döner, doğrulmanın sonu yalnızca görüntüdür (OT-205)
- **Silahlar** `data/weapons/` içinde; her silahın kendi saldırıları ve kendi alp çizimi (`WeaponData.sheet`) vardır. **İki silah yuvası** vardır (`GameManager.weapon_slots`): F ikisi arasında geçer, Heybe'den seçilen silah boş yuvaya, yoksa eldeki yuvaya girer. Bulunan silah, zırh, takı ve büyü kendiliğinden kuşanılmaz, heybeye girer (OT-118); silah yalnızca dururken değişir. Bulunan silahlar ve yuvalar kayda geçer. Yeni silah: `Player.weapons` listesine ekle, `WeaponPickup` ile dünyaya koy
- **Kalkan yarma** (`AttackData.breaks_guard`): Kalkanlı düşman hasar almaz ama sersemler, sıradaki vuruş kritiktir
- **Vuruş hissi:** Her darbe türünün sayıları `data/impacts/` içinde (`ImpactData`): hafif < ağır < seren < kritik; parry en parlağı, boss'un ölümü hepsinin üstünde. `GameFeel.play_hit` seçer ve oynatır; saldırının kendi `hit_stop_frames` ve `shake` değerlerine eklenir
- **Ağır çekim** kare atlayarak yapılır (`GameFeel.slow_motion`), `Engine.time_scale` kullanılmaz. Yeni karakter ve nesne `GameFeel.is_frozen()` iken ilerlememeli. Bitiriciye eklenen duruş oyuncuyu kilitler, uzatma
- **Sarsıntı** tek sayıdan ayarlanır: `GameFeel.shake_strength` (0 kapatır). Dev yere inince `GameFeel.quake`: yer dalga dalga sallanır, iri toz iki yana yürür (Tepegöz'ün sıçrayışı). Toz ve parça yerleri bölüme göredir: `global_position` ver

### Bedenden ayrılma (oyunun ana mekaniği)
- Alp'in kutu bedeninden kopuktur: Q ile ruhu çıkar, bedeni diz çöküp olduğu yerde kalır
- **Ruh** uçar, bedene bir iple bağlıdır, duvardan geçemez ama **ruh perdesinden** geçer (`SpiritVeil`, `spirit_veil.gdshader`: köklerden bir kemerin içini doldurur (`perde_kemeri.gd`, Tamu'da `perde_kemeri_ulu.gd`), içinde öte yanın yansıması, dönen ışık ve tamgalar; bedeni geri iter ve parlar, açılınca boş kemer kalır; `perde_*` sesleri; kemer çaprazdır, bir ayağı alp'in önünde öbürü arkasında çizilir, alp soldan geliyorsa `from_left` açılır). Dünya gök rengine bürünür; ataların yankıları yalnızca o zaman görünür
- **Tin:** Ruh dışarıdayken azalır; bedendeyken ve kılıçla vurdukça dolar. Bitince ruh döner
- **Kut koparma:** Ruh yakındaki düşmanın kutunu koparır; düşman sersemler, kalkanı düşer, sıradaki vuruş kritiktir. Bosslara işlemez (`EnemyStats.can_be_ripped`)
- **Ruh kılıcı** (`GameManager.SPIRIT_BLADE`): Tepegöz'ün başını kesen kınsız kılıç ruhun olur. Ruh dışarıdayken K (hedef yokken J) savurur, vuruş başına 6 Tin; kırılan duvarı, nesneleri, sarkıtı, kütük ipini, dikeni keser, kolu uzaktan çeker (`cuttable` grubu)
- **Fırlatılma** (`Player.fling`, `is_flung`): kara su ve Erlik'in kut çekişi alp'i yere değene kadar savurur
- **Bedeli:** Ruhsuz beden savunmasızdır, daha çok yaralanır ve vurulunca ruh geri çekilir
- **Ruh mührü** (`SpiritSeal`) yalnızca ruhla çözülür, bağladığı nesneyi (`bound`) kalıcı açar: perde (`SpiritVeil`), kök köprü (`RootBridge`), sallanan kütük veya kaya tıkacı (`RockPlug`). Yeni nesne bağlamak için `open(instant)` yeter
- **Süreli düğüm** (`hold_time`, altın rengi) bir süre sonra geri bağlanır (`close()`); beden o arada perdeyi geçerse kalıcı çözülür. Düğüm, perdenin dibindeki bedenin erişiminden (252 px) uzağa konur
- **Ata tılsımı** (`TinRelic`) Tin'i kalıcı artırır
- Sayılar `PlayerStats` "Ruh" grubunda, `Spirit` ve `TinComponent` içinde. Nesneler `scenes/objects/spirit/`
- `spirit_sight` grubundakilere ruh çıkınca ve dönünce `show_spirit(active)` çağrılır. Bedenleri durdurup ruhu geçiren engeller (diken duvarı, dar yarık `rock_crack.tscn`) 6. fizik katmanındadır (`body_only`)

### Kut ile bedenin birliği
- Erlik'in üçüncü formunda açılır (`GameManager.UNITY`). Ölünce ya da savaş yarım kalınca silinir (`ErlikHan.reset`, `GameManager.from_dict`), Erlik yenilince kalıcı olur ve her yerde kullanılır. **G** (sol çubuğa basış) açar, kapatır (`Player.unite`, `is_united`)
- Dövüş aynıdır, yalnızca görünüş değişir: alp gök rengine bürünür (`PlayerVisual.unity` → `character.gdshader` içinde `kut`), Tamu'da ışığı artar
- Tin sürekli azalır, bitince kendiliğinden kapanır; bu sırada vuruş Tin doldurmaz ve Q çalışmaz. Dinlenince ve yutulunca kapanır. Sayılar `PlayerStats` "Birlik" grubunda

### Zehir
- `AttackData.poison` (toplam can) ve `poison_time`; `Poison` düğümü yürütür. Can barı yeşile döner, yanında kalan saniye yazar. Kımız ve dinlenmek siler; `TalismanData.poison_resist` azaltır (Arbağ takısı). Örs Kurbağası ve Erlik'in kamçısı zehirler

### Kam yetenekleri
- **Büyüler** (`data/spells/`, `SpellData`): Tin harcar; üç yuva (`GameManager.spell_slots`, `active_spell`). C (RT) seçili büyüyü yapar; V (sol ok) kısa basış sıradaki yuva, basılı tutunca **davul çemberi** (`SpellWheel`): dünya ağırlaşır (`GameFeel.slow_hold`), yön tuşuyla seçilen büyü tuş bırakılınca seçili yuvaya girer. Heybe'nin **Kam** sekmesinden de takılır. Aldaçı'nın halkasında büyü yapılmaz. Yalnızca bedendeyken, yerde başlar (`Cast` durumu); etki `cast_moment` anında çıkar, Tin o an ödenir, önce vurulursa boşa gider
- **Davul kuralı:** Kam davulu (`kam:davul`) bulunmadan büyü yapılmaz (`GameManager.knows_drum`) ve yuvalar görünmez; önce bulunan büyü öğrenilir, bekler. Davul alınınca üç vuruşta üç yuva belirir. Bu kuraldan önceki kayıtlar muaftır (`is_drum_waived`)
- **Bekleme** (`SpellData.cooldown`): Büyü bitince başlar (4–24 sn), yuvada saat yönünde açılan karanlık dilim ve kalan saniye; dinlenince sıfırlanır
- **HUD:** Kemerin sağında üç küçük davul (`SpellSlots`): seçili olan büyük ve altın kenarlı, altında tuşu ve bedeli; Tin yetmezse söner, Aldaçı susturunca üstü çizilir
- İlke: büyü hasar değil açıklık yaratır ve **her büyü kendine benzer**: kendi hareketi (`alp.gd` `Cast_<id>` satırı), sesi (`sounds`) ve dünyadaki etkisi (`scenes/objects/spells/`, `SpellEffect`'ten türer; çizimler `tools/environment/spell_props.gd`). Yeni büyü: `SpellData.Effect` ekle, `cast` içinde işle, `Player.spells` listesine koy, bu üçünü ve simgesini yap. Öğrenilen yerde `SpellPickup`
- **Büyü hasarı:** Saldırı büyüsünün tam isabeti kılıcın ağır vuruşunun 1,5–2,5 katıdır, iten ve sersemleten daha az vurur (tablo `docs/oyun_testi.md`, OT-204). Boss ve mini boss'a %70'i işler (`SpellEffect.BOSS_SHARE`)
- **Davul** (vuruş başına 12 Tin): C basılı tutulursa üç vuruş: ilki sarsar, ikincisi kalkanı düşürür (`Enemy.rattle`), üçüncüsü yere serer (`kam_davul`, `_2`, `_3`). Kurgan Yazısı'nda balbal dizisinin dibindeki kam mezarında
- **Alazlama** (30 Tin): Dört saniye yanan ateş çemberi (`FireRing`): kenarından geçen yanar, ruhani yaratık (`EnemyStats.is_spirit`) giremez ve 1,6 kat yanar. Ata odasında, Sarı Albastı yenilince
- **Aba Töz** (40 Tin): Ardında ayı dikilir (`BearGuard`): 12 saniye ya da üç darbe boyunca hasar yarıya iner, alp sendelenmez, her darbede pençe vurana iner (`Boons.guard`). Kara Orman'ın kök geçidinde
- **Kut Çekme** (25 Tin): C basılı tutuldukça kutu kopmuş düşmanlardan iplikle can akar (`KutThreads`, saniyede 18, en çok 2,6 sn); yürüyünce kopar. Canı %40'ın altındaki sıradan düşmandan da az akar. Bitiriciyi harcar. Balbal Beyi'nin ödülü
- **Yel Soluğu** (30 Tin): Yerde yürüyen dar hortum (`Whirlwind`, 200 px): önüne çıkanı taşır, duvara çarpanı ezer, okları geri çevirir (`Projectile.turn_back`), yel düğümlerini ve Hollotuk'u dağıtır (`wind_things`). Boss ve mini boss taşınmaz. Kara Kuş yenilince yuvada belirir; ondan önce hiçbir yol bu büyüyü istemez
- **Böri Çağrısı** (50 Tin): Asena'nın gölgesi (`WolfShadow`) altı saniye kalır, en yakın düşmana üç kez atılır; sonuncusu yere serer. Yayuçı'nın ödülü

### At
- **Boz At** (`scenes/objects/horse/`): Kurgan Yazısı'nın batı kazığının yanında, girişten sonra düğümsüz bekler. Oba'da at ve kazık yoktur, yalnızca boş bir kazık ve doğuya giden izler. Giriş bölümünde bulunur ve alışır; düğümü (`SpiritSeal` → `Horse.open`) yalnızca atı bulmamış eski kayıtlarda çözülür; bulunduğu `at:boz_at` ile kayda geçer. Bağlama kazığının yanında bekler, E ile binilir, E ile inilir
- Ata yalnızca açık yerlerde binilir (`HorseZone`, dikdörtgen). Alp dışına çıkınca kendiliğinden iner; at bırakıldığı yerde durur, bekler, sıkılınca otlar (dinlenince ve dirilince de). Bozkırın dışında (kuyunun dibinde) bırakılırsa kaybolur, ıslıkla gelir. Binilen yerler: Kurgan Yazısı, Ak Yazı ve Yer Ucu; dağ eteği kısa ve kuyulu olduğu için atsız. Başka bozkırda (`needs_seal` kapalı `Horse`) at girişte görünmez, çağrılınca gelir
- **Atlı bölge geçişi:** Bozkır çıkışına atlı giren alp öbür bölgede de atlı başlar (`GameManager.travel_mounted`); varış yeri o bölgenin `HorseZone` alanında olmalı. At alp'in altındadır
- **Çizim sırası:** At, binicinin katmanında ve hemen arkasındadır (`Horse._draw_under_rider`); araya hiçbir şey giremez
- **Atı çağırma** (H / aşağı ok, `call_horse`): At bulunmuşsa ve alp `HorseZone` içindeyse ıslığa koşup gelir (`Horse.summon`, `Mode.CALLED`), yanında bekler. Bölge dışında gelmez (`Player.horse_call_refused`)
- **At sesleri:** Toynak hıza ve zemine göre (`hoof`, `hoof_walk`, `_stone` çeşitleri; `Player._hoof_sound`), kişneme (`horse_neigh`), burun (`horse_snort`), soluk (`horse_breath`), ıslık (`horse_whistle`)
- **Kazık Yolu** (`HitchingPost`, `MapScreen.open_road`): Dokunulan kazık bağlanır (`kazik:<id>`). At bulunmuşsa ve başka bağlı kazık varsa E ile harita açılır, yalnızca bağlı kazıklar seçilir; alp seçilen kazığa atlı varır. Can ve kımız dolmaz, düşmanlar doğmaz ama bölüm yeniden yüklenir; yolculuk kaydeder. 480 px içinde uyanık düşman varsa yola çıkılmaz. Kutsal ağaçlar dinlenme ve diriliş yeri olarak kalır, her geçidin ağacının yanında bir kazık durur. Kazıklar `HitchingPost.POSTS` listesindedir: `kurgan_bati`, `kurgan_agac`, `ak_bati`, `ak_dogu`, `yer_ucu`
- **Atlı** (`Ride`): Dörtnal stamina harcamaz, at yavaş hızlanır ve dönerken önce yavaşlar, zıplanır. Tek karoluk basamağı tuşsuz aşar (`ride_step`); geç zıplanıp duvara dayanan at üstüne çıkınca eski hızıyla sürer (`ride_carry_time`). Hafif saldırı atlı vuruştur (`WeaponData.ride_attack`, `RideAttack`): hasar hızla artar (`ride_damage_min`–`max`), isabet yere serer. Takla, blok, kımız ve ruh yoktur. Sayılar `PlayerStats` "At" grubunda
- **Bedeli:** Atlıyken vurulan alp attan düşer (`ride_fall_duration` sersem kalır), at şahlanır ama yanında kalır. Yele Bağı takılıysa ilk vuruş yalnızca yaralar (`TalismanData.ride_guard`), dinlenince yeniden tutar
- Atın çizimi `at.gd`: Walk, Trot, Gallop hıza göre (`Horse._gait`), Halt dizgin çekilince, Jump kareleri dikey hıza göre, Rear, Graze; binen alp her alp sayfasının `Ride`, `Ride_move`, `ride_*` satırlarıdır, at ayrı çizilir ve dörtnalda karesi binenin karesini izler

### Ölüm ve Kut
- Düşman öldürünce **Kut** (ruh parası) kazanılır
- Ölünce tüm Kut ölüm yerine düşer; oyuncu son dinlendiği ağaçta dirilir
- Ölüm yerine tekrar ulaşılırsa Kut geri alınır; yolda tekrar ölünürse kaybolur

### Tutanlar: ölüm sayacı
- `Tutanlar` (`scripts/story/tutanlar.gd`): alp'i ataları geri çeker, her on ölümde biri susar. Sınır `DifficultyData.deaths`: Zor 40, Orta 50, Kolay 60. Girişteki ölümler sayılmaz, eski kayıt sıfırdan başlar (`GameManager.deaths`). Zorluk değişince son açılmaz, beş uyarılı ölüm kalır (`death_floor`)
- **Uyarı:** Sayı yazılmaz. Ölüm ekranında ata ışıkları (`AtaIsiklari`) durur, her onda biri söner; diriliş uzar, Asena'nın sıradaki sözü değişir (`asena_word`). Son beş ölümde uyarı açıktır
- **Yaralar** (`Tutanlar.scar` → `character.gdshader` `scar`): ten solar, yüzde yarık, saçta ak, giyside delik, silahta çentik. Boya katmanıdır, yeni sayfa çizilmez; palet rengini tanır, alp'in ten, saç ya da çelik rengi değişirse gölgelendirici de değişmeli. Alp'i zayıflatmaz
- **Dördüncü son** (`birakilan`): sınırdaki ölüm `Level._release` ile önce bedeli kaydeder (Kut gider, sayaç 10 geri, `scar_floor` 1), sonra Gözcü Sırtı'nda kopuşu yeniden oynatır (`GirisMetni.SCENES.birakilis`), `SonSahnesi` ile biter. Bu sırada `GameManager.is_released` açıktır, hiçbir şey kaydedilmez. `tests/test_olum.gd`

### Dinlenme Noktası: Kutsal Ağaç
- Her bölgenin kendi dinlenme yeri vardır (Bonfire karşılığı); hepsi `SacredTree`, görünüşleri `scenes/objects/rest/` içinde `sacred_tree.tscn`'den türer, çizimleri `tools/environment/rest_places.gd`: Oba'da bez bağlı dilek ağacı, Mezar Yolu'nda ardıçlı mezar, Kurgan Yazısı'nda oba yığını, Kara Orman'da yuvalı kara çam, Tepegöz'ün Mağarası'nda kutlu pınar, Ak Yazı'da ak kayın, Bayterek'te altın kayın, Yer Ucu'nda demir kavak, Tamu'da Erlik'in ocağı. `tests/test_dunya.gd` her bölgenin kendine ait olduğunu denetler
- Dinlenince: can ve şifa iksiri dolar, düşmanlar yeniden doğar, oyun kaydedilir
- Ağaçlar arası hızlı yolculuk (ilerleyen aşamada)

### İyileşme
- **Kımız tulumu:** Sınırlı sayıda şifa (Estus karşılığı), ağaçta dolar
- İçme animasyonu sırasında oyuncu savunmasızdır

### Menüler ve Kayıt
- **Ana menü:** Logo (Göktürk harfleriyle *kut*), Devam Et (yalnızca kayıt varsa), Yeni Oyun (kayıt varsa önce sorar), Ayarlar, Çıkış
- **Stüdyo logosu** (`StudioLogo`, `scenes/ui/studio_logo.tscn`, oyunun ilk sahnesi): Kuzgan Works logosu belirir, 2 saniye durur, söner; herhangi bir tuş geçer. Yalnızca program açılınca görünür. Zemin `#14110f` projenin boş zemin rengiyle aynıdır (yüklenirken pencere o renkte durur); oyunun kendi boş rengini ilk sahne değişiminde `ScreenFade.CLEAR` verir. Stüdyo Kuzgan Works, oyun KUT'tur; `application/config/name` değişmez (kayıt yolu ona bağlıdır), oyuna reklam ve ödeme kodu girmez. `tests/test_logo.gd`
- **Açılış sahnesi** (`scenes/ui/intro.tscn`): Her Yeni Oyun'da, giriş bölümünden önce tek kesintisiz çekim ve iki kısa söz: dallarda kutlar doğar, kamera gövdeden toprağın altına iner, kutlar yanından düşüp söner, kök uçlardan yukarı çürür (`intro_kok.gdshader`). Enter, Esc, Start ya da A tek basışta atlar. Tablo `tools/environment/acilis_cizimi.gd` ile çizilir (`acilis_*.png`), sesleri `acilis_dogus` ve `acilis_dusus`; Düşük efektte kamera kaymaz, iki durağan kare olur
- **Zorluk** (`DifficultyData`, `data/difficulty/`, `GameManager.rules()`): Kolay, Orta, Zor. Gelen hasarı, düşman canını ve uyarı sürelerini çarpar; Zor'un çarpanları 1'dir, bütün sayılar Zor'a göre yazılır. Zorluğu olmayan kayıt Zor sayılır. Yeni Oyun'da sorulur, duraklatmadan değişir (`DifficultyButton`), kayda geçer. Alp'e verilen her hasar `Player.wound`, kodla yürüyen her uyarı `GameManager.warn_time` üzerinden geçmeli; düşmanın canı `Enemy.base_health()`. `tests/test_zorluk.gd`
- **Harita** (`MapScreen`, `MapCanvas`, `WorldMap`; M, sağ çubuğa basış ya da duraklatmadan): Gezilen yerler 8 karoluk parçalarla açılır (`GameManager.seen`, kayda geçer). İşaretler: alp, kutsal ağaçlar, bağlı kazıklar, karşılaşılan bosslar, düşen Kut. Oyun durur. Bölge adları haritanın altındaki kendi şeridindedir (`Names`), seçim derindeyse harita aşağı iner. Bölge çizimleri ve `data/world_map.tres` karolardan üretilir: bölüm, ağaç, kazık ya da çıkış değişince `tools/ui/build_map.gd` ve `--import` çalıştır (`tests/test_harita.gd` denetler); yeni bölge oradaki `REGIONS` (altıncı değeri olan bölge komşularının altına çizilen yeraltı yoludur), yeni ağacın adı `TREES` listesine girer
- **Etki satırı** (`StatusRow`): Zehir, ağırlaşma, körlük, Aba Töz ve sarf etkileri kendi satırında simge, azalan halka ve saniyeyle görünür
- **Duraklatma:** Devam Et, Harita, Ayarlar, Kaydet ve Ana Menüye Dön. Ana menüye dönmek veya pencereyi kapatmak oyunu kaydeder; Kut korunur, oyuncu son ağaçta uyanır
- **Ayarlar** (`scenes/ui/settings_menu.tscn`, ana menüden ve duraklatmadan açılır): Sekmeler Q / E (LB / RB) ile geçilir. Ses: Müzik, Bütün sesler, Ortam, Dünya. Görüntü: Efektler, Sarsıntı (`GraphicsSettings.shake` → `GameFeel.shake_strength`), Tam ekran, Dil. Kontroller: bütün tuşlar klavye ve gamepad için ayrı atanır (`Keys`); çakışan tuş yer değiştirir, varsayılana dönülür. Menülerin kendi tuşları sabittir. Her değişiklik anında `user://settings.cfg` dosyasına yazılır; eski dosyada olmayan değerler varsayılanda kalır
- **Heybe** (envanter, `scenes/ui/heybe.tscn`, bölüm kendisi ekler): I / Tab / Select ile açılır. Oyun durmaz ama alp tuşlara tepki vermez (`Player.input_locked`). Sekmeler simgelidir: Silahlar, Zırhlar, Takılar, Eşyalar; Q / E, LB / RB ya da A / D ile geçilir. Solda eşya satırları (simge, ad, yuva ya da sayı), kuşanılanın yanında altın toka rozeti; sağda büyük simge, durum (Elde, Giyili, Takılı), satır satır sayılar ve keçe kutuda açıklama. Her eşya `ItemData` türüdür (ad, açıklama, simge); kuşanılmayanlar `GoodsData` (`data/items/`), takılar `TalismanData`. Açıklamalar hikâyeyi de anlatır. Simgeler `tools/items/build_icons.gd` ile çizilir (`assets/ui/icons/`, 24×24)
- **Zırh** (`data/armors/`, `ArmorData`): Tek yuva, tam takım; `Player.armors` listesinin ilki (yırtık kaftan, savunması 0) baştan giyilidir. `defense` gelen hasardan oran düşer. `weight` (hafif, orta, ağır) takla hızını ve stamina bedelini değiştirir; çarpanlar `PlayerStats` "Zırh" grubunda. Zırh alp'in çizimini de değiştirir: `ArmorData.sheets` silah kimliğine göre sayfanın yolunu verir (yoksa silahın kendi çizimi, `WeaponData.sheet`). Yeni zırh: `alp_govde.gd` içine giysi ve başlık çiz (`CUTS`, `HEADGEAR`, `_breast`, `_armored_arm`), adını `build_sprites.gd` `ARMORS` listesine ekle; her silahın sayfası kendiliğinden üretilir. Beden her zırhta ince kalır, zırh siluetten (başlık, etek, omuz) anlaşılır, saç, kızıl gözler ve boncuk görünür. Dünyaya `ArmorPickup` ile konur; bulunan ve giyilen zırh kayda geçer. Zırh yalnızca dururken değişir
  - Zırhlar: yırtık kaftan (hafif, başlangıç), keçe aba (hafif, `projectile_defense` ile oka karşı ayrıca korur; Abası Okçu'dan düşer), gölge zırhı (orta, `rip_cost_scale` ile kut koparma ucuzlar; Kalkanlı Gölge'den düşer), demir kuyak (ağır, mağaranın kemik odasında), kam elbisesi (hafif, az korur; `spell_cost_cut` ve `spirit_drain_cut` ile büyü ve ruh ucuzlar; takı ve zırh toplamı `Player.gear_total`; Bayterek, Yayuçı'nın kapısının ardı)
- **Ganimet:** `EnemyStats.drops` eşya → düşme olasılığı. Ölen düşman sahip olunmayan eşyayı zar tutarsa düşürür (`ItemDrop`, `scenes/objects/item_drop.tscn`): yere düşüp parıldar, E ile alınır, heybeye girer (`ItemData.grant`). Düşen eşya dinlenince kaybolur; düşman yeniden doğduğu için yine avlanabilir. Silah, zırh ve takı yaklaşık %1, sarf eşyası %2 düşer (`test_ganimet` her türü 50 kez öldürüp ortalamayı ölçer)
- **Kemer** (`Belt`, `GameManager.quick_slots`): Dört hızlı kullanım yuvası, HUD'da barların altında; 1-2-3-4, gamepad'de LB basılıyken yön tuşları (yukarı, sağ, aşağı, sol). Yerdeyken, dururken, yürürken, kalkan ardında ve at üstünde kullanılır (`Player.use_quick`). Heybe'nin Eşyalar sekmesinde 1-4 (gamepad Y) seçili eşyayı yuvaya koyar, çıkarır. İlk bulunan sarf eşyası boş yuvaya kendiliğinden girer; kayda geçer
- **Sarf eşyaları** (`ConsumableData`, `data/items/`): Heybe'nin Eşyalar sekmesinde sayısıyla durur, Enter ile ve yalnızca dururken kullanılır; dinlenince dolmaz. Sayılar `GameManager.goods` ile kayda geçer, `max_carry` dolunca düşman düşürmez (`ItemData.can_drop`). Etkiler sayıdır: `heal`, `heal_over`/`heal_time`, `tin`, `stamina`, `stamina_boost`, `power_boost`/`boost_time`; süreliler `Boons` (oyuncunun çocuğu) ile yürür, dinlenince biter. Yerdeki tane `GoodsPickup` (`pickup_flag`, `amount`). Keçe külü (Oba çadırları), dağ çiçeği merhemi (dağ eteği), kurut (Abası Okçu), ballı talkan (staminayı o an doldurur; yalnızca bezirgan satar), kak et (Kara Kurt), ardıç tütsüsü (Arçura)
- **Eşya rehberi** (`StepGuide`, `ItemAsk`): Eşya isteyen yerde sıradaki adım tek tek yazılır (Heybe'yi aç, sekmeye geç, tak, kapat, kullan); eşya yoksa ne gerektiği ve nerede olduğu. Türünün ilk eşyası bulununca da öğretir. Yeni engel: `item_asks` grubuna gir, `ask(player)` ver. `tests/test_rehber.gd` yalnızca kutudaki tuşlara basarak oynar
- **Adak** (`Offering`, `scenes/objects/offering.tscn`): E ile taş koy, ok bırak, saçı saç (bir yudum kımız) ya da bez bağla; bir kez yapılır (`adak:<id>`), karşılığı Kut, Tin, eşya ya da `bound.open()`
- **Takılar** (`data/talismans/`, `TalismanData`): İki takı yuvası (`GameManager.talisman_slots`). Heybe'nin Takılar sekmesinden Enter ile takılır ve çıkarılır, yalnızca dururken. Yerdeki takı `TalismanPickup`. Etkiler sayıdır: `weapon_defense` (bloklanabilen ve fırlatılan vuruşa), `empty_body_defense`, `critical_bonus`, `kill_tin`, `seals_spirit`, `tether_bonus`, `knot_hold_bonus`, `spirit_drain_cut`, `spirit_foe_defense` (`AttackData.is_spirit` vuruşlara). Yeni takı: `Player.talismans` listesine ekle, simgesini çiz
  - Takılar: **Peri Yüzüğü** (silah ve ok %25 az yaralar, ama ruh bedenden çıkamaz; Tepegöz'ün ödülü), **Kutas** (kritik ve bitirici güçlenir, öldürmek Tin doldurur; Oba'da gözcü kulesinin tepesinde), **Muska** (ruh dışarıdayken beden yarı yarıya az yaralanır; Kara Orman'ın kök geçidinde), **Yele Bağı** (atlıyken ilk vuruşta düşmezsin; Kurgan Yazısı'nın gizli kurganında), **Bakır Ayna** (ruh ipi %30 uzun; Ak Yazı'nın sırt altı kurganında, kolla açılan odada), **Dokuz Düğümlü Börk** (süreli düğümler uzun tutar, ruh Tin'i yavaş harcar; mağaranın dar yarığının ötesi), **Kızıl Şerit** (ruhani yaratıklar az yaralar; Oba'nın gizli odası), **Arbağ** (afsun kesesi: zehir %75 az işler; Tamu'nun üst katı), **Kam Çıngırağı** (ruh dışarıdayken Tin %25 az gider, beden %20 az yaralanır; Tamu'nun sarı çölü), **Kara Tilki Börkü** (`stealth`: düşmanlar %40 geç fark eder; Siyah Tilki'nin ininde), **Geyik Boynuzu Tokmak** (büyüler %25 az Tin ister, `spell_cost_cut`; Kara Orman'ın kök geçidi)
- **Efektler** (Düşük / Orta / Yüksek) Ayarlar'ın Görüntü sekmesinde; `GraphicsSettings.effects`, `user://settings.cfg` içinde `[graphics]`. Düşük'te tam ekran geçişi ve menü kıpırtısı yoktur; yeni efektler de buna uymalı
- **Ölüm ekranı:** "KUTUN SAVRULDU"; ekran tamamen kararınca diriliş olur
- Sahne geçişleri `ScreenFade.change_scene()` ile yapılır

### Gelişim
- Kutsal ağaçta Kut harcanarak özellik yükseltilir:
  - **Can** (Yaşam)
  - **Güç** (hasar)
  - **Dayanıklılık** (stamina)
  - **Tin** (bedenden ayrılma ve kam yetenekleri)

### Silahlar (başlangıç seti)
| Silah | Özellik |
|---|---|
| Kılıç | Dengeli hız ve hasar |
| Balta | Kılıçtan yavaş ve az hasarlı, ama düşmanı sersemletir; ilk hafif ve takla vuruşu dışında kalkanı yarar, havadan dalarak iner. Kara Orman'da, kurtların yatağının ötesinde bir kütüğe saplı |
| Mızrak | Uzun menzil, hızlı dürtme, kılıçtan az hasar; üçüncü dürtüş yere serer. Tepegöz'ün Mağarası'nın derin geçidinde, bir alpın kemiklerine saplı; hiçbir düşmandan düşmez |
| Çomak | Kısa, hızlı, kesmez ezer: her vuruş duruşu çok kırar, ağır vuruş kalkanı yarar. Mağara ağılında çobanın mezarına saplı |
| Altı Kanatlı Gürz | En ağırı: yavaş, her vuruşu kalkanı yarar, üçüncüsü yere serer. Çizimi baltadan türer (`alp_gurz.gd`, `mace.gd`). Bayterek'in güneş dalının altındaki kovukta |
| Yay | Uzaktan ok (`AttackData.projectile` → `Player.release_arrow`, `player_arrow.tscn`); ok sarf eşyasıdır (`data/items/ok.tres`, `Player.arrows`): yayla birlikte 16 gelir, ağaçta dolmaz, bezirgan sekizlik demetle satar (`ConsumableData.bundle`); bitince atış boşa gider. Nişan yön tuşlarıyla (`Player.read_aim`): yatay, iki çapraz, dümdüz yukarı; duruşlar `alp_yay.gd` `AIMS`. Ağır atış tuş bırakılana kadar gerili kalır, uzadıkça güçlenir, stamina yer (`WeaponData.hold_stamina`). Attan da atılır; bitirici yayın ucuyla dürtüş. Ak Yazı'nın sırt altı kurganında |

## 5. Dünya ve Bölgeler

Bölgeler birbirine bağlı (metroidvania benzeri kısayollar ve kapılar). Dünyanın dökümü, oda kimlikleri (`OBA-03` gibi), bağlantı diyagramı ve tasarım planı `docs/dunya_plani.md` içindedir; uygulama ilerlemesi `docs/dunya_ilerleme.md`. Harita ASCII olarak dökülür ve düzenlenir: `tools/environment/level_map.gd`.

| # | Bölge | Atmosfer | Boss |
|---|---|---|---|
| 1 | **Yağmalanmış Oba** | Yanmış çadırlar, bozkır, gece | **Albastı** |
| 2 | **Kara Orman** | Sisli orman, tuzaklar | **Yelbegen** (çok başlı dev) |
| 3 | **Tepegöz'ün Mağarası** | Kemikler, dar geçitler | **Tepegöz** |
| 4 | **Bayterek'in Dalları** | Gök katı, bulutlar, rüzgâr | **Kara Kuş** |
| 5 | **Yeraltı (Tamu)** | Kızıl, karanlık, nehirler | **Erlik Han** (final) |

**Bölge 1 (Albastı), Bölge 2 (Yelbegen), Bölge 3 (Tepegöz) ve Bölge 4 (Kara Kuş) bitti. Bölge 5 (Tamu) düşmanları, mini bossları ve Erlik Han'ı ile oynanır; oyun üç sonla biter (Üç son).**

**Gün ve gece:** Gerçek zamanlı döngü yoktur; ışık elle ayarlanır ve saldırı hazırlıkları her zaman okunmalıdır. Her bölgenin kendi saati vardır, yolculuk geceden güne, sonra yeraltının karanlığına gider: Oba gece, Kara Orman alacakaranlık ve pus, dağ eteği şafak, Bayterek'in dalları öğle, Tamu günsüz. Saati hikâye değiştirir: boss yenilince bölgenin ışığı kalıcı olarak döner (örneğin Albastı ölünce Oba'ya şafak söker). Bu, bölgenin `AtmosphereData` değerlerinin ikinci bir takımıyla yapılır (ileride)

**Bölgeler arası geçiş:** Karşılıklı iki `LevelExit` (`scenes/objects/level_exit.tscn`) aynı `exit_id` değerini taşır. Can ve kımız geçişte olduğu gibi kalır. Geçişte ekran kararmaz: alp geçide `preload_reach` kadar yaklaşınca hedef bölüm arka planda yüklenir (`ScreenFade.preload_scene`), geçide girince son kare donar ve gidiş yönünde tozlu bir kenarla silinir (`ScreenFade.sweep_scene`, `sweep.gdshader`; Düşük efektte doğrudan kesilir). Alp öbür yanda aynı yöne, aynı hızla devam eder (`GameManager.travel_speed`). Kazık Yolu ve menüler kararmayla geçer (`change_scene`) Yeni bölgede dinlenmeden ölen oyuncu son dinlendiği bölgede dirilir, Kut'u öldüğü bölgede kalır. Boss'un ardındaki yol `BossArena` içindeki isteğe bağlı `ExitDoor` ile kapalıdır, zaferle açılır

**İlk varış** (`IlkVaris`, `UzakIz`; `scenes/levels/`): Bölgeye geçitten ilk girişte kamera manzaraya kayar, bölgenin adı kendi sesiyle (`varis_<bölüm>`) belirir, uzakta bir iz görünür (yedi çift göz, dağdaki göz, sönen kandiller...). Bir kez oynar (`varis:<bölüm>`); gezilmiş bölgede, kazıkla ve ağaçta oynamaz. Yeni bölge: `VISTAS` satırı, bir `UzakIz.Kind` ve ses ekle. Testlerde `GameManager.skip_boss_intros` atlar

**Ara sahneler:** Sözler ve bölge adı alttaki 42 piksellik kara şerittedir (`SceneBars`; var olan söz etiketi `SceneBars.back_with_strip` ile oraya konur), başka yere söz yazılmaz. Şeritler gelince arayüzle birlikte dünyaya yazılmış bütün `Label`'lar gizlenir (`HUD.set_cinematic` → `UI.show_world_text`). Yalnızca bir odaya ait öğretici yazı `YakinYazi` ile konur
- **Geçme** (`SceneSkip`): Etkileşim, zıplama ya da onay 0,9 saniye basılı tutulur, ekran kararır, sahne son hâlini karanlıkta kurar. Sahne beklemelerini `skip.wait()` ile yapar, sonunda `skip.done()` der. İzlenen sahne `UI.mark_scene` ile kayda yazılır (`UI.has_scene`), Yeni Oyun'da sıfırlanır; ayar dosyasına görülen sahne yazılmaz. Boss'un ad girişi ve form geçişi geçilmez. `tests/test_sahne_gec.gd`; sahne sınayan test başta `UI.scenes_seen` listesini boşaltır

### Girişin başı: Gün batımı
`scenes/levels/giris/gun_batimi.tscn` (1749 × 39; plan `docs/giris_bolumu.md`). Yeni oyun burada başlar (`GameManager.START_LEVEL`), gözcü ateşinde uyuyunca Gözcü Sırtı'na (`GOZCU`) geçer. Oba sağlamdır, doğaüstü hiçbir şey gösterilmez ve söylenmez. Haritası `gun_batimi_ot93.js`, sonra `gun_batimi_ot177.txt`, `gun_batimi_ot179.txt` ve `gun_batimi_ot190.txt`; `tests/test_gun_batimi.gd` tuşlarla oynar, süreleri ölçer.
- Batı soldur: bölüm **sağdan sola** akar, yerler obadan uzaklıkla ölçülür (`GunBatimi.AT`, karo). Saat (`BozkirSaati`) ilerledikçe altından kızıla, yıldızlara döner; haritada yeri yoktur
- **Kamera** (`BozkirKamerasi`): zemin ekranın alt dörtte birindedir (`ground_line` 203, dövüşte `fight_line` 194); zıplayan alp'i izlemez, alçalan zemini izler Domuz dövüşünde uzaklaşır (`ShakeCamera.wide`): ölçek tam sayı piksele oturur
- **Ufuktaki kayın** (`Saat/Oba/Kayin`) Gözcü Sırtı'nda devrilen ağacın çizimidir (`ak_kayin`); biri değişirse öbürü de değişmeli
- **Akış:** tuşla geçilen açılış (tek kamera, alp'e iner) → yılkının içindeki Boz At (düğümsüz) → 65 saniyelik dörtnal, en geç 10 saniyede bir yeni şey (`YilkiSurusu`, `TalimKazigi`) → sessiz yol (müzik yok, yarık toprak, kırık çamlar; `_run_silence`) → domuz (`DomuzArenasi.prelude`) → son bozkır, ufukta büyüyen nöbet yeri (`NobetYeri`) → at bağlanır, alp uyur, at ipini koparıp kaçar; Gözcü Sırtı aynı kareden açılır (`ScreenFade.melt_scene`)
- **Azılı Domuz** (`scenes/bosses/yaban_domuzu/`, mini boss, `tools/sprites/yaban_domuzu.gd`): at üstünde dövüşülür. Koşar, dibindekine döner, toprağı yarar; ikisi zıplanır. İlk vuruş düşürmez (`Player.ride_guard_bonus`), düşene at kendi gelir, yayaya saldırmaz. Ölen dövüşün başında uyanır. Derisindeki korlar (`KorDerisi`) dövüşte belirsizdir; ölünce, karanlıkta sönmedikleri görülür. **Kimse açıklamaz**
- **Başlangıç ve iki orman:** Oyun alp'in obadan ayrı çadırında başlar (`alp_cadiri.tscn`; ocak, eyer, kaftan; yılkı yanındadır). Doğusundaki sık orman akşam yol vermez (`OrmanSiniri`). Nöbet yerinin batısındaki orman hep kilitlidir; girişindeki gövdelerde tırnak izi ve saç vardır, kimse açıklamaz
- **Derinlik** (`BozkirSaati`, `tools/environment/gun_batimi_ufuk.gd`): oba dağın eteğinde oturur, önünden sırt geçer; `distance` arttıkça sağda küçülüp pusa gömülür, ateş solda büyür. `NobetYeri` (`nobet_yeri.tscn`, iki bölümde de (0, 0)) uzaktayken ufukta küçük durur, dönemeçte ekrandan çıkar, sonra yolun üstünde gerçeği karşılar: kule, tuğ, çadır, çentikli direk, bezli ardıç, yay askısı. Batısı karanlık orman; girmeye çalışan alp döner (`Player.guided`)
- **Dönemeç** (`Viraj`, `NobetYeri.BEND`, `UzakVadi.near_leave`; OT-211): nöbet yerine ve obaya varmadan yol döner: ufuk yana kayar, öbür yandan aynadaki yansıması gelir, uzaktaki yer ekrandan çıkar. Yalnızca kameranın yerinden okunur, geri dönünce aynen geri sarar. `tests/test_viraj.gd`
- **Tarla** (`scenes/objects/giris/tarla.gd`, çizimi `tools/environment/tarla.gd`): domuz ilk görüldüğünde burnuyla ekili tarlayı eşeler (`Kaz`; `DomuzArenasi.HEAVE` karesinde toprak savrulur). Gece ölüsü de tarladadır
- `giris:gb` bayrağı olmayan eski yarım girişler buraya uğramaz

### Giriş bölümü: Gözcü Sırtı
`scenes/levels/giris/gozcu_sirti.tscn` (sütunlar −30 – 834; plan `docs/giris_bolumu.md`, harita `docs/giris_haritasi.svg`). −30 – 41 arası gün batımının sonuyla karosu karosuna aynıdır, biri değişirse öbürü de değişmeli. Gece aynı bozkırdan yaya dönülür (yaklaşık bir dakika): sökülmüş çam, nal izleri, korları sönmemiş ölü domuz (`OluDomuz`), köklü yarık, talim kazıkları. Doğuda kızıl bir ışık büyür: alp'in yanan çadırı (`YananCadir`, `UzakAtes`, sütun 410; alp yaklaşınca iskeleti bir kez çöker, `giris:cadir_coktu`; dumanı `is_dumani.gdshader`; `giris:cadir` ile oradan sürer). Ardındaki orman yakılıp devrilerek yarılmıştır (426–735, `YanginOrmani`; çizimleri `yangin_props.gd`, `yangin_ufuk.gd`, duran parçaları `OrmanDekoru`, ateşi `YerAlevi`; alev tek tek çizilmez, `AlevKutlesi` gölgelendiricisi tek kütle yakar): eğitim bu ormanın içindedir, engeller devrik ağaç, asılı gövde, dere yarığı ve kovuktur, taş kütle ve tavan yoktur. `IlkGece` akşamki ufku ormana kadar sürdürür. Oba'ya açılır, geri dönülmez. Haritasını `tools/environment/edits/giris_ot78.js` yazar (sonra `giris_ot82`, `giris_ot97`, `giris_ot127`, `giris_ot132`, `giris_ot177.txt`, `giris_ot179.txt`, `giris_ot190.txt`, `giris_ot221.txt`); `tests/test_giris.gd` baştan sona tuşlarla oynar.
- **Sözler ve kısa sahneler yalnızca `giris_metni.gd` içindedir** (`docs/giris_sozleri.md`): `LESSONS` ipucu ve bekleme süresi, `SCENES` adım listesi. Bölüm üç soru bırakır, cevaplamaz: kayını kim kesti, ben kimim, neden ölmedim. Hikâye sözü ekrandayken ipucu bekler; `tests/test_giris.gd` her sözün okunma süresini ölçer. İpucu engele yaklaşınca çıkar, engel geçilince kaybolur (`GozcuSirti._find_lesson`). Büyü ve davuldan söz edilmez
- **Odalar** (`COLUMN`, `ROOMS`): gözcü ateşi, bozkır ve çadır → devrik çam (`devrik_cam.tscn`) → sallanan kütük, düşen gövde (`TikacKaya`, düşünce yolu açar) → *manzara* (balta sesi başlar) → üç kuru ağaç (`CurukKazik`: hafif, ağır, havadan), uzaktan gösterilen üç yavaş gölge → köprüde *bekçi* sahnesi ve Kalkanlı Gölge, ölünce yolu kapayan ağaç devrilir → ilk tulum (`TulumPickup`, ona kadar kımız boştur; keçe külü daha önce, yanan çadırın yanındadır) → Kırık Yay'la (`OduncYay`, `Player.borrow`) üç köprü ipi (`KopruIpi`, `AsmaKopru`), yay bir kez alınır, F ile değişir, yere dönmez, son okla kırılıp gider → ormanın açıklığında *düşüş* sahnesi (girişin doruğu): kayın devrilir, obanın kutları göğe çekilir (`KutGocu`), kamera alp'e yaklaşır (`ShakeCamera.close_up`), kut kopar, Asena'nın uluması tutar, oba tutuşur (`Kopus` animasyonu; `Player.is_kut_bound` o ana dek ruhu tutar) → iki perde → yalnız ağaç → çöken yol: ilk düşüş zorunlu ölümdür → yılkı düzü
- **At** (`AtAlistirma`): gün batımından gelen alp'i tanımaz (`knows_rider`), kutu baştan bağlıdır, ruh çözünce tanır. Uyanışta kopuk ip ve uzak bir kişneme (`_remember_dusk`). Eski kayıtlarda ve gün batımında alışma oyunu: koşandan kaçar, yürüyene üçüncü yaklaşmada durur; ruh düğümü; ilk binişte üç kez şahlanır, tersine basılır. Oba'nın ateşinde ürküp doğuya kaçar, Kurgan Yazısı'nda bekler
- **Girişte Kut ve yarmak yoktur** (`Level.gives_kut` kapalı: düşmez, sayacı görünmez, ağaçta güçlenme menüsü açılmaz). Yarmak, Kut, güçlenme ve Kut'u geri alma Oba'nın başında öğrenilir (`ObaDersleri`, sözleri eşya rehberinin kutusunda; ağacın yanındaki küp)
- Ağaca kadar ölen alp odanın başında uyanır. Yarım kalan giriş odasından sürer (`giris:oda:<n>`)
- Bitirene Yeni Oyun'da "Girişi Atla" sorulur (`UI.giris_seen`); atlayan ve bitiren `GameManager.leave_giris()` ile Oba'dan sürer. Girişten önceki kayıtlar Oba'da kalır (`giris:basladi` bayrağı yoktur)
- **Doğu yarı** (`giris_ot82.js`, `giris_ot97.txt`): kısa ova → sıra taşların arasından tek karoluk seyrek basamaklarla sırt (at tuşsuz aşar) → Oba'nın kapısı. Boşluğu düşman değil manzara doldurur: devrik kağnı, yalnız çam, ufukta yanan oba (`YananOba`, `UzakVadi.near`; karaltı `YananTepe`'nin ardından yükselir)
- **Ufuk** (`UzakVadi`): devrilen kayın ve obanın ışıkları; saat geceden kızıla döner (`moods`). Oba'ya varış kendi sahnesidir (`ObaVaris`, `giris:varis`)
- **Yangından Oba'ya** (OT-209): son yolda kül yağar (`KulYagmuru`, `kul` havası), ses ağır ağır değişir. Gözcü Sırtı'nın sonu Oba'nın başıyla karosu karosuna aynıdır, iki bölüm aynı karede birbirine erir (`ScreenFade.melt_scene`); biri değişirse öbürü de değişmeli (`tests/test_giris.gd`)

### Bölge 1 planı: Yağmalanmış Oba
- **Kök tıkacı** (`KokTikaci`, `kok:<bölüm>:<id>`): Tünele inen kuyunun ağzını kökler tutar; yalnızca kam davulunun üç vuruşu açar (`drum_things` grubu). Davul Kurgan Yazısı'nda olduğundan oraya uğramadan ilerlenmez. Tünele daha önce inmiş eski kayıtta açık başlar
Bölüm bir halkadır (`scenes/levels/oba/yagmalanmis_oba.tscn`):
1. **Yüzey (soldan sağa):** Giriş ağacı → yanmış oba ve gözcü kulesi (tepesinde **kutas**) → kesik kutlu kayın → kazıklı tepe (Kalkanlı Gölge) → bozkır (kurt sürüsü, boş bağlama kazığı ve at izleri) → bozkır ağacı → sağ kuyunun üstünden (ortasında tahta basamak; atlı da düşer, zıplayarak geçer) Kurgan Yazısı'na
2. **Kurgan tüneli (sağdan sola):** Sağ kuyudan iniş → ölümcül çukurlar → taş oda → kısayol kapısı
3. **Kısayol:** Kapı yalnızca tünel tarafından açılır, sol kuyudan giriş ağacına bağlar ve kayıtta açık kalır
4. **Mezar odası:** Kapının hemen yanındaki kuyudan inilir; mini boss **Sarı Albastı**'nın arenası (`SariArena`)
5. **Balbal Beyinin odası (gizli, OBA-18):** Tünelin ikinci ölümcül çukurunun içinde, doğu kenarda tek taşlık çıkıntı; çıkıntıya düşen alp kırılan duvarı (`BreakableWall`) ağır vuruşla yıkar. Alçak tavanlı mezar salonu, **Balbal Beyi** (mini boss), uyuyan balballar, **Kızıl Şerit**; bey yenilince **Kut Çekme** ve **Balbal taşı parçası** belirir
6. **Ata odası:** Sol kuyunun duvarında; ruh perdesi, mühür, Kalkanlı Gölge ve ata tılsımı. Bedenden ayrılmanın öğretildiği yer
7. **Mezar Yolu:** Arenanın (52 karo) sağ ucunda mühürlü kapı (`ExitDoor`, gök renkli sis), ardında düz mezar koridoru; Sarı Albastı yenilince açılır. Koridor ayrı bir sahneye, Mezar Yolu'na geçer (`oba_mezar`)

#### Mezar Yolu
`scenes/levels/oba/mezar_yolu.tscn` (120 × 75, bütünü yeraltı). Oba ile Kara Orman'ı bağlar (`oba_mezar`, `mezar_orman`), iki yönde yürünür; kazık yoktur. Sahnenin iskeletini ve haritasını `tools/environment/edits/mezar_gn04.js` yazar (Oba ucuyla birlikte), ardından `mezar_ot17.js` ve `mezar_ot139.js` uygulanır, `tests/test_mezar_yolu.gd` tuşlarla yürür.
1. **Mezar koridoru** → **balballı salon**: ortasındaki taban yayanın altında çöker, alt salona düşürür; doğusundaki kuyudan basamaklarla da inilir
2. **Alt salon** → çürük tahtalı geçit. Tahtaların altındaki çukurda kırılan duvar, ardında ana ile çocuğun mezarı
3. **Sayılanların salonları:** Batı kuyusunun ortasını taş kapak tutar; yol batıya döner: hanın saydığı taşlarla dolu salon → kök köprülü yarık (dibinde saklı hücre) → dizinin bittiği salon. Dipteki kol kapağı düşürür, kısa yol açılır. Ardından **Albastı'nın dibi:** dibinde ağaç (`mezar_dibi`) ve **Albastı'nın arenası** (bayrağı `BossArena.flag_level` ile Oba'nın yolunda kalır, eski kayıtlar bozulmaz). Yenilince **Çalınan Can** belirir; arkadaki kuyu çürük tahtaların altına çıkar. Yarığın ağzını kök duvarı kapar (`KokDuvari`), düğümünü ruh ancak Çalınan Can ile çözer
   - **Yeni dip** (`mezar_ot139b`; yolu `tests/test_mezar_dibi.gd` oynar): kapaktan sonra beşikler salonu (sallanan beşiklere binilir) → tırnaklı geçit → **demirli oda** (düşmansız, ağacı `mezar_demirli`: Albastı demirden korkar) → canların suyu (ruh, dipteki canı çanağa taşır, saç perde açılır) → eşyalar koridoru (soluk duyulunca ateşin dibine sokulunur) → Albastı'nın dibi. Aşağı indikçe Albastı yaklaşır: izi, sesi ve çaldıkları görünür, **kendisi görünmez**. Yenilince dönen canların kuyusu yukarı çıkarır
4. **Kök yarığı:** Sarkan köklerin (`sarkan_kok`) arasından altı çıkıntıyla tırmanılır. Ortasından batıda kamın oyuğu: boşluğu ruh düğümüyle uzayan kök köprü örter; köke asılı kırık davul, kara polad
5. **Orman'ın altı:** Kapan, kütük kılığında Arçura, Kara Orman'ın mağara ağzı

### Bölge 2 planı: Kara Orman
`scenes/levels/orman/kara_orman.tscn`:
1. **Yüzey (soldan sağa):** Mağara ağzı (üstündeki kayaya tahta basamaklarla çıkılır; üstünden Kurgan Yazısı'na geçilir) → orman ağzı ağacı → kapan ve kurtlar → kazıklı çukur (çürük tahtalar) → sallanan kütük, okçu kulesi, ikinci kütük → ilk kuyu
2. **Kök tüneli:** Kazık çukuru → kütük → dipsiz çukur (üç çürük tahta) → ikinci kuyudan yüzeye
3. **Kısayol:** Orman içi ağacının solundaki kapı yalnızca sağdan açılır, ormanın başına bağlar
4. **Kök geçidi (isteğe bağlı, yalnızca ruhla):** İlk kuyunun solunda; dipsiz çukur ve kök köprü → düğümlü kütük → süreli düğümle açılan perde → Kalkanlı Gölge, Abası Okçu, ikinci ata tılsımı ve **muska**
   - **Diken kökleri** (`orman_ot139`): Dikenli duvarın düğümü köklerindedir; batı kuyusundan kök galerisine inilir, dipteki kol doğu kuyusunun kapağını düşürür
5. **Dikenli duvar** (`ThornWall`): Bedeni durdurur, ruhu geçirir. Ardındaki düğüm ruhla çözülünce dökülür
   - **Ay gölü ve avcının evi** (`scenes/objects/orman/`, `tests/test_ay_golu.gd`): dallar yalnızca sudaki yansısından okunur, düğüm suyun içindedir, ay ısırılınca karanlıkta beklenir. Ardında düşmansız avcı evi, ağacı `avci_evi`, arenanın kapısındadır
6. **Yelbegen'in açıklığı:** Taş geçidin ardında, haritanın sağ ucu. Yelbegen yenilince arenanın sağ kapısı açılır, Tepegöz'ün Mağarası'na çıkar

### Bölge 3 planı: Tepegöz'ün Mağarası
`scenes/levels/magara/tepegoz_magarasi.tscn`. Dede Korkut'taki Tepegöz: çobanın ve perinin oğlu, yurdun koyununu ve insanını yiyen tek gözlü dev.
0. **Görünüş:** Mağara isli sarı kireç taşıdır (`magara` teması), duvarda aşı boyası resimler, asılı postlar (`asili_post`), eski bir tek gözlünün iskeleti (`dev_kaburga`); dağ eteği kanlı şafaktır. Ortam sesleri `dag` ve `magara` (uyuyan devin soluğu)
1. **Dağ eteği (yüzey, soldan sağa):** Orman çıkışı → yağmalanmış çoban ağılı (kırık çit, koyun kemikleri) → ağıl ağacı → kayalık yamaç (okçular) → mağara ağzı
2. **Mağara (yeraltı):** Üst mağara sağa ve aşağı iner (kemik odası, düşen sarkıtlar; kemik odasında ölmüş savaşçının **demir kuyağı**). Kuyudan inilen derin geçit sola döner: kemik köprü (dipsiz yarığın üstünde çürük tahtalar), okçu kayası, mağara ağacı, kazıklı çukur
3. **Kısayol:** Derin geçidin sol ucundaki kapı yalnızca içeriden açılır, ağıldan inen kuyuya bağlar
4. **Dar yarık (isteğe bağlı, yalnızca ruhla):** Kapının solunda. Ruh, bedenin sığmadığı yarıktan geçip düğümü çözer; kaya tıkacı yuvarlanır, kısayol kuyusunun dibindeki alt yol açılır. Ardında üçüncü ata tılsımı
   - **Alt kat** (`magara_ot139b`, `scenes/objects/magara/`, `tests/test_peri_pinari.gd`): **peri pınarı** (kabarıp alçalan su, sallar, dört ucu bağlı kepenek; düğümler ancak su çekilip onları açıkta bırakınca ruhla çözülür) → **çobanın ocağı** (düşmansız, ağacı `magara_ocak`) → **sayım ağılı** (uyuyan devin eli koyunları sayar; el inince sürünün içinde durulur) → **devin sepeti** yatağın kapağının yanına çıkarır. Sürünün kapısı buradan açılan kısa yoldur
5. **Tepegöz'ün yatağı:** Mağara ağacının odasındaki dar kuyuyu taş kapak tutar; batıdaki kuyudan sürünün gömüldüğü galeriden dolaşılır, kapak yatak yanından açılır. İçinde ocak, pınar gölcüğü, kemik yığınları ve ortada kaya direğine gömülü kınsız kılıç. Tepegöz'ün arenası (`TepegozArena`). Doğudaki tünel zaferle açılır (`ExitDoor`), haritanın kenarına kadar sürer ve Ak Yazı'ya çıkar; üstündeki dipsiz yarığın dibi `Ucurum`'dur (düşen ölür)

### Bölge 4 planı: Bayterek'in Dalları
`scenes/levels/bayterek/bayterek_dallari.tscn` (dikey, 110 × 170 karo). Ak Yazı'nın kök kapısından (`yazi_bayterek`) girilir. Harita `tools/environment/edits/bayterek_gn02.js` ile yazıldı; `tests/test_bayterek_genis.gd` bütün katları tuşlarla tırmanır.

**Katların göğü:** `Katlar` (`FloorSky`) alp'in yüksekliğine göre gök, ışık ve havayı değiştirir; her kat bir `FloorLook` (`scenes/levels/bayterek/kat/`), havası `bayterek_<kat>.tres`, gökleri `bayterek_backdrop.gd`. Gökte yuvarlak bir ay ya da güneş yoksa havanın `moon_hole` değeri 0 olur. Nesneler `scenes/objects/bayterek/`, çizimleri `bayterek_props.gd`.
1. **Kök dibi:** Giriş; kutsal ağaç yoktur, en yakını Ak Yazı'nın kök ağacı
2. **Gövdenin içi:** Dokuz kertik (dinlenme çıkıntısı), aralarında basamaklar ve çürük tahtalar; kamın göğe çıktığı kertikli ağaç. Işık yalnızca arka duvardaki yarıklardan girer (`WindowLight`, yarıkları kendisi bulur); göğün huzmesi arka duvarın önüne düşmez
3. **Bulut ve yıldırım:** Basınca dağılan `cloud_step`, yere işaret koyup düşen `LightningMark`, yandan iten `WindZone` (blok tutan az sürüklenir, ruhu itmez). Batıda hiç dinmeyen yelin düğümünü Yel Soluğu ya da ruh çözer (`yel:<id>`), ardında kara polad
4. **Dal geçidi:** Boşluk dal basamaklarıyla geçilir (OT-148)
5. **Demir Kazık:** Ağaç (`bayterek_besinci`), kazığın çevresinde dönen yıldız basamakları (`PoleWheel`), batı dalında **Yayuçı**: üç soru sorar, cevaplar ilk üç yankıdadır. Doğru cevap bulut kapısını açar (`yayuci`), ardında **Böri Çağrısı** ve **Kam Elbisesi**. Dalın ucundaki asılı kütük (`BranchLift`) kök dibine iner (kısayol)
6. **Ay dalı:** Yanıp sönen `MoonStep` basamakları. Ayın önündeki bulutun süreli düğümü (`MoonCloud`) çözülünce gizli dala geçilir, ata tılsımı
7. **Güneş dalı:** Başında ikinci ağaç (`bayterek_gunes`). `SunZone` bütün katta gölgesiz duranı yakar, `Shade` korur; kıvrık dalı ruh açar. Altındaki kovukta, kırılan duvarın ardında **Altı Kanatlı Gürz**
8. **Yuva:** Tepedeki geniş dal; Kara Kuş'un arenası. Doğu kapısının ardında basamak basamak inen dal, ucunda Yer Ucu'na açılan kök eşiği

### Bölge 5 planı: Tamu
`scenes/levels/tamu/tamu.tscn` (240 × 110 karo, bütünü yeraltı; kendi `tamu` karoları ve arka planı). Yer Ucu'nun doğusundaki ata mağarasından (`yer_tamu`) inilir. Harita `tools/environment/edits/tamu_gn01.js` ile yazıldı; bütün kollar iki yönde geçilir (`tests/test_tamu.gd`, yeni parçalar `tests/test_tamu_genis.gd`).
1. **Giriş:** Ata mağarasının dibi ve Erlik'in ocağı (`scenes/objects/ocak/ocak.tscn`, `tamu_ocak`), sağında ilk kuyu; kuyunun solunda Arbağ
2. **Kıl köprüler katı:** Üç `HairBridge`; yalnızca hafif zırhla yürüyeni taşır; daha ağır zırh, koşmak, takla ve üstüne atlamak koparır (`holds`, `careful_speed`). Düğümü ruhla çözülen örülür, bir daha kopmaz. Altta kam iskeletlerinin yolu ve kırılan duvarın ardında kovuk; düşen iki uçtaki basamaklardan çıkar
3. **Demirhane:** İkinci kuyunun dibi. Doğuda örs, körük ve **Temir Kan**; batıya giden yolda `ForgeHammer` ve `MoltenLead`
4. **Pay-Tengis kıyısı:** `BlackWater` düşeni yutar, yaralar, son bastığı kıyıya atar; üstünde batan taşlar ve ada. Batı kıyısında **Yutpa** ve ata tılsımı
5. **Ölülerin yolu:** Üçüncü kuyunun dibi; Yek, Kordoy, Kalkanlı Gölge. Batı ucundaki kuyudan **adakların odasına** inilir (balballar, Kalkanlı Gölge, kara polad); alçak bir geçit otağın ocağına çıkar. Doğudaki basamakların başı sürgülüdür (`OtagSurgusu`); yol adakların odasından dolanır, sürgü otağ yanından açılır → otağın önündeki ocak (`tamu_otag`) → **Erlik'in otağı**: taht, direkler, arena
6. **Tamu'nun dibi** (`tamu_ot166`, `scenes/objects/tamu/`, `tests/test_abra.gd`; adakların odasından ocağa giden geçidi kapı tutar, ocak yanından açılır): **alacak terazisi** (`Terazi`: kutu içindeki beden ağırdır, ruh çıkınca kefe boş bedeni kaldırır) → **kara deniz** (`Abra`: suret bırakılınca kalkar, sırtında taşır; dalınca tahtalara geçilir, eller çıkan yarıdan kaçılır, tavandaki iki suret ruhla düşürülmeden yürümez) → düşmansız kıyı, ağacı `tamu_abra` → **taşların salonu** (`TasKefesi`: ruh damgalı taşları kefeye düşürür, kapı kalkar; kol son kefenin zincirini çözer) → son kefe otağın önüne çıkar
7. **Kamların sarı çölü (isteğe bağlı):** Temir Kan'ın ardındaki kuyudan. `DarkZone` içinde üç `ColdHearth`; yalnızca Alazlama yakar, üçü yanınca kapı açılır, ardında **Kam Çıngırağı**. Ortadakinin yanında Aldaçı büyüyü susturur

### Kökün dibi
`scenes/levels/kok/kokun_dibi.tscn` (59 × 28, düşmansız). Otağda tahtın ardındaki yarıktan (`tamu_kok`) inilir; yarık Erlik yenilince açılır. Haritasını ve iskeletini `tools/environment/edits/kok_md40.js` yazar, `tests/test_kok.gd` gerçek tuşlarla dener.
- **İçindekiler:** Asena (sırrını burada söyler), zincirli han (`KokHan`), boş taş, kara düğüm, boş taht. Ağaç yoktur
- **Otomatik kayıt:** İnince kaydedilir ve oyun buradan sürer (`GameManager.resume_level`; başka bölüme geçince silinir). Son, kayda dokunmaz: gören oyuncu dönüp öbürlerini dener. Görülen sonlar `settings.cfg` içindedir (`UI.endings_seen`)
- **Üç seçim** (`KokunDibi`), hepsi 3 saniye basılı tutulur, bırakınca geri alınır, başka yerde basılıp taşınan tuş sayılmaz. *Alp:* taşın yanında E. *Han:* birlik (G) açıkken tahtın önünde E. *Kam:* zincir çözülmüşken ruh dışarıda K, ip kesilir
- **Altı düğüm:** Beş tanık ve and (`scripts/story/taniklar.gd`). Eksik olan kızıldır; ruh dokununca han o konudan kaçar. Altısı da tamsa zincir çözülür: "Ben verdim."

### Üç son
`SonSahnesi` (`scenes/ui/son_sahnesi.tscn`): Seçimin kapanışı; bölgelerin arka plan çizimlerinden kurulur. *Alp:* oba yeşerir, taşın altında düğüm yine atar. *Kam:* taşlar tek tek yatar, genç kayın büyür, son söz; söz silinince damgalı çocuk uzaktan davul duyar (o karede söz ve alp yoktur). *Han:* alp tahtta, boş taş altında, bozkurt gider, yeni taşlar çıkar. Ardından döküm: Kökün Dibine Dön, Ana Menüye Dön. Yalnızca daha önce görülen son atlanır. Görülenlerin damgası dökümde ve ana menüde durur (`SonDamgalari`). `tests/test_sonlar.gd` denetler

### Bozkır geçitleri
Bölgeleri bağlayan uzun, savaşsız düzlükler (`scenes/levels/yazi/`). Ata binilir, ortalarında bir kutsal ağaç ve Asena, ağaçların yanında kazık durur. Boz At'tan başka at yoktur, toygarlar otların arasından havalanır, yaban kazları Kuş Yolu boyunca Bayterek'e uçar. İlk gelişte atı çağırma tuşu gösterilir (`Level.hints_horse`). Arka planları `steppe_backdrop.gd`, havaları `yazi_gece` ve `yazi_sabah`. Bozkıra açılan uçlarda (Oba'nın doğusu, Kurgan Yazısı'nın iki ucu) kenar duvarı yoktur, düzlük geçide kadar açık sürer; haritanın en üst karosu duvar olmayınca kameranın üst sınırı bölümün `sky_top` değeridir
1. **Kurgan Yazısı** (`kurgan_yazisi.tscn`, yıldızlı gece, Kuş Yolu): Oba bozkırının doğusundan Kara Orman'ın batısına. Batı kazığı → eski kurgan tümsekleri → hanın zafer yazıtı ve balbal dizisi → kurgan ağacı ve kazığı → **gizli kurgan** → ıssız oba → kaya geçidi; ağzını **devrik kayın** tıkar, yalnızca orman yanından itilip devrilir (`YaziGate`, `ShortcutGate.topple`)
   - **Siyah Tilki** (`scenes/npcs/tilki/`, `tools/sprites/tilki.gd`): Yeraltı hanının kara kürke dikilmiş kızı, tutsak. Bağı toprağa kazıklıdır; ruh çözünce doğuya koşup yol gösterir, iki kazıkta daha bağlanır. Üçüncü bağ çözülünce kürk düşer, Kut verir, inini (`den`) açar, kayda geçer (`tilki:kurgan`)
   - **Gizli kurgan:** Tümseğin tepesindeki kuyunun ağzında yuvarlak kaya durur (`KapakTasi`, `RockPlug`'dan türer); düz tepesi zeminle aynı hizadadır, atla üstünden geçilir. Düğümü yalnızca **Demir Asa** (Yer Ucu'nda, ata mağarasından önceki tümsekte) bulunmuşsa çözülür; yoksa söz belirir. Çözülünce kaya kuyudan düşer, yer sarsılır, mezar odasının zemini kırılır (`kirik_zemin`). Açıkken yalnızca yaya düşer, atlı üstünden geçer. Kuyudan mezar odasına inilir: Kalkanlı Gölge, dördüncü ata tılsımı ve **Yele Bağı**. Odadan yüzeye çıkan dromosun kapısı yalnızca içeriden açılır
   - **Kurganlar zinciri** (`tools/environment/edits/kurgan_gn03.js`, `tests/test_kurgan_zinciri.gd`): Mezar odasının batı kuyusundan iner → alt geçit ve yalnızca bu yandan açılan `ZincirKapisi` → at gömütü → çürük geçit → tilkinin çukuru → balballı oda, altında süreli düğümlü mahzen (ata tılsımı) → **Siyah Tilki'nin odası** (Kara Tilki Börkü; doğusunda kolla açılan göz, kara polad). İki üst girişi daha var: yayanın altında çöken hendek ve üçüncü yakalanışta açılan in; ikisinden de basamaklarla çıkılır
2. **Ak Yazı** (`ak_yazi.tscn`, sabah sisi): Tepegöz'ün yatağının ardındaki mağara ağzından Bayterek'in dibine. Batı kazığı → hendek ve ardındaki sırt (yalnızca dörtnalda atlanır; ıssız oba ve **kırık tamga**) → balballar → kök ağacı ve kazığı → doğu kayasının ağzında kökle sarılı **kök kapısı**; ağızdan kayanın içine girilir, Bayterek'in Dalları'na açılır

3. **Yer Ucu** (`scenes/levels/yer_ucu/yer_ucu.tscn`, kararmış gün, `yer_ucu` havası): Kara Kuş yenilince yuvanın doğu kapısı açılır, kuş alp'i kökün yanına bırakır (`kus_yerucu`). Kökün yanında ağaç ve kazık (`yer_ucu`) → tümsekler → hendek → tümsek → doğuda uçurum ve ata mağarasının ağzı. Ufuktaki Bayterek geride kalır (`near_from` 1 → `near_to` 0.85)

### Kol
- `Lever` (`scenes/objects/lever.tscn`): Beden E ile çeker, `bound` nesnesini açar (`open(instant)`), kayda geçer (`kol:<bölüm>:<id>`). `partner` düğümü varsa kol takılıdır; düğüm (`SpiritSeal`, `bound` = kol) çözülüyken çekilir, süreli düğüm geri bağlanınca yine takılır
- `ShortcutGate.opens_from = 0`: kapı elle açılmaz, yalnızca kol açar. 6. katmana (`collision_layer = 32`) konan kapı bedeni durdurur, ruhu aralığından geçirir
- Ak Yazı'nın sırt altı kurganı: kapının ardında süreli düğüm ve **Bakır Ayna**; kol odanın öbür ucunda, ruh ipinin erişiminden uzakta. Ruh düğümü çözer, beden süre bitmeden kola koşar

### Kırılan duvar
- `BreakableWall` (`scenes/objects/walls/`): Bedeni durdurur. Hafif vuruş seker; ağır, seren ya da kalkan yaran vuruş (balta) çatlatır, `strength` kez çatlayınca yıkılır, kayda geçer (`duvar:<bölüm>:<id>`)

### Kırılabilir nesneler
- `Breakable` (`scenes/objects/breakables/`): her bölgenin kendi türleri (sandık, çömlek, çürük kütük, mantar, kemik yığını, kazan, kuru dal, yuva, kara çömlek, küp). Vuruş, takla ve at kırar, yolu kesmez. %2 kımız, yarıya yakını 1–3 tamgalı yarmak; Kut ve Tin vermez. Dinlenince döner

### Atlı geçidi
- `RiderBridge`: kuyu ağzının üstünde yalnızca atlıyı taşıyan görünmez geçit. `HorseZone` hendeklerin dibini de kapsamalı, yoksa alp attan iner

### Geçit ağızları
- `LevelExit.mouth_*`: geçit ya haritanın kenarına kadar açıktır ya da boyalı bir ağza karışır; alp duvarın içinde kaybolmaz. `tests/test_dunya.gd` bütün geçitleri denetler

### Tuzaklar (`scenes/objects/traps/`)
| Tuzak | Davranış |
|---|---|
| **Kapan** | Basana kapanır; takla zararsız kapatır |
| **Sallanan kütük** | Hızlıyken vurur ve savurur, yavaşladığı uçlarda zararsızdır. Düğümü varsa ruh çözer: düşer, altındakini ezer, bir daha sallanmaz |
| **Çürük tahta** | Basınca çatırdar, yarım saniye sonra düşer, sonra yerine gelir |
| **Kazıklar** | Değdikçe yaralar |
| **Kıl köprü** | Ağır zırhı, koşanı ve üstüne atlayanı taşımaz: sızlar, kopar, sonra yeniden gerilir. Düğümü çözülünce kopmaz |
| **Batan taş** | Basınca 0,8 saniye taşır, sonra suya batar |
| **Kara su** | Yaralar (45), sonra alp'i kavisle en yakın taşa ya da kıyıya püskürtür (`_hurl`); takla korumaz |
| **Çöken zemin** (`FalseGround`) | Yayanın altında çöker, atlıyı taşır; alttan tırmanan da açar. `by_foot` kapalıysa yalnızca `open` çökertir; `one_way` kapalıysa çökene dek iki yandan sağlamdır |
| **Kaynar kurşun** | İçinde duranı yakar; Tamu'nun yaratıklarına dokunmaz |
| **Demirhane çekici** | Titreyip kıvılcım döker, sonra iner; ritmi okunarak geçilir |
| **Yel, yıldırım, güneş, bulut ve ay basamağı** | Bayterek'in katları (Bölge 4 planı) |
| **Sarkıt** | Altına yaklaşanı sezer: çatırdar, toz döker, sonra düşüp parçalanır. Yürüyen yaralanır; duran veya koşan kurtulur. Dinlenince yerine gelir |

- Tuzaklar bloklanamaz (`AttackData.can_be_blocked = false`) ve düşmanları da yaralar. Düşmanı kütüğün erişiminden (yaklaşık 6 karo) uzağa yerleştir
- `traps` grubundakiler dinlenince `reset()` ile yeniden kurulur; vuruş alanı `Hazard` sınıfıdır

## 6. Düşmanlar (Bölge 1 için)

| Düşman | Davranış |
|---|---|
| **Kara Gölge** (kutu çalınmış savaşçı) | Yavaş, iki vuruşluk kombo, temel düşman |
| **Kara Kurt** | Hızlı, sıçrayarak saldırır, sürü halinde |
| **Abası Okçu** (boynuzlu kukuleta, tek göz) | Uzaktan ok atar, yaklaşınca geri kaçar |
| **Kalkanlı Gölge** (yüz maskeli miğfer, mızrak) | Önden saldırıya bağışık, arkadan vurulmalı veya parry. Önünden takla atanı kalkanıyla geri savurur; üstünden zıplanır |

**Bölgelere dağılım:** Kara Gölgeler hanın zaferlerinin balbal ruhlarıdır, kurgan ve oba çevresinde kalır; ormanda yerlerini Arçura, Tamu'da oranın kendi yaratıkları alır. Mağaranın içinde Kara Gölge kalmadı, yalnızca iki Kalkanlı Gölge var; yerlerini Kazancı ve Kulaklı aldı.

**Bölge 2'de ayrıca:** **Arçura** (orman ruhu): kütük kılığında bekler, yaklaşınca doğrulur (`Rise` durumu), yavaş ama uzun kollu ve ağır vurur. Gerçek kütüklerin arasına konur.

**Üzüt** (`scenes/enemies/uzut/`, ölünün serseri ruhu): Oba'nın kurgan tünelinde ve Kurgan Yazısı'nın gizli kurganında. Yere basmaz, duvardan geçer; bedene süzülür, pençesi yaralar (parry edilir), değince Tin emer ve alp'i ağırlaştırır (`Player.slow`, `PlayerStats.slow_scale`). 60 canı vardır; kılıç içinden geçer. Ruh kutunu koparınca (Tin verir) ya da büyü (`AttackData.is_spell`) değince bir süre ete bürünüp yere çöker (`is_solid`, `solid_time`), canı ancak o arada kılıçla iner. Bedendeyken belli belirsiz, ruh çıkınca açık görünür. Kendi çizimi `tools/sprites/uzut.gd`: mezar keçesine sarılı kurukafa, göğsünde yeşil kor.

**Körmös** ve **Sıgıtçı** (Oba tüneli, Mezar Yolu): Körmös dolanır, düz çizgide dalar; kılıç ve parry yalnızca dalarken işler. Sıgıtçı yerinden kıpırdamaz, ağıdı halka halka yayılır: yaralar, staminayı keser, ağırlaştırır; hazırlıkta vurulursa susar. Üzüt gibi canlıdırlar: ruh ve büyü ete büründürür, kılıç öldürür.

**Azgın Ocak İyesi** (`scenes/enemies/ocak_iyesi/`, Oba'nın yanmış çadırları): Az beslenmiş ocağın ruhu; ak saçlı, alevden kaftanlı kadın (`tools/sprites/ocak_iyesi.gd`, Albastı iskeleti). Külde çömelir, yaklaşınca doğrulur (`Rise`). Yakındakine alev savurur, uzaktakinin önüne yanan kül döker (`ember_trail.tscn`); ikisi de parry edilmez. Kutu koparılınca söner. Ocağına saçı saçılırsa (`Offering`, `bound`) kalıcı yatışır ve yanında duranı ısıtır (yavaş can).

**Bölge 5'te (Tamu):** **Yek** (`scenes/enemies/yek/`, `tools/sprites/yek.gd`): Erlik'e bağlı kötü ruh; silahsız, dört ayaklı, dirsekleri sırtından yüksek. Üstü kapalı yerde (`ceiling_reach`) tavanda bekler, alp'in üstüne sürünür, toz döküp düşer (parry edilmez). Yerde kollarını açıp sıçrar (parry edilir), duvara varırsa tutunup geri atılır. Sürü sırayla saldırır (`is_pack_busy`). Kutu koparılınca tavandan düşer. **Örs Kurbağası** (`scenes/enemies/ors_kurbagasi/`, `tools/sprites/ors_kurbagasi.gd`): Erlik'in örsünden doğan kızgın demir kurbağa; çömelip karnı kızarınca sıçrayıp üstüne iner; vuruşu zehirler. Ölünce iz bırakmaz. **Kordoy** (`scenes/enemies/kordoy/`, `tools/sprites/kordoy.gd`, `Kuzgun`'dan türer): Erlik'in körüğünden doğan bataklık kuşu. Süzülüp dalar ama başa konmaz; her dalışın sonunda yere kokuşmuş bulut (`stink_cloud.tscn`) bırakır, bulut basanı yavaşça yaralar. **Aldaçı** (`scenes/enemies/aldaci/`, `tools/sprites/aldaci.gd`): Erlik'in elçisi; ince, uzun, ayaksız, silahsız, süzülür. Araya mesafe koyar: parmağıyla gösterip ağır, dönerek gelen bir ölü yüzü yollar (`KaraUlak`; kalkan tutar, Yel Soluğu geri çevirir, değince ağırlaştırır), dibine girene örtüsünü açar (savurur, gözü karartır). Çevresindeki kirli halkanın (150 px) içinde büyü susar (`spell_silencers` grubu, `silences(at)`; `Player.spell_silenced`, altyazı nedenini söyler). Kutu koparılınca halka söner.

**Bölge 4'te (Bayterek'in Dalları):** **Kuzgun** (`scenes/enemies/kuzgun/`, `tools/sprites/kuzgun.gd`): Alp'in tepesinde süzülür, dallara takılmaz. Kanatlarını kaldırıp uyarır, sonra dalar (parry edilir). Değerse başa konup gagalar ve gözü oyar: ekranın kenarı kararır (`Player.blind`, HUD). Takla silkeler. Demir tüy de atar. Kutu koparılınca yere düşüp çırpınır. **Tüy** (`Feather`, `feather.tscn`; Kuzgun, Tuğrul, Kara Kuş): oktan iki kat hızlı, ıslıkla gelir; kalkan tutar, takla zor kurtarır (`AttackData.outruns_roll`, `PlayerStats.tight_iframe`). **Kara Kız** (`scenes/enemies/kara_kiz/`, `Uzut`'tan türer): Erlik'in kızlarından. Yalnızca ruh dışarıdayken görünür ve ruha süzülür; değince Tin emer, ruhu yolundan kendi yerine sürükler (`Spirit.pull`). Emerken canı da yakar. Kılıç işlemez; ilk koparış ya da büyü onu dört saniyelik ruh kabuğuna çeker, kabuk kalkınca ikincisi dağıtır (her vuruş yarı can). Çizimi `tools/sprites/kara_kiz.gd`. **Hollotuk** (`scenes/enemies/hollotuk/`, `tools/sprites/hollotuk.gd`): Hortumun içindeki ruh. Dalın üstünde gidip gelir, alp'i görünce ona yürür; değdiğini savurur (bloklanmaz, parry edilmez, yere serer). Kılıç işlemez; ruhun ilk koparışı onu durultur, ikincisi ya da Yel Soluğu dağıtır.

**Bayterek'in dal yaratıkları** (OT-90, yerleri `tools/environment/edits/bayterek_ot90.js`; bölgede 28 düşman ve Kara Kuş, 30'u geçme): Üçü de yalnızca yere basan alp'e saldırır, vuruşları onu dalın ucundan düşürmez (`AttackData.spares_footing`). Kutsal ağaçların, Yayuçı'nın ve yuva yolunun yanına konmaz; `tests/test_bayterek_dusman.gd` denetler.
- **Pura** (`scenes/enemies/pura/`): Göğün üç boynuzlu koçu. Yakında boynuz atar (parry edilir), uzaktan iki kez toynak vurup koşar (kalkan tutar, takla içinden geçer); dalın ucunda durur, duvara toslarsa sersemler
- **Kara Tiyin** (`scenes/enemies/tiyin/`): Sincap kılığında şeytan. Yanık kütüğün kovuğundayken yalnızca gözleri görünür, kılıç işlemez; çıkıp kor kozalak atarken vurulur. Kozalak alp'in durduğu yere yayla düşer (`KorKozalak`), Yel Soluğu geri çevirir
- **Abırga** (`scenes/enemies/abirga/`): Hayat ağacının yılanı. Dalın altına dolanır (düğümün yeri dalın alt kıyısı, alttaki dala en çok 11 karo), altından geçeni ısırır (parry edilir), dalın üstünde çevresinde durana kuyruğunu savurur (`lash_attack`); nişan vuruştan 0,3 sn önce donar, baş bir süre aşağıda kalır. Canı 130

**Suyla Kırığı** (`scenes/enemies/suyla/`, Bayterek) ve **Gök Dilli** (`scenes/enemies/gok_dilli/`, Tamu), OT-149; bu iki bölgede üzüt yoktur, `tests/test_bekciler.gd` denetler. Suyla: ay ve güneş kırığından, at başlı gözcü; yakındakini ayçadan orağıyla iki kez biçer (parry edilir), uzaktakine başını eğip gözünden düz bir ışık yollar (parry edilmez; zıplanır, takla geçer); kutu koparılınca kırıkları dağılır. Gök Dilli: Erlik'in kapıcısı, kapıların önünde durur; dilini fırlatıp alp'i önüne çeker, ardından yumruklar (boşa giderse yumruk gelmez), ya da dilini yere serer (zıplanır). Yerdeki dil uzaktan da kesilir.

**Mini boss: Balbal Beyi** (`scenes/enemies/balbal_beyi/`, Oba'nın gizli odası): Hanın ilk öldürdüğü bey, balbalların başı. Kara Gölge'nin iri, taş kabuklu biçimi; iki vuruşluk kombo. Canı %66 ve %33'e inince yere vurur (`call_attack`, parry edilmez) ve en yakın iki uyuyan balbalı (`SleepingBalbal`) Kara Gölge olarak kaldırır. Ruh, balbalın düğümünü çözerse o balbal yatışır, bir daha uyanmaz. Bir kez yenilir (`<bölüm>:balbal_beyi`); ödüller `Pickup.needs_flag` ile o an belirir.

**Mini boss: Sarı Albastı** (`scenes/bosses/sari_albasti/`, `tools/sprites/sari_albasti.gd` ve `sari_teke.gd`, Oba'nın mezar odası, `Boss` + `BossArena`): Kız kılığında pençe atar (parry) ve arkada belirir. Teke kılığında postu kılıcın çoğunu tutar (`pelt_ratio`), arenayı boydan boya koşar; duvara toslayınca ya da ruh postu koparınca kız olup diz çöker. Canı azalınca bir kez yalvarır (`Plea`), sözü hiledir: kalkıp koşar. Yalvarırken vurulamaz.

**Mini boss: Yutpa** (`scenes/enemies/yutpa/`, `tools/sprites/yutpa.gd`, Tamu'nun alt salonunun batı ucu): Diri diri yutan yeraltı canavarı. Isırır, sonra ağzını açıp atılır (bloklanmaz, takla ile kaçılır): değerse alp'i yutar. Yutulan beden görünmez, kıpırdayamaz ve erir (`Player.swallowed_by`, `swallow()`); yalnızca ruh çıkar. Ruh içeriden kutunu koparınca beden tükürülür, Yutpa uzun sersemler; ruh çıkamazsa beş saniyede kendiliğinden tükürür. Görünüşü Ögel M1 s. 441: kestane derili, uzun boyunlu, çatal kuyruklu.

**Mini boss: Temir Kan** (`scenes/enemies/temir_kan/`, `tools/sprites/temir_kan.gd`, Tamu'nun orta katının doğu ucu): Erlik'in oğlu, demirhanenin bekçisi; iri, köşeli, baştan ayağa demir. Üç demir pulu kılıcın yalnızca bir payını geçirir (`armor_ratio`); ruh her koparışta bir pul düşürür, çizimi de değişir (`plate_frames`, `temir_kan_2/_1/_0`). Yakında omuz vurur (parry edilir), ardından ayağını basar; uzaktakine zincirli çokmarını atar, baş gidip döner (`Cokmar`); üç saldırıda bir yere çakar ve iki yanına kızgın demir saçar (`hot_iron.tscn`, parry edilmez).

**Mini boss: Tuğrul** (`scenes/enemies/tugrul/`, Bayterek'te yuvaya çıkan basamakların başı): Kara Kuş'un kanat bekçisi, `Kuzgun`'dan türeyen iri kuş (çizimi `tools/sprites/tugrul.gd`). Süzülüp dalar ama başa konmaz; her üç dalışın birinde yelpaze gibi üç tüy atar (`feather.tscn`, parry edilmez). Ödülü **kartal tüyü** (hikâye eşyası).

**Mini boss: Ulu Arçura** (`scenes/enemies/ulu_arcura/`, kendi iskeleti `tools/sprites/ulu_arcura.gd`, Yelbegen'in arenası, `YelbegenArena`): kendi adı, girişi ve can barı vardır; canı %30'a inince orman susar, yedi çift göz belirir (`DerinKaralti`, başları `karanlik_bas.gd`), Yelbegen'in üç ağzı onu ısırıp karanlığa çeker ve yer (kan yok), sonra sağdan çamları devirerek gelir. Bir kez yenilir, ölen oyuncu doğrudan Yelbegen'le karşılaşır. **Kök dede** (OT-216): iki büklüm, sırtında toprağı, taşı ve fidanıyla bir parça orman, yosun sakallı, tek boynuzu kırık; kolları kök demeti, yumrukları kaya, yüzü alp'e bakar. Göğsündeki kor yarık canı azaldıkça açılır ve çevresini aydınlatır (`KorYarik`; çizimde `CRACK` renkleriyle en açık hâli durur, `character.gdshader` `ember` daraltır; yeri `ulu_arcura_yarik.gd` ile üretilir). Kapılırken `Caught` ile çırpınır; karanlıkta en son koru söner. Yumruklarıyla biçer ve ezer, uzaktakinin altından ve iki yanından kök fırlatır (zıplanır), toprağa gömülüp kabarmayı izleterek alp'in altından fırlar (`Burrow`, `ulu_burrow.gd`; gömülüyken vurulmaz). Kabuğu kılıcın yarısını geçirir (`bark_ratio`); kutu koparılınca yedi saniye kabuk tutmaz, kökler kurur, gömülemez. Ödülü ardıç tütsüsü.

**Bölge 3'te ayrıca:** **Sapancı** (`scenes/enemies/sapanci/`, `Abası Okçu`dan türer): Tepegöz'ün sürüsünü güden tek gözlü, postlu çoban; sapanını başında çevirip taş atar (`SlingStone`), yaklaşana geri kaçar. Mağarada okçu yoktur. **Kazancı** (Tepegöz'ün aşçısı): sırtında kaynar kazan, elinde kepçe. Yakındakini kepçenin çanağıyla kendine çeker (parry edilir), ardından kazana daldırıp yüzüne kaynar çorba savurur (kalkan tutar, parry edilmez); uzaktakinin önüne kaynar çorba döker (`BoilingSpill`): yere yayılır, birkaç saniye basanı haşlar, kalkan ve parry işlemez. Kutu koparılınca kazan devrilir, çorba kendi ayağına dökülür, bir daha dökemez ve savuramaz; çektiğine koç başıyla tos vurur (`bare_combo`).

**Kulaklı** (`scenes/enemies/kulakli/`, `tools/sprites/kulakli.gd`, Tepegöz'ün Mağarası): Yerin dibinin kulaklı devi; kemik tokmaklı, kül tenli. Dinlerken yürüyeni duymaz; koşan, takla atan, vuran, kımız içen ya da büyü yapan alp'i 300 px'ten duyar, sesin geldiği yerde halka belirir. Dibine gelen sessizi de sezer, ruh sessizdir. Uyanınca da son duyduğu yeri bilir (`heard_at`): uzaktaki sese dört ayak üstünde körlemesine atılır (parry edilir; sessizce çekileni ıskalar, duvara toslarsa sersemler), yakındakine tokmağıyla yeri döver (alçak dalga, zıplanır). Üç saniye ses duymazsa yeniden dinlemeye durur.

**Mini boss: Aşçıbaşı** (`scenes/enemies/asci_basi/`, derin geçidin doğusu): Kazancıların ulusu; iki kazanı omzundaki boyunduruğun iki ucunda sallanır. Yakında göbeğiyle toslar (parry edilir), ardından boyunduruğu çevirip kazanları iki yanda savurur (parry edilmez). İki kazanla uzaktakinin önüne üç gölcüklük kaynar sel yayar (`flood_attack`), tek kazanla Kazancı gibi döker. Ruh her koparışta bir kazanı düşürür; kazansız kalınca satır ağızlı kepçesiyle yürüyerek üç kez doğrar, sonuncusu yere serer (`bare_combo`). Ödülü **kazan kulpu** (hikâye eşyası). Mağaranın düşmanları kendi çizimini taşır (Aşçıbaşı `asci_basi.gd`, Kalkanlı Gölgeler koç kafatası miğferli); sahnede `Enemy.look` ile verilir.

**Mini bosslar** `Enemy.once_id` ile bir kez yenilir: kayda `<bölüm>:<once_id>` geçer, bir daha doğmaz; ödülleri `Pickup.needs_flag` ile o an belirir.

Her düşmanın saldırısından önce net bir **hazırlık animasyonu (telegraph)** olmalı.

**Uyarı parıltısı:** Vuruştan hemen önce silahta veya gözde çakar (`AttackData.glint_offset`). `AttackData.Warning` üç renktir: altın savuşturulur, buz mavisi yalnızca kalkanla tutulur (tüy gibi küçük atışlar), kızıldan yalnızca takla kurtarır, blok tutmaz (istisna: domuz at üstünde zıplanır). Yeni kızıl saldırının taklayla geçildiğini `tests/test_takla.gd` ile dene. Yeni düşman saldırısına `glint_offset` ver.

### Boss: Albastı
- Her formun kendi çizimi, vuruş alanı ve gölgesi vardır (`AlbastiForm`, `data/enemies/albasti_form_1–3.tres`), üçünde de aynı kadındır (`tools/sprites/albasti_beden.gd`): güzelken bozulmuş yüz, ıslak kara saç, saçına dolanmış kundak bezleri, patikler ve çalınmış can ışıkları (`CanIsiklari`; can azaldıkça kaçar, ölünce yumak çözülür, vedaya bağlanır). Çizim değişince `albasti_isik.gd` yeniden çalıştırılır
- **Form 1, kambur** (`albasti_kambur.gd`): al giysili, alp'in üstüne sarkar. Pençe ve saç kombosu, havaya sıçrayıp üstüne iniş, kısa ışınlanma
- **Form 2, dört ayak (%66 can, `albasti_dort.gd`):** Geçişte kemikleri kırılır, giysisi yırtılır, yere düşer. Alçaktır, vuruş alanı da öyle. Arenayı karanlığa gömer, sadece ışık alanlarında görünür (karanlıkta önce gözü ve ağzı); gölge klonları çağırır. Üst üste iki çakılma, yerden yürüyen saç kazıkları, üçlü pençe
- **Form 3, saçtan yükselen (%33 can, `albasti_sac.gd`):** Yere yığılır, sessizlikte saçı kabarıp onu kaldırır. Hayalete dönüşür, kılıç içinden geçer; hayalet atılışı. Ruh kutunu koparınca diz çöker, kısa süre ete kemiğe bürünür; süre (`solid_time`) ya da hasar payı (`solid_limit`) dolunca yine hayalet olur. Hayalet soğuk mavi ve saydam, açık hâli dolu ve sıcak kenarlıdır; süre biterken kenar yanıp söner. Yüzü ve gözleri hayaletken de kendi renginde seçilir (`AlbastiYuz`). Ölünce yumak çözülür, canlar çıktıkça rengi söner (`fade`), gövdesi dağılmadan yere akar (`melt`, `character.gdshader`). Sayılar `AlbastiStats`
- **Form geçişi** (her boss): `BossArena.play_shift(süre)` kısa ara sahnesi, geçilemez; `Hitbox.tempo` ve `power` saldırıları forma göre hızlandırır ve ağırlaştırır
- **Gelişi** (`AlbastiArena`, `albasti:gelis`): savaşa kadar görünmez. Yolda adım adım yaklaşır (`AlbastiIzi`: ateşler kısılır, sonra duvarda gölgesi, `DuvarGolgesi`, sonra ninni, saç, soluk). Arenada ninni, dipten sönen ateşler, uzayan gölge, sessizlik, karanlıkta gözler, sonra kendisi; bir kez oynar, geçilir. Müzik o ana dek susar (`BossArena.silent_prelude`)
- Karanlıkta gizliyken bile saldırı hazırlığında gözleri parlar; yere çakılacağı nokta kırmızı işaretlenir
- Pençeler parry edilebilir, yere çakılma edilemez (takla veya blok)
- Klonlar (`golge_klon.gd`, ikinci formun çizimi) hayalettir: kılıç ve ok içinden geçer (klon dalgalanır), yalnızca ruh kutunu koparınca ya da büyüyle dağılır; bedendeyken yarı saydamdır. Bir kez saldırıp dağılırlar
- Boss can barı ekranın en dibinde, adı solunda aynı satırda; ardında koyu geçiş
- **Giriş sahnesi** (her boss, `BossIntro`, `scenes/ui/boss_intro.tscn`): Arenaya ilk girişte kara şeritler, kamera boss'a kayar, adı Göktürk harfleriyle (`BossArena.intro_runes`, `assets/ui/runes/`, üretim `tools/ui/build_runes.gd`) ve Türkçe, altında kısa söz (`intro_epithet`); üçü de alt şeridin içindedir ve girişte HUD gizlenir (`HUD.set_cinematic`). Geçilmez. Görülen giriş kayda geçer (`giris:<arena>`); sonra yalnızca kısa ad bandı. Testler `GameManager.skip_boss_intros` ile atlar
- **Veda** (`BossFarewell`, arenada `Farewell`): Boss yenilince kamera orada kalır, bir iz belirir, iki söz okunur: ilki hikâyeyi ilerletir, ikincisi soru bırakır. Sözler sahnededir, sahne geçilebilir. `BossArena.holds_reward` açıksa yerdeki ödül veda bitince belirir (Albastı). Kara Kuş ölmez, yuvasında oturur (`kara_kus_rest.gd`). `tests/test_veda.gd`
- **Uzun bosslarda kamera:** `BossArena.ground_line` savaşta zemini ekranın altına oturtur ama can barının en az 20 px üstünde tutar: zemindeki uyarı bara değmez; `intro_height` girişte üst şeridi inceltip başı sığdırır (Erlik). Savaş başlayınca bölge adı silinir
- Giriş ve savaş alp arenanın zeminine basınca başlar (`BossArena.needs_footing`); zıplayarak girenin inişi beklenir
- Savaş başlayana kadar boss alp'i fark etmez ve vurulmaz (`Boss.is_waiting`)
- Savaş başlayınca arena kapısı kapanır; yenilen boss kayda geçer ve geri gelmez

### Boss: Yelbegen
- Yedi yılan boyunlu dev; sökülmüş ağaç gövdesini topuz gibi taşır. Savaş başlayana kadar uyur
- **Deri ve soluk:** Derisi kılıcın yalnızca üçte birini geçirir. Tek soluğu (`YelbegenBreath`) başların arasında gezer, bedendeyken belli belirsiz görünür. Ruh onu koparınca dev diz çöker (`Breathless`): deri yumuşar, ilk vuruş kritiktir, vuruşlar açıklığı kısaltmaz. Doğrulunca soluk bir süre koparılamaz
- **Faz 1:** Başların ısırık kombosu (parry edilir), yere inen topuz ve iki yana yürüyen toprak dalgası (zıplanır), arenayı boydan boya koşu (takla ile içinden geçilir, duvarda sersemler)
- **Faz 2 (%50 can):** Üç başı düşer, canı tam dolar ve 1,5 katına çıkar (`health_scale`); dev büyür (`size_scale`, `CharacterVisual.size_scale`), derisi kızıla döner, kanlı yaraları açılır; geçiş ara sahnesinde kükrer, çamlar devrilir. Hamleleri baştan başkadır (Pound ve Charge yoktur):
  - **Kopan başlar** (`SeveredHead`): arenada diri kalır, yaklaşanı ısırır; bir vuruş bir süre susturur
  - **Boyun yağmuru** (`Strike`, `HeadStrike`): kalan dört baş sırayla işaretli yerlere iner
  - **Yer yaran** (`Crush`, `CrushRing`): bütün arenayı yarar; kalkan tutsa da yaralar ve savurur, yalnızca halka daralınca atılan takla kurtarır (`AttackData.roll_window`)
  - **Ay soluğu** (`Devour` → `MoonBreath`, `MoonFire`): yuttuğu ayı kusar; soğuk ışık duvara yürüyüp döner, ardında soğuk alev bırakır. Yutarken soluğu koparılırsa ay kurtulur, dev daha uzun diz çöker
  - Alçak topuz savurması (zıplanır) ve birleşik ısırık kombosu
- Ruhu çıkarmanın yeri uzun açıklıklardır: saplı kalan topuz, duvara çarpma, boyun yağmurunun sonu ve ay yutma

### Boss: Tepegöz
- Çobanla perinin oğlu, alnını kaplayan tek göz (Dede Korkut). Ceset tenli, kambur, kafatası kuşaklı; kare 360×264, ayak (156, 256). Ocağın başında uyur, arenaya girilince doğrulur. Yatağın ağzındaki duvar resmi (`tepegoz_resmi.tscn`) nasıl yenildiğini üç karede gösterir
- **Yüzük ve göz:** Peri anasının yüzüğü derisini kılıca kapatır, bedene vuruş seker; seken vuruşta yüzük parlar ve çınlar (`TepegozRing.flash`). Yalnızca tek gözü yaralanır. Ayaktayken göz zıplayarak bile erişilmez, dev eğilince iner. Gözün her karedeki yeri `data/enemies/tepegoz_eye.tres` içindedir (`SpritePoints`); çizim değişince `tools/sprites/tepegoz_eye.gd` yeniden çalıştırılır
- **Hamleler:** dönüşlü savurma (`swipe` + `back`, parry edilir), yumruk (`slam`), çiğneme (`stomp`: bacaklarının arasına gireni hemen, `underfoot`), sıçrayış (`Leap`: ineceği yer işaretli, inince göz yerde), yakalama (`grab` → `Eat`: avucunda ısırır; ruh yüzüğü koparınca el açılır, dev sersemler)
- **Kaya:** Söktüğü kayayı oyuncunun durduğu yere atar (`ThrownRock`). Kaya yerde kalır, üstüne çıkılır; oradan zıplayınca ayaktaki göze erişilir. Arenada bir kaya olur
- **Göz ruhu görür:** Gözün önüne gelen ruhu kapar (`Snatch`), Tin'ini emer, ruhu bedene savurur; hızla kaçan ruh kurtulur. Gözün gerisinden gelen ruh yüzüğü koparır (`TepegozRing`): deri birkaç saniye kılıca açılır
- **Kör etme (%50 can):** Can tabanda durur, dev gölcüğe koşarken ocaktaki koyunu devirir: şişin ucu akkordur (`Reel`, `Wash`). Şiş E ile kapılır ve alp'in silahı olur (`Player.borrow`, her zırhta kendi çizimi): savurur. Elde, ocakta ve yerde aynı boydadır (50 px). Suya eğilen göze savrulunca dev kör olur, şiş elde kalır; savaş bitince ya da F ile bırakılır. Dev görüyorken bırakılırsa ocağa döner; göze bir vuruş daha onu yine gölcüğe yollar
- **Faz 2:** Kör, sese döner ve oraya koşar ya da sıçrar; hamleleri hızlı ve ağırdır (`phase_two_tempo`, `phase_two_power`), savurması yumrukla biter. Koşmak, takla, saldırı ve kımız içmek ses çıkarır (yerde halka görünür); yürümek ve ruh sessizdir ama dibine geleni duyar. Kör dev ruhu görmez: yüzük her yönden koparılır, deri yalnızca yüzük kopukken kesilir
- **Son:** Can %18'e inince diz çöker (`Spent`), artık yalnızca kınsız kılıçla ölür. Alp'in adını sorar, alp susar (`TepegozArena.ask_name`): saklamaz, bilmez. Son bağ çözülünce kılıç kayadan sıyrılıp ruhun eline uçar, demir çözülüp ruhun dokusuna ve boyuna geçer (`demir_cozulur.gdshader`; ruhun kılıçlı sayfası `alp_ruh_kilic`); ruh devin yanında K ile başını keser ve ruh kılıcı kalıcı olur. Üçüncü bağdan başın kesilmesine kadar beden vurulmaz, Tin azalmaz, ruh geri dönmez (`Player.keep_spirit_out`)
- **Kayadaki kılıç** (`KinsizKilic`, `SwordKnot`, `tools/environment/duvardaki_kilic.gd`): Arenanın ortasındaki kaya direğine gömülü, peri anasının üç altın bağıyla bağlı. Bağlar devin formlarında gevşer (`open_sword`: gözü açık, kör, diz çökmüş), ruh çözer. İlk ikisinin ışığı devi sersemletir (`dazzle`). Zamanında çözülmeyen bağ sonraki formda da çözülür
- Yeni anlarda ekranın altında kısa söz belirir (`TepegozArena.HINTS`)
- **Ödül:** Peri Yüzüğü (`taki:peri_yuzugu`), Heybe'den takılır

### Boss: Kara Kuş
- Bayterek'in tepesindeki gök kuşu (delik savaşta kapanır, `Lid`; `scenes/bosses/kara_kus/`, çizimi `tools/sprites/kara_kus.gd` → `kara_kus_firtina.gd`, `kara_kus_tutulma.gd`; kare 384×300, ayak (192, 236); kanat üç boyutlu iskelettir, omuz, dirsek ve bilek ayrı bükülür; geçişleri `kara_kus_visual.gd` bağlar). Yuvada oturur, arenaya girilince havalanır; savaşta kamera yukarı bakar (`BossArena.camera_lift`)
- **Çöktüğünde** öbür düşmanlar gibi sarıya boyanmaz: kendi renginde kalır, bir kez ışır, sonra iki koyu çizgi arasında altın kenar atar (`KaraKusVisual`, `character.gdshader` `opening`; üçüncü formda ak altın). Kızıl uyarıyla aynı anda yanmaz
- **Havada tüyü kılıcı geçirmez** (yerden uzanan vuruş `air_ratio`, %15). Yuvadaki sekiz ruh dalından (`SpiritBranch`; kapalıyken hayaldir, ruh dokununca o yandaki dördü 15 saniye taşır, son üçünde yanıp söner) ya da havadan, yerden 14 pikselden yüksekte vuran alp'in vuruşunun %75'i işler (`level_ratio`). Yuvanın iki ucunda kara düğümlü yavrular (`ChickKnot`): ruh düğümü çözünce ana yavrusuna iner, diz çöker (`descend`, `kneel_time`); yerde tam yaralanır ama bir açıklıkta canının en çok `kneel_limit` (%13) kadarını yitirir, sonra kanatla savurup kalkar. Düğümden ananın göğsüne kara bir ip uzanır, savaşın açılışı onu gösterir (`KaraKusArena.prelude`); düğüm 9 saniyede yeniden bağlanır; çözükken boynunda düğüm yoktur (`Free`)
- Formlar canın %66 ve %33'ünde değişir (`form_steps`), vuruş taşmaz
- **Form 1, ana:** Tepede süzülür, dalar (parry edilir); dibe inince kanatla savurur (`kara_kus_wing`, bloklanmaz, parry edilmez, yere serer); iki tüy atar
- **Form 2, fırtına:** Tüylerine şimşek yürür, hava fırtınaya döner (`Level.set_storm`, `Storm`). Çift dalış, beş tüy, alp'i sürükleyen kasırga, işaretli tüy yağmuru
- **Form 3, gün ile ay:** Sağ kanadı güneş, sol kanadı ay olur, gök tutulur (`Eclipse`; alp ince ışıkla çevrilir, yavrular ve ipler karanlıkta parlar). Güneş kanadı (`SunBlaze`): kayan iki bulut gölgesinin dışı yanar. Ay kanadı (`Mode.MOON`): gece iner, ay ışığı geleceği yolu çizer, dört kez süzülür, sonra kanat vurur. Havadayken hiç yaralanmaz, parry de indirmez: düğüm ikiye bölünmüştür (altın ve gümüş yarı), ana ancak 16 saniye içinde **iki yavru birden** çözülünce iner. Bölünen yarı Tin istemez
- **Ödül:** Yada taşı (hikâye eşyası, yuvada belirir). Zaferle yuvanın doğu kapısı açılır, ardındaki dal Yer Ucu'na açılan eşiğe iner

### Boss: Erlik Han
- Yeraltının hanı, alacaklı (`scenes/bosses/erlik/`). Tamu'nun alt katının doğusundaki otağında (`ErlikArena`). Oyunun en zor ve en uzun savaşı; bütün sayılar `ErlikStats` (`data/enemies/erlik.tres`). Formlar canın %66 ve %33'ünde değişir, vuruş bir formdan öbürüne taşmaz
- **Çizim** (`tools/sprites/erlik.gd`, 400×248, ayak (176, 240)): İnan s. 40'taki tasvirden: yeşil demir kılıç, kara yılan kamçı, dizlere inen çatal sakal, geyik boynuzları; demir taç, kurukafa omuzluk, pullu zırh, göğsünde yanan ocak. Form 3 (`erlik_kor.gd`, `torn`): omuzluklar kopar, zırh ve pelerin yırtılır, kaburgalardan kor görünür
- **Hamleler** (`ErlikMove`: vuruş dizisi, ağırlık, uzaklık aralığı, etki), her formun kendi listesi: kılıç kombosu (parry), yere inen kılıç (iki yana alev yürür, dibi güvenli, saplı kalınca uzun açıklık), zehirli kamçı, atılış, ölülerin elleri (`dead_hand`), form 3'te ocağın taşması (`erlik_flame`, aralar güvenli)
- **Form 1:** Kılıç işler. Ruh hanın zincirini (`HanChain`) çözerse Erlik borcunu almaya diz çöker (`collect`), ilk vuruş kritiktir
- **Form 2:** Hanın kutunu çekip üstüne giyer, iki Yek çağırır; kılıç seker (`erlik_shroud.gd`), yine Tin verir. Ruh kutu sökünce diz çöker ve `open_time` kadar kılıca açılır; döngü sürer. Kabuk: gövdeyi önden ve arkadan saran zincir ve hanın soğuk mavi gölgesi (`silhouette.gdshader`); açılınca zincir kopar
- **Form 3:** Alp'in kutunu çeker (`KutPull`), bağ kopmaz, kut geri fırlar: birlik açılır, can ve Tin dolar. Artık yalnızca birlikteyken vuruş işler; oyuncu açıp vurur, kapatıp Tin toplar. Fırlayış alp'i uzağa savurur (`snap_fling`), ardı duvarsa Erlik'in üstünden öbür yana (`snap_fling_over`)
- **Otağın ateşleri:** Savaş başlayınca yedi mangal kapıdan tahta doğru sırayla tutuşur (`Kindling`, `arena_brazier.tscn`, `arena_fires` grubu; `BossArena.kindle_every`); ölünce de zaferde de söner
- `tests/test_erlik_savas.gd` savaşı tuşlarla oynar ve kazanılabildiğini denetler; sayı değişince çalıştır
- Hanın sözü zaferden sonra yanından her geçişte yeniden duyulur; zinciri otağda değil kökün dibinde çözülür
- **Ölmez, diz çöker** (`erlik_yield.gd`): dağılmaz, otağında kalır (`Boss.stays_beaten`), "Beni yendin. Alacağımı yenemedin." der, E ile yine konuşur; hanın kutu zincirine döner
- **Yenilgiden sonra** (`ErlikArena._play_end`, basılı tutunca geçilir): kılıcı düşer (`Yield`, sonra `Yielded`), son sözü alt şeritte çıkar, ateşler söner, otağ soğur (`Atmosphere.set_chill`), sessizlik olur, tahtın ardında yarık (`OtagYarigi`) açılır: duvarda tavandan yere inen, kenarı kırık taş ve kök, dibi yürünen tünele kavuşan bir çatlak (çizimi `tools/environment/otag_yarigi.gd`, açılışı `otag_yarigi.gdshader`); kamera ona bakar, ışık dalgasıyla alp'e döner ve kontrol hemen gelir. Menü, düğme, döküm ve yazılı ipucu yoktur
- **Yarık yolu gösterir:** yere yayılan soluk mavi ışık, geçide çekilen toz, soluk ve kök çıtırtısı (`yarik_soluk`). Otağda `nudge_after` (35 sn) oyalanana ışık bir kez daha atar (`pulse`). Yarık hep açık kalır, kayıttan dönünce de; otağ alp içindeyken soğuktur
- Kayda geçer (`erlik_han`). Oyun kökün dibinde üç sonla biter; döküm (`SonSahnesi.summary`) ve "Ana Menüye Dön" yalnızca sonların ardındadır

## 7. Karakterler

- **Alp (oyuncu):** İsimsiz genç savaşçı. Kutu kopunca kanı çekilmiş: ak tenli, gözlerinin çevresi kızıl boyalı, uzun saçı dağınık; göğsü sargılı, kızıl kaftanı yırtık, saçında kızıl bir boncuk; pelerini yoktur. Kopmadan önce saçı örgülü, kaftanı sağlamdır (`ArmorData.bound_sheets`, `Player.is_kut_bound`). Bedeni bütün silah ve zırhlarda ortaktır (`alp_govde.gd`, `docs/alp_tasarimi.md`); kopmadan önceki hâli yalnızca kılıç ve ödünç yayla çizilir. Her zırhın kendi başlığı vardır (kukuleta, yarım yüzlük, tulga, tüylü başlık; `HEADGEAR`). Kam soyundandır, ata ruhları onu seçmiştir
- **Bezirgan** (`scenes/npcs/bezirgan/`): Yağmadan sonra gelip ölülerin malını toplayan tüccar; yüzü görünmez, tezgâhında sahipsiz çizmeler, kesik örgü, çocuk patiği asılı. İlk karşılaşmada neden geldiğini kendi söyler (`greeting`, `bezirgan:tanisti`). Kurgan Yazısı'nın ıssız obasında ve Ak Yazı'nın kervan konağında oturur. E ile alışveriş menüsü (`ShopMenu`, oyun durur): `stock` ve `prices` ile sarf eşyası satar, **tamgalı yarmak** düşer (Kut geçmez; yarmak kırılan nesnelerden çıkar, ölünce düşmez), heybe dolunca satmaz. Her açılışta sıradaki sözü (`lines`). Çizimi `tools/environment/bezirgan.gd`
- **Tarkan Usta** (`scenes/npcs/tarkan/`, demirci): Tepegöz'ün Mağarası'nın ağılında, örsün başında. E ile örs menüsü (`SmithMenu`): sahip olunan silah Kut ve bir **kara polad** karşılığı +1…+5 güçlenir (her kademe %8 hasar, `PlayerStats.upgrade_damage`, `upgrade_costs`). Kademe kayda geçer (`GameManager.weapon_levels`), Heybe'de görünür. Kara polad (`usable = false` sarf) on yerde: adakların odası, Temir Kan ve sarı çöl (Tamu), Balbal Beyi, Ulu Arçura, Aşçıbaşı ödülleri, gizli kurgan, tilkinin ini, Mezar Yolu'ndaki kamın oyuğu, dar yarığın ötesi
- **Yayuçı** (`scenes/npcs/yayuci/`): Beşinci göğün yaratıcı hatunu (İnan s. 106), soy ipliklerini dokur. E ile soru menüsü (`RiddleMenu`, `RiddleQuestion`); yanlış cevapta susar, dinlenince yeniden sorar. İlk yaklaşmada kamera ona döner, adı belirir (`meet_range`); sorarken ekranda kalır
- **Asena:** Gök renkli bozkurt; rehber, dinlenme ağaçlarında görünür, kısa bilgiler verir. Oyuncu yaklaşınca belirir, uzaklaşınca kaybolur; her belirişinde ağacın `guide_lines` listesindeki sıradaki sözü söyler (ekranın altında). Boyun ata kurdu, alp'in ana-hayvanı; sırrı sonda açılır
- **Ölü kam** (`scenes/npcs/yasli_kam/`, `YasliKam`): Kam davulunun sahibi; yalnızca ruh görür. Üç yerde sırayla konuşur (`meeting`), atlanan karşılaşma yerinde bekler. Yer Ucu'nda andı söyler, alp bedeniyle E ile yineler (`olu_kam:and`). Andtan sonra eksik tanıkları birer sözle sezdirir. Kam sonunun tanıkları ve sözleri `scripts/story/taniklar.gd` içindedir
- **Umay Ana:** Gizli NPC, oyuncuya kutsama verir (ileride). Kesilen kayından elini çekmiştir
- **Boyun hanı:** Adı anılmaz. Zafer için boyunun kutunu Erlik'e adadı. Yalnızca izleri, yazıtları ve Tamu'daki ruhu görülür
- **Erlik Han:** Ana kötü ama alacaklı; oyun boyunca sadece sesi ve gölgesi görülür

## 8. Görsel Stil ve Teknik Kurallar

- **Oyun çözünürlüğü:** 480×270, tam sayı ölçekle büyütülür (pixel-perfect)
- Godot ayarları: `stretch mode = canvas_items`, `texture filter = nearest`. Çizimler keskin kalır, ışık ve gölgelendiriciler pencere çözünürlüğündedir. `snap_2d_transforms_to_pixel` kapalı kalmalı, açılırsa paralaks titrer
- **Karakter boyutu:** Oyuncu ~32×48 px, normal düşmanlar 32–64 px, bosslar 96–160 px
- **Tile boyutu:** 16×16 px
- **Palet:** Koyu lacivert, kömür siyahı, kemik beyazı, kan kırmızısı, altın sarısı vurgular
- **Motifler:** Göktürk yazısı, koçboynuzu ve kurt motifleri, balbal taşları, kurgan mezarları
- **Sprite üretimi:** Karakterler `tools/sprites/` içindeki betiklerle çizilir (ortak palet, iskelet, elle çizilmiş baş). Üretim: `godot --headless --path . -s res://tools/sprites/build_sprites.gd`, ardından `--import`. Çıktı: `assets/sprites/<ad>.png` ve `<ad>_frames.tres`. Araç çalışınca PNG'nin üstüne yazar; elle çizilen karakteri `build_sprites.gd` listesinden çıkar
- **İskeletler:** `rig.gd` (insan) → `golge.gd` (kutu çalınmışlar) → `erlik.gd` → `erlik_kor.gd`, `kulakli.gd`, `alp.gd` (pozlar, silah tutuşu) → `alp_govde.gd` (beden, giysi, zırhlar) → `alp_uzun.gd` (kılıç), `alp_uzun_once.gd`, `alp_yay_once.gd` (kopmadan önce), `alp_ruh.gd`, `alp_balta.gd`, `alp_mizrak.gd` (silah başına ayrı sayfa, eklenen hareketler `add_moves`; silah çizimleri `axe.gd`, `spear.gd`, `club.gd`, `bow.gd`; `alp_comak.gd` kılıcın, `alp_yay.gd` mızrağın saldırılarından türer), zırhlı sayfaları (`alp_<silah>_<zırh>`: `kuyak`, `abasi`, `golge`, `elbise`) `build_sprites.gd` aynı betiklerden `armor` vererek üretir; `kurt.gd` (dört ayaklı) → `kara_kurt.gd`, `asena.gd`; `pura.gd`, `tiyin.gd`, `abirga.gd`, `yek.gd`, `aldaci.gd`, `temir_kan.gd` (kendi iskeletleri, `prop.gd` tabanlı); `at.gd` (Boz At, eyerli; binen alp ayrı çizilir) → `yilki.gd`, `yilki_kara.gd` (eyersiz yılkı); `albasti.gd` (süzülen ruh, dalgalanan saç) → `ocak_iyesi.gd`; `albasti_beden.gd` → `albasti_kambur.gd`, `albasti_dort.gd` (→ `golge_klon.gd`), `albasti_sac.gd`; `arcura.gd` (kütük kılığı `tools/environment/stump.gd` ile ortak); `yelbegen.gd` (yedi boyun) → `yelbegen_yarali.gd` (faz 2); `tepegoz.gd` (tek göz, `zoom` 1.65) → `tepegoz_kor.gd` (faz 2)
- **Sprite kareleri:** 96×80 px, ayak noktası (48, 76), sağa bakar, her satır bir animasyon. Bosslar daha büyük kare kullanır (`frame_size`, `foot`; Albastı 330×236, ayak (165, 186); Ulu Arçura 272×204, ayak (132, 194); Yelbegen 268×214, ayak (120, 206); Tepegöz 360×264, ayak (156, 256)); sahnede `Sprite.offset = -foot`
- **Ara kareler ve dizim:** Betikler yalnızca ana pozları yazar; `rig.gd` `_filled` her iki pozun arasına bir ara kare koyar (süre değişmez), `_drape` kumaşı ve saçı gövdenin hareketine geciktirir (`sway`, `flutter`). Karesi kodla seçilen animasyon `stepped()` içinde muaf tutulur (atın `Jump`'ı). Karakter sayfalarında (`packs_tight()`) kareler dört yandan kırpılır, aynı kare bir kez durur, tam yeri `AtlasTexture.margin` tutar; `SpriteVisual` gölgelendiriciye tam kareyi (`frame`) verir. Karakter çizen yeni gölgelendirici sayfadaki yere (`UV`, `REGION_RECT`) değil `VERTEX` ya da `frame` değerine bakmalı. `tools/sprites/repack.gd` var olan sayfayı yeniden çizmeden sıkı dizer
- **Yüzey dokusu** (`rig.gd` `surfaces`, `pixel_canvas.gd` `_textured`): Rampaya `flesh`, `scales`, `hair` ya da `bark` verilir; doku uzuvla birlikte döner. Büyük gövdeler içindir (Tepegöz, Yelbegen), küçük karakterde kirlilik yapar
- **Parlayan katman:** `glow_colors` verilen karakter için ayrıca `<ad>_glow` sayfası üretilir (Albastı'nın karanlıkta yanan gözleri); `EyeGlow` düğümü `Visual` içinde onu gösterir (Pura, Kara Tiyin, Abırga)
- **Karakter boyası:** Bütün karakterler `character.gdshader` kullanır: kenar ışığı, vuruş parlaması, durum rengi, tehlike çevresi, dağılma. Ölüm ve ışınlanma karelerine dağılma çizilmez, `visual.dissolve` yapar Zeminle aynı renkteki yaratığa `SpriteVisual.outline` ince soğuk kenar verir (Yek)
- **Vuruş parçaları:** Kan, kıvılcım, toz, köz ve Kut taneleri tek düğümdedir (`HitDebris`), sayıları sınırlıdır; `GameFeel` üzerinden çağrılır
- **Animasyon adları:** Durum adı (`Idle`), hareket ederken `<Durum>_move`, saldırıda `<AttackData.animation>_windup / _active / _recovery`. Saldırının içinde ayrı poz gerekirse durum `visual.held_pose` atar (Albastı'nın yükselişi ve düşüşü)
- **Yere serilme animasyonları** (`Fallen`, `Fallen_up`) elle çizilmez; `rig.gd` `all_animations()` onları `fall_angle()` ile türetir
- **Çevre nesneleri:** `tools/environment/` içindeki betikler (`prop.gd` tabanı); aynı `build_sprites.gd` ile üretilir. Yalnızca bazılarını üretmek için sona ad eklenir: `-- tug campfire`. Nesneler karakterlerden soluk renklidir
- **Balbal heykel değildir** (İnan, s. 230): kaba, yontulmamış taştır (`balbal.gd` türleri: üç sıradan, `balbal_damgali`, `balbal_bos`); `balbal.tscn` türünü yerinden seçer. Kadehli heykel (`tas_heykel.tscn`) yalnızca hanın yazıtının yanında ve ana menüdedir
- **Karolar:** `build_tiles.gd` karo resmini ve TileSet'i üretir. Toprak ve taş karosu komşularına göre seçilir: haritayı değiştirdikten sonra `godot --headless --path . -s res://tools/environment/paint_level.gd -- <bölüm.tscn>` çalıştır. Bölümde `Tiles`, `BackTiles`, `Weeds`, `Grass` katmanları olur; `Tiles/Shade` (`GroundShade`) toprağın içini karartır
- **Duvar ve toprak kabartması:** `tools/environment/relief.gd` her temaya 512×512 dikişsiz `<tema>_relief.png` (duvar kabartısı, oyuklar, toprak tabakaları) ve oyukların ardındaki `<tema>_deep.png` çizer; `build_tiles.gd` üretir (sona tema adı eklenebilir). `GroundRelief.dress` bölüm açılırken `Tiles` ve `BackTiles` katmanlarına `ground_relief.gdshader` verir; oyuğun parlaklığı `GLOW`, kabartının gücü `STRENGTH`. Karo gölgelendiricilerinde satır aralığı 16 değil 18 pikseldir (`PITCH`; Godot karo resmini kenar payıyla yeniden dizer)
- **Kare karşılaştırma:** `G=<godot> bash tools/kareler.sh <etiket> [kare]...` bölgelerden ve bosslardan sabit kareler alır (`build/grafik/<etiket>/`); çizim değişince önce ve sonra çalıştır
- **Görüntü belleği:** Yalnızca gereken yüklü durur. Alp'in sayfalarını `AlpSheets` autoload'u tutar: iki yuvanın silahı giyilen zırhla, beklenen ödünç silah (`Player.expect_borrow`) ve Heybe'de seçili satır (`prepare_look`); öbürleri arka planda gelir, hazır olana kadar eski çizim görünür. Silah, zırh ve sahne dosyalarına alp'in `SpriteFrames` kaynağı bağlanmaz, yolu yazılır: bağlanan her sayfa hep bellekte kalır. `LevelExit` uzaklaşılan geçidin bölümünü bırakır (`ScreenFade.forget_scene`). `tools/bellek.gd` bölge bölge belleği, `tools/takilma.gd` en uzun kareleri ölçer; `tests/test_bellek.gd` denetler
- **Yol ölçümü:** `tools/yol_olc.gd` boss'tan boss'a yolu tuşlarla oynar, bulmaca ve dövüş dahil süreyi yazar; duraklar `tools/yollar.json` içindedir. Canı bitince yerinde doldurulur ve bu yazılır. Bosslar arası yol yolu bilene en az 5 dakika sürmelidir
- **Performans ölçümü:** `tools/olcum.gd` bölümlerde ve boss savaşlarında yükleme, kare süresi ve görüntü belleğini gerçek zamanda ölçer (çalıştırması dosyanın başında); başka iş koşmazken, tek başına çalıştır
- **Derinlik katmanları** aynı boyama aracıyla kendiliğinden eklenir: `Tops` (ayakların gerisindeki üst yüzey), `Lips` (ayakların önü ve sarkan ot), `Bank` (yolun ardındaki sırt), `Tiles/Rocks` (toprağın yüzündeki kayalar). Çarpışma değişmez, ayak çizgisi yine karonun üst kenarıdır. Büyük dekor (`offset` ile) yüzeyin gerisinde durur
- **Ön plan:** `front_layers.gd` → arka plan sahnesindeki `Front` ve yeraltı için `DeepFront` (`Foreground`). Yalnızca ekranın altında ve üst kenarında karaltı olur, dövüş alanını örtmez
- **Normal map:** `tools/normal_map.gd` karoların ve sprite'ların kabartısını çizimden çıkarır (`<ad>_n.png`). Çok kareliler `<ad>_frames.tres` içinde, tek kareliler `<ad>_lit.tres` ile kullanılır; sahnede PNG yerine bunu bağla. Elle çizilmiş PNG'nin `_n.png` dosyası da yenilenmeli. Kendi parlayanlarda `is_lit = false`
- **Işık:** Bölümün `ambient`, `deep_ambient` ve `moon_*` değerleri; yeraltında ay söner. `FlickerLight` hem hale hem gerçek ışıktır (`energy`, `reach`, `height`). Işık yalnızca -6 ile 6 arasındaki `z_index` değerlerine düşer. Karakterlerin ayak gölgesi `GroundShadow`
- **Kutun ışığı** (`KutLight`, `scenes/player/`): `Level.kut_light` açık bölgede (Tamu) alp çevresini aydınlatır, ruh çıkınca ruhla gider; `seals_spirit` takısı (Peri Yüzüğü) söndürür. Düşük efektte halesi yok, ışığı var
- **Ateşin gölgesi:** `FlickerLight.casts_shadow` açık ateşlerin ışığını karakterler keser (yalnızca arkadaki yüzeylerde), `GroundShadow` ateşten öteye uzar
- **Hava** (`Atmosphere`, `scenes/levels/atmosphere/`): Arka plan sahnesinde durur; pus, ay huzmesi, alçak sis, ışıma ve renk ayarı. Değerler bölge ve yeraltı başına `AtmosphereData` (`oba`, `kurgan`, `orman`, `kok`, `dag`, `magara`, `yazi_gece`, `yazi_sabah`, `bayterek`). Yeni bölge: arka plana `atmosphere.tscn` koy, `surface` ve `deep` ver. `mist_behind` artınca düşmanlar silikleşir, `back_shade` onları öne çıkarır
- **Ortak gölgelendirici değerleri:** `rim_color`, `rim_strength`, `wind_strength` havadan gelir, yeraltında kısılır
- **Yaşayan dünya** (`scenes/objects/world/`): Her bölümde bir `Air` düğümü (`LivingWorld`; `oba_air.tscn`, `orman_air.tscn`, `bozkir_air.tscn`) bulunur. Otlara rüzgârı verir, otu yürüyenlerden eğer, uçuşanları (`Swarm`) kameranın çevresinde tutar. `BackTiles` duvarı olan boşluk kapalı yer sayılır
- **Rüzgâr:** Ortak esinti `wind.gdshaderinc` içinde. Yeni nesneye `wind_prop.gdshader` verilir (`frame`, `foot`, `stiff`, `bend`). `wind_tiles.gdshader` karo türünü `STRIPS` satır numarasından tanır; satırlar değişirse orası da değişmeli. `wind_wave` (havadan) otların üstünden geçen rüzgâr dalgasıdır; bozkırda açılır
- **Bozkırda yaşam** (`scenes/objects/world/`): `GroundBirds` hızlı geçenden ürküp havalanır. `GooseFlock` arka planda Kuş Yolu boyunca V çizer. Düşük efektte kuşlar çizilmez
- **Ufuktaki Bayterek** (`Landmark`, `scenes/levels/landmark.tscn`): Arka plan sahnesine konur, kamerayı izler. `near_from` → `near_to` bölümün batısından doğusuna ağaca yakınlıktır; ağaç büyür, ayağı ufkun altına iner. Oba 0–0.1, Kurgan Yazısı 0.12–0.32, dağ eteği 0.35–0.45, Ak Yazı 0.55–1. Ormanda yoktur, yeraltında söner
- **Hikâye noktaları:** `LoreSpot` (E ile okunan satırlar, ilk okunuşta `flag`), `GoodsPickup` (yerdeki `GoodsData`, heybenin Eşyalar sekmesine girer; başlığı boşsa eşyanın adı görünür)
- **Su** (`Water`): Zeminin üst çizgisine konur, çarpışması yoktur. Gölet zeminin önünde durur ve altı dolu toprak olmalıdır; `is_puddle` yürünen yüzeydedir, yüksekliği 10–14 px. Yerleşimi `tests/test_dunya.gd` denetler
- **Karo temaları:** `ground_tiles.gd` içindeki `THEMES` (`oba`, `orman`, `magara`, `bayterek`, `tamu`); her tema kendi karo resmini ve TileSet'ini alır. `bayterek` temasında taş ak kayın kabuğu (`_bark`), arka duvar öz odunudur (`_heartwood`), basamaklar ince kayın dalıdır (`_twig`), döşeme dal sırtıdır (`_limb_color`)
- **Arka plan:** `build_backdrop.gd` (orman katmanları ve sis: `forest_backdrop.gd`, dağ: `mountain_backdrop.gd`, bozkır geçitleri ve Bayterek: `steppe_backdrop.gd`) → `assets/backgrounds/`. Gök ekrana sabit, bulut ve dağ katmanları 640 pikselde bir tekrar eder. Uzak katmanlar `SOFTNESS` ile önceden bulanıklaştırılır, sahnede `texture_filter = Linear`
- **Duvar yazıları:** Gerçek Göktürk harfleri, sağdan sola okunur: *kut*, *alp*, *kök* (gök)
- **Arayüz çizimleri:** `tools/ui/build_ui.gd` → `assets/ui/frames/` (üretim: `godot --headless --path . -s res://tools/ui/build_ui.gd`, sona ad eklenirse yalnızca onlar). Keçe zemin, dikişli deri kenar, köşelerde koçboynuzu (`panel`), altın kemer tokası seçili düğme (`button_focus`), kilim şeridi (`divider`), koçboynuzlu boss barı (`bar_boss`, boyu 14 px sabit), kurt başı madalyonu, Kut ve kımız simgeleri, Heybe sekme simgeleri, logo. Dokuz dilimli çizimlerin kenar payı betikteki `MARGINS` ile `ui_theme.tres` içinde aynı olmalı (`tests/test_arayuz.gd` denetler)
- **Yazı tipi:** `assets/fonts/kut/` (OFL, lisansları yanında): `title.tres` (New Rocker; `TitleLabel`, bölge adı, ölüm ve boss yazısı), `menu.tres` (Fira Sans Condensed; menüler, ipuçları, eşya açıklamaları, temanın varsayılanı) ve `speech.tres` (Alegreya; `SpeechLabel`, `SpeakerLabel`: konuşmalar ve hikâye sözleri). İçe aktarmada `hinting = 2`, `subpixel_positioning = 3`: çeyrek oyun pikseli 1080p'de tam bir ekran pikselidir, küçük yazı keskin kalır; değiştirme. Başlık büyük harfle yazılmaz: `UI.title_case`. Ok ve simge harfleri bu yazılarda yoktur
- **Ortak tema:** `assets/ui_theme.tres` proje geneline bağlıdır (`gui/theme/custom`); sahneler kendi temasını vermez, yazı rengi ve boyu için tür çeşitlerini kullanır: `TitleLabel`, `HeaderLabel`, `HintLabel`, `StatLabel`, `LoreLabel`, `FadedLabel`, `TabButton`, `InsetPanel` (açıklama kutusu), `StripPanel` (söz şeridi). Seçili düğme her zaman altın tokadadır; fareyle üstüne gelinen düğme seçilir. `StatBar` çerçeveyi `frame` ve `frame_margins` ile çizer; `tick_every` çentik, `warn_ratio` can azalınca nabız, `is_flowing` akan ışık (Tin). Alp'in barları `bar_life`, `bar_stamina`, `bar_tin` (ucu taşlı toka, boyları sabit: 13, 9, 9 px)
- **İpuçları ve sözler:** Öğretici kutular `UI.TIPS` grubundadır; oyun durunca (menüler), ad sahnesinde (`UI.CARDS`) ve ara sahnede hepsi gizlenir. Yerden alınan eşyanın sözü `HUD.queue_subtitle` ile yazılır: okunan sözü silmez, sırasını bekler. Süreli yeni söz `UI.read_time(söz, en az)` kadar kalır (İngilizcesi uzunsa uzar)
- **`UI` autoload'u** (`scripts/autoload/ui.gd`): Son giriş cihazı (`device`, `device_changed`) ve ona göre ipucu satırı (`UI.hint([["accept", "seç"], ...])`, adlar `KEYS` içinde); panel açılışı `UI.pop_in(control)`: kısa kayma ve belirme, Düşük efektte anında (`UI.is_calm()`); konumu kapsayıcının yönetmediği düğüm verilir (CanvasLayer'ın `Center`'ı). Yeni menü açılışta `ui_open`, geri dönüşte `ui_back` çalar
- **Geçici grafik:** Gerçek sprite'lar gelene kadar renkli dikdörtgenler/basit şekiller kullan. Kod, sprite'lar sonradan kolayca değiştirilebilecek şekilde yazılsın.

## 9. Ses
- Kopuz, kam davulu, gırtlak şarkısı (hömey) tınıları
- Bölgelerde sessizliğe yakın ortam sesi; boss savaşlarında müzik
- **Üretim:** Sesler de çizimler gibi kodla üretilir (`tools/audio/`): `synth.gd` (tel, davul, hömey, gürültü), `sfx.gd`, `ambience.gd`, `music.gd`. Çalıştırma: `godot --headless --path . -s res://tools/audio/build_audio.gd` (yalnızca bazıları için sona `-- parry albasti`), ardından `--import`. Kaydedilmiş gerçek ses aynı adla üstüne konabilir; o zaman adını `PEAKS` listesinden çıkar
- **Gürlük dengesi** her betiğin `PEAKS` tablosunda (dB). Müzik vuruş seslerini örtmemeli
- **Çalma:** `AudioManager.play_at(&"ad", konum)` dünyadaki, `play(&"ad")` konumsuz sesler. `<ad>_1, _2...` dosyaları çeşittir, rastgele seçilir. Dosyası olmayan ses sessizce atlanır
- **Saldırı sesleri** `AttackData` içinde (`windup_sound`, `swing_sound`, `hit_sound`), fark etme ve ölüm sesleri `EnemyStats` içinde. Blok ve parry sesini `GameFeel.play_hit` çalar
- **Vuruş sesleri** katmanlıdır. Kritik, öldürme ve boss ölümü sesi `ImpactData.stinger_sound` ile üstüne biner; ağır darbede `AudioManager.duck()` müziği kısar, ayardaki gürlüğe dokunmaz
- **Ortam:** Bölümün `ambience`, `deep_ambience`, `deep_y` değerleri; yeraltında dünya sesleri yankılanır ve adımlar taşa döner
- **Bozkır müziği:** `Level.music` bölgede yüzeyde çalan sakin müziktir (`bozkir`, kopuz ve dem); bozkır geçitlerinde var, savaş bölgelerinde yok
- **Boss müziği:** `BossArena.music` savaşla başlar, ölünce veya zaferde susar. `rage_music` aynı uzunlukta ikinci katmandır, boss `arena.set_rage(true)` ile açar (her boss'un kendi müziği ve öfke katmanı var). **Form yuvaları** (`BossMusic`): `<boss_id>_<form>` ve zaferde bir kez `<boss_id>_son`; önce KUT.exe'nin yanındaki `muzik` klasörüne, sonra `assets/audio/music/boss/` içine bakar, dosya yoksa eski müzik çalar. Arenası olmayan Tuğrul, Temir Kan ve Yutpa için `Enemy.music_slot` ve `RoadMusic`: görünce başlar, kaçınca susar, dosya yoksa bölgenin sesi sürer. Ad, süre ve döngü `docs/muzik_listesi.md`
- **Kanallar:** Music, Sound (altında Ambience ve World). Dördünün gürlüğü de Ayarlar'ın Ses sekmesinden ayarlanır, `user://settings.cfg` içinde durur
- **Menü sesleri:** `ui_move` (gezinme), `ui_select` (onay, her düğmede kendiliğinden), `ui_back` (geri, kapatma), `ui_tab` (sekme), `ui_open` (panel açılışı), `intro_drum` (açılışın her karesi)

## 10. Kontroller

| Eylem | Klavye | Gamepad |
|---|---|---|
| Hareket | A / D | Sol çubuk |
| Zıpla | Space | A |
| Platformdan in | S + Space | Aşağı + A |
| Takla | Shift (kısa basış) | B (kısa basış) |
| Koşma | Shift (basılı tut) | B (basılı tut) |
| Hafif saldırı (havada, koşarken, takladan çıkarken, kutsuz düşmana bitirici) | J | X |
| Ağır saldırı (yayda basılı tut, bırakınca ok çıkar) | K | Y |
| Yayın yönü (saldırırken) | W A S D | Sol çubuk |
| Blok / Parry | L | LB |
| Şifa (kımız) | R | RB |
| Ruhunu ayır / bedene dön | Q | LT |
| Kut birliği (Erlik'ten sonra) | G | Sol çubuğa bas |
| Ruh: uç / kut kopar | W A S D / J | Sol çubuk / X |
| Ruh kılıcı (Tepegöz'den sonra) | K | Y |
| Silah değiştir | F | Sağ ok |
| Kemerdeki eşya | 1 / 2 / 3 / 4 | LB + yön tuşları |
| Kam yeteneği (büyü) | C | RT |
| Büyü değiştir (basılı tut: davul çemberi) | V | Sol ok |
| Heybe (envanter) | I / Tab | Select |
| Etkileşim / ata bin, in | E | Yukarı ok |
| Atı çağır (bozkırda) | H | Aşağı ok |
| Harita | M | Sağ çubuğa bas |
| Duraklat | Esc | Start |
| Menü: seç / ayarla / onayla / geri | W-S / A-D / Enter / Esc | Yön / Yön / A / B |
| Menü sekmesi (Ayarlar, Heybe) | Q / E | LB / RB |

Tüm tuşlar Godot **Input Map** üzerinden tanımlansın (sabit tuş kodu yok). Tablodakiler varsayılandır; oyuncu Ayarlar'dan değiştirir. Oyundaki metne tuş adı yazılmaz: `{eylem}` yazılır, `UI.fill` / `UI.write` atanan tuşu koyar.

## 11. Kod Mimarisi

```
res://
├── scenes/
│   ├── player/         # Player.tscn + script
│   ├── enemies/        # Her düşman ayrı sahne
│   ├── bosses/
│   ├── levels/         # Bölge sahneleri
│   ├── ui/             # HUD, menü, boss barı
│   ├── npcs/           # Asena
│   └── objects/        # Kutsal ağaç, kapı, kut yığını, dekor
├── scripts/
│   ├── components/     # HealthComponent, StaminaComponent, Hitbox, Hurtbox
│   ├── state_machine/  # Genel durum makinesi
│   └── autoload/       # GameManager, SaveManager, ScreenFade, AudioManager, GraphicsSettings, UI, AlpSheets
├── tools/
│   ├── sprites/        # Karakter çizim betikleri
│   ├── environment/    # Karo, çevre nesnesi ve arka plan betikleri
│   └── audio/          # Ses ve müzik üretim betikleri
│   └── ui/             # Arayüz çizimleri (çerçeve, logo, HUD simgeleri)
├── assets/
│   ├── sprites/
│   ├── tiles/
│   ├── backgrounds/
│   ├── audio/
│   └── fonts/
└── data/               # Silah, düşman istatistikleri (Resource dosyaları)
```

**Kurallar:**
- Oyuncu ve düşmanlar **durum makinesi (state machine)** ile yönetilsin (Idle, Run, Jump, Attack, Roll, Hurt, Dead...)
- Can, stamina, hasar gibi sistemler **bileşen (component)** olarak ayrı yazılsın, tekrar kullanılabilsin
- Sayısal değerler (hasar, hız, stamina maliyeti) koda gömülmesin; `@export` değişkenler veya Resource dosyalarında dursun
- Kayıt sistemi JSON ile `user://` klasörüne. Yazma her an yarıda kesilebilir: yenisi `.tmp`'ye yazılıp okunarak denetlenir, eskisi `.yedek` olur, sonra yerine geçer; açılışta sağlam olan bulunur (`SaveManager._repair`). `settings.cfg` aynı yolla `SafeConfig` üzerinden yazılır ve okunur, doğrudan `ConfigFile.save` kullanılmaz
- Her çalışan özellikten sonra git commit at
- Testler `tests/` klasöründe; değişiklikten sonra çalıştır: `godot --headless --fixed-fps 60 --path . -s res://tests/test_<ad>.gd`. `user://` gerçek kaydı da tutar: aynı anda iki oyun çalışacaksa her birine ayrı `APPDATA` ver
- **Bölüm yükleme** (`ScreenFade`): Aynı anda tek bölüm arka planda yüklenir. İçinden sahne `preload` eden betik `ScreenFade.WARM` listesine girer, yoksa motor derlerken kilitlenebilir (`tests/test_yukleme.gd` eksiği bulur). Takılan yüklemede oyun kaydedip yeniden açılır (`SaveManager.save_travel`)
- **Sağlamlık** (`docs/saglamlik.md`): Oyun `ScreenFade.close_game` ile kapanır (kayıt yazıldıktan sonra süreç biter; motorun toparlanması arada çöküyordu). `tests/test_tek_kayit.gd` tek kayıtla üç sona gider. `ZORLUK=0/1/2` yol ölçümünü ve Erlik testini o zorlukta koşturur. `tools/metin_dokumu.js` bütün sözleri döker
- **Dil** (`UI.language`, Türkçe ve İngilizce): Oyundaki metin hep Türkçe yazılır; Türkçe sözün kendisi anahtardır, İngilizcesi `assets/ceviri/en.po` içindedir. Yeni ya da değişen her söz oraya da yazılır, sonra `--import` çalıştırılır. `Label` ve `Button` yazısını Godot kendisi çevirir; parçadan kurulan yazıda `tr("%s alındı") % tr(ad)`, elle çizilen yazıda ve `static` işlevde `TranslationServer.translate` kullanılır. `UI.fill`, `UI.write`, `UI.hint` ve `UI.title_case` kendileri çevirir
  - İlk açılışta Windows Türkçeyse Türkçe, değilse İngilizce seçilir (`UI.first_language`); eski ayar dosyası ya da kaydı olan Türkçe kalır. Seçim `settings.cfg` içinde `[language]` bölümündedir, kayda girmez. Ayarlar'ın Görüntü sekmesinden değişir (`LanguageButton`). `-s` ile çalışan test ve araçlar hep Türkçe başlar
  - Terimler ve ilk geçişteki sezdirmeler `docs/ceviri_terimleri.md` içindedir ve teste bağlıdır. `tests/test_ceviri.gd` eksik çeviriyi, tuş ve sayı yerlerini, terimleri; `tests/test_ingilizce.gd` taşan, kesilen ve Türkçe kalan yazıyı bulur (`CEKIM=<klasör>` ile görüntü alır)
- Yeni metin yazınca `tests/test_metin.gd` çalıştır: bütün sözler altyazıda en çok iki satır, Heybe açıklamaları ekranda kalmalı
- **Tanıtım videosu** (`tools/trailer/`, dördüncü sürüm): Tek fikri anlatır: "Bedeninden çık. Ama fazla oyalanma." `cek.sh -s sahne <çekim>` oyunu gerçek bölümlerde oynatıp 1080p kaydeder (`sahne.gd`, ortak işler `cekim.gd`; `-k` küçük deneme), `yazi.gd` Türkçe ve İngilizce yazıları üretir. `kurgu4.js` sahneleri dizer (`SHOTS`; kesmeler yarım saniyelik vuruşa oturur, anlar çekimin günlüğünden okunur) ve `build/tanitim/KUT-tanitim-tr.mp4` ile `KUT-trailer-en.mp4` yapar (ffmpeg gerekir; `taslak` hızlı; `4k` aynı kurguyu ham çekimden 3840×2160 yazar, önce 1080p çıkmış olmalı). Yazılar kalın Alegreya'dır, adres ağaca değmez. Müzik en son yazılır: `kurgu4.js zaman`, sonra `muzik4.gd -- <davul|kopuz_sol|kopuz_sag|hava>`; ruh dışarıdayken davul susar. `kurgu4.js ses` yalnızca sesi yeniden karıştırır. Yalnızca oyunun kendi görüntüsü ve sesi kullanılır; Erlik, tutulma, ruh kılıcı ve sonlar gösterilmez. `kurgu.js` ve `muzik.gd` üçüncü sürümündür
- **Paketleme (Windows):** `godot --headless --path . --export-release Windows build/<klasör>/KUT.exe` hem `KUT.exe`yi hem `KUT.pck`yi üretir; ikisi aynı klasörde durmalı. Exe'nin şirket, telif ve sürüm bilgisi `export_presets.cfg` içindedir, sürüm değişince orası da değişir. `build/` git'e girmez. Her paketten sonra `tools/export_check.gd` projede ve pakette çalıştırılıp çıktılar karşılaştırılır: dışa aktarma bazı değerleri sessizce bozabilir. Yayından önce pakette gizli dosya kalmadığına bak: `all_resources` noktayla başlayan json dosyalarını da alır, `.mcp.json` (API anahtarı) bu yüzden `exclude_filter` içindedir
- Yeni bosslar `Boss` sınıfından türesin ve bir `BossArena` sahnesine konsun (`scenes/bosses/`)

## 12. Yol Haritası

### Aşama 1 — Temel hareket
- [x] Godot projesi kurulumu, pixel-perfect ayarlar, Input Map
- [x] Oyuncu: yürüme, zıplama, takla (i-frame ile), yerçekimi
- [x] Test bölümü (basit tile'lar), kamera takibi

### Aşama 2 — Dövüş
- [x] Hafif / ağır saldırı, hitbox-hurtbox sistemi
- [x] Stamina sistemi ve HUD (can + stamina barı)
- [x] Blok ve parry
- [x] Hit-stop, ekran sarsıntısı
- [x] İlk düşman: Kara Gölge

### Aşama 3 — Souls döngüsü
- [x] Kut kazanma, ölümde düşürme ve geri alma
- [x] Kutsal ağaç: dinlenme, düşmanların yeniden doğması, kayıt
- [x] Kımız ile iyileşme
- [x] Seviye atlama menüsü

### Aşama 4 — Dikey kesit
- [x] Bölge 1: Yağmalanmış Oba (tam bölüm, kısayol kapısı ile)
- [x] Diğer 3 düşman tipi
- [x] Boss: Albastı (3 form)
- [x] Ana menü, duraklatma menüsü, ölüm ekranı ("ÖLDÜN" yerine: **"KUTUN SAVRULDU"**)

### Aşama 5 — Genişleme
- [x] Gerçek pixel art sprite ve animasyonlar
  - [x] Alp (oyuncu), Kara Gölge
  - [x] Kara Kurt, Abası Okçu, Kalkanlı Gölge
  - [x] Albastı ve gölge klonları
  - [x] Çevre: zemin, çadırlar, kutsal ağaç, Asena
- [x] Ses ve müzik
- [x] Bölge 2
  - [x] Kara Orman: bölüm, bölge geçişi, tuzaklar, Arçura
  - [x] Boss: Yelbegen ve arenası
- [ ] Bölge 3 ve sonrası
  - [x] Tepegöz'ün Mağarası: bölüm, bölge geçişi, sarkıt, dar yarık ve kaya tıkacı
  - [x] Yeni düşman: Kazancı
  - [x] Boss: Tepegöz ve arenası

### Aşama 6 — Başyapıta doğru
- [x] Bedenden ayrılma: Oba'da deneme (ata odası)
- [x] Bedenden ayrılmayı yayma
  - [x] Kara Orman: kök geçidi, düğümlü kütükler, süreli düğüm
  - [x] Bosslar: Yelbegen; sonraki bosslar da mekaniği kendince kullanmalı
- [x] Dövüşün derinliği
  - [x] Yeni saldırılar ve bitirici vuruş
  - [x] İkinci silah: balta
- [x] Vuruş hissi: düşman tepkileri, yere serilme, vuruş izi
- [x] Görsel derinlik: üst yüzey, ön ve arka zemin, normal map ışığı
- [x] Işık ve hava: ay huzmeleri, sis, ışıma, efekt ayarı
- [x] Yaşayan dünya: rüzgâr, uçuşanlar, yansımalı su, ateş gölgesi
- [x] Vuruş hissi 2: darbe türleri, ağır çekim, dağılarak ölüm, uyarı parıltısı, katmanlı sesler

### Aşama 7 — Eşya ve dünya
- [x] Silah düşürme, Heybe ve zırh
  - [x] Heybe ve iki silah yuvası
  - [x] Zırh (tek yuva, görünür; savunma ve ağırlık): kaftan ve demir kuyak
  - [x] Düşmandan düşen eşyalar: keçe aba, gölge zırhı
- [x] Takılar: Peri Yüzüğü, kutas, muska
- [x] At: Boz At, ata binilen yer, atlı vuruş
- [ ] Dünya genişlemesi (Bölge 4 ve 5)
- [ ] NPC'ler

### Aşama 8 — İhtişam (`.claude/commands/ihtisam.md`)
- [x] Hikâyenin omurgası: kam sınavı, hanın suçu, alacaklı Erlik, Asena'nın sırrı; ilk parçalar Bölge 1–3'te
- [x] Atla gezilen bozkır geçitleri: Kurgan Yazısı, Ak Yazı, Kazık Yolu, ufuktaki Bayterek
- [x] Arayüz: keçe ve koçboynuzu teması, başlangıç ekranı ve açılış sahnesi, sekmeli ayarlar, HUD ve boss barı, Heybe
- [ ] Binişi derinleştirme
- [x] İkinci oyun testi düzeltmeleri (`docs/duzeltmeler2_ilerleme.md`): üç formlu Albastı ve Erlik, fırtınalı Kara Kuş, kut birliği, zehir, kırılabilir nesneler, görünür geçitler
- [x] Üçüncü oyun testi notları (`docs/oyun_testi.md`): baştan çizilen at ve bosslar, Mezar Yolu'nun dibindeki Albastı, kemer, bölgelerin dinlenme yerleri (OT-13'ten vazgeçildi)
- [x] Oyun testi 3. ve 4. tur (`docs/oyun_testi.md`, OT-43 – OT-84)
- [x] İngilizce (OT-189, `ingilizce` dalı; `docs/ceviri_terimleri.md`, `docs/ceviri_onay.md`)
- [x] Oyun testi düzeltmeleri (`docs/duzeltmeler_ilerleme.md`): boss girişleri, atı çağırma, bozkır müziği, düşme hasarı, harita
- [ ] Büyük anlar: ölçek, dinamik müzik (boss girişleri var)
- [x] Bölge 4: Bayterek'in Dalları (Kara Kuş)
- [x] Bölge 5: Tamu (Erlik Han), kökün dibi
- [ ] Yaşayan NPC'ler
- [x] Üç son (`docs/hikaye_son.md`, MD-40 ve MD-35)
- [ ] Sonraki sürüme kalanlar: Kara Alp ve yapılmayan MD maddeleri (`docs/sonraki_surum.md`)
