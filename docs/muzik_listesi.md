# Boss müzikleri: yuvalar ve ölçüler

Her boss'un her formunun kendi müzik yuvası var. Yuvaya dosya koyduğun anda o form senin parçanı çalar; koymadığın yuvada şimdiki müzik sürer. Hepsini birden yapman gerekmez.

## Nasıl denersin

1. `KUT.exe` dosyasının yanındaki **`muzik`** klasörünü aç (yoksa oluştur).
2. Parçayı aşağıdaki listede yazan adla koy. Örnek: `albasti_2.ogg`
3. Oyunu yeniden başlat ve boss'a git. Başka bir ayar yoktur.

Parça bitip oyuna kalıcı girecekse dosyayı projede `assets/audio/music/boss/` klasörüne koy (Godot'yu bir kez açıp içe aktarmasını bekle). İki yerde aynı ad varsa `KUT.exe`'nin yanındaki çalar.

## Dosya

| | |
|---|---|
| Tür | `.ogg` (önerilen), `.mp3` ya da `.wav`. MP3 başa dönerken kısa bir boşluk bırakabilir, döngü için OGG daha iyidir |
| Örnekleme | 44100 ya da 48000 Hz, stereo olabilir |
| Gürlük | Şimdiki parçaların tepesi -12 dB. Senin parçanın tepesi de -12 ile -9 dB arasında kalsın: vuruş ve uyarı sesleri müziğin üstünde duyulmalı |
| Ad | Küçük harf, Türkçe harf yok, listedekiyle birebir aynı |

## Döngü

- `_1`, `_2`, `_3` parçaları kendiliğinden döner. Son örnekten ilk örneğe kesintisiz bağlanmalı; sona sessizlik bırakma.
- **Girişi olan parça:** Yalnızca bir kez çalacak bir girişin varsa, parçanın yanına `donus.json` koy ve döngünün başladığı saniyeyi yaz. Parça sona gelince başa değil oraya döner:

```json
{ "erlik_han_3": 12.5, "yelbegen_2": 8.0 }
```

- `_son` parçaları dönmez, bir kez çalar.

## Form değişince ne olur

- Eski parça 1,2 saniyede kısılır, yenisi aynı sürede baştan açılır. Yeni parça ara sahnenin **ilk anında** başlar, vuruşlar ara sahne bitince gelir. Tablodaki "ara sahne" süresi kadar yükselen bir giriş yaparsan savaş tam düşüşte başlar.
- Bir formun dosyası yoksa bir önceki formun parçası kesilmeden sürer.
- Ölünce ve savaş yarım kalınca müzik 1,2 saniyede susar, dönünce birinci formdan başlar.

## Yuvalar

"Önerilen boy" döngünün uzunluğudur; savaş ondan uzun sürerse parça döner. Tempo, şimdiki parçanın dakikadaki vuruşudur; uymak zorunda değilsin.

### Azılı Domuz (gün batımı, at üstünde)
| Yuva | Ne zaman | Ara sahne | Şimdi çalan | Önerilen boy | Hava |
|---|---|---|---|---|---|
| `yaban_domuzu_1` | Domuz iki ağır adım atıp savaş başlayınca | yok | 30 sn, 127 vuruş | 45–75 sn | Dörtnal, av |
| `yaban_domuzu_2` | Öfkelenince (canı azalınca) | yok | aynı parça ve öfke katmanı | 45–75 sn | Aynı koşu, daha sık davul |
| `yaban_domuzu_son` | Domuz yıkılınca, derisindeki korlar sönmezken | | sessizlik | 6–8 sn | Tek dem, soru gibi |

### Sarı Albastı (Oba, mezar odası)
| Yuva | Ne zaman | Ara sahne | Şimdi çalan | Önerilen boy | Hava |
|---|---|---|---|---|---|
| `sari_albasti_1` | Savaşın başı | giriş 3,2 sn | Albastı'nın müziği, 58 sn, 132 vuruş | 60–90 sn | Kız sesi, oyunbaz, güvenilmez |
| `sari_albasti_2` | Canı yarıya inince | yok | aynı | 60–90 sn | Teke koşusu, sertleşen davul |
| `sari_albasti_son` | Yenilince | | sessizlik | 9–11 sn | Dökülen altın yapraklar |

### Albastı (Mezar Yolu'nun dibi)
| Yuva | Ne zaman | Ara sahne | Şimdi çalan | Önerilen boy | Hava |
|---|---|---|---|---|---|
| `albasti_1` | Savaşın başı | giriş 3,2 sn | 58 sn, 132 vuruş | 75–110 sn | Pençe, saç, taş oda |
| `albasti_2` | Can üçte ikiye inince, arena kararır | 2,2 sn | aynı ve öfke katmanı | 75–110 sn | Karanlık; ritim seyrek, nefes yakın |
| `albasti_3` | Can üçte bire inince, hayalet olur | 2,2 sn | aynı ve öfke katmanı | 75–110 sn | Bedensiz ses, ağıt |
| `albasti_son` | Yenilince | | sessizlik | 9–11 sn | Çalınan canlar yükselir |

### Ulu Arçura ve Yelbegen (Kara Orman)
| Yuva | Ne zaman | Ara sahne | Şimdi çalan | Önerilen boy | Hava |
|---|---|---|---|---|---|
| `ulu_arcura_1` | Yelbegen'den önceki savaş; Yelbegen gelirken susar | yok | sessizlik | 60–90 sn | Tahta, kabuk, yaşlı orman |
| `yelbegen_1` | Yelbegen savaşı | ilk gelişte giriş 3,2 sn | 53 sn, 109 vuruş | 75–110 sn | Dev adımı |
| `yelbegen_2` | Can yarıya inince; üç baş düşer, dev büyür | 4,2 sn | aynı ve öfke katmanı | 90–120 sn | Kızıl, kükreyen, yutulan ay |
| `yelbegen_son` | Yenilince | | sessizlik | 9–11 sn | Ay ışığı iner, kök kara |

### Tepegöz (mağara)
| Yuva | Ne zaman | Ara sahne | Şimdi çalan | Önerilen boy | Hava |
|---|---|---|---|---|---|
| `tepegoz_1` | Savaşın başı | giriş 3,2 sn | 58 sn, 100 vuruş | 75–110 sn | Taş, ocak, ağır soluk |
| `tepegoz_2` | Gözü şişle kör olunca | 2,6 sn | aynı ve öfke katmanı | 75–110 sn | Kör öfke; boşluklu, sesi dinleyen |
| `tepegoz_3` | Can %18'e inip diz çökünce, baş kesilene kadar | yok | aynı ve öfke katmanı | 30–45 sn | Son; neredeyse sessiz, tek kopuz |
| `tepegoz_son` | Başı kesilince | | sessizlik | 9–11 sn | Taşa çizilen çentikler |

### Kara Kuş (Bayterek'in tepesi)
| Yuva | Ne zaman | Ara sahne | Şimdi çalan | Önerilen boy | Hava |
|---|---|---|---|---|---|
| `kara_kus_1` | Savaşın başı | giriş 3,2 sn, ilk gelişte önünde yavruların gösterildiği sahne | 60 sn, 127 vuruş | 75–110 sn | Ana, gök, kanat |
| `kara_kus_2` | Can üçte ikiye inince, fırtına | 3,6 sn | aynı | 75–110 sn | Yel, şimşek |
| `kara_kus_3` | Can üçte bire inince, gök tutulur | 3,6 sn | aynı ve öfke katmanı | 90–120 sn | Gün ile ay; en görkemlisi |
| `kara_kus_son` | Diz çökünce | | sessizlik | 9–11 sn | Çözülen ipler, bağışlama |

### Erlik Han (otağ)
| Yuva | Ne zaman | Ara sahne | Şimdi çalan | Önerilen boy | Hava |
|---|---|---|---|---|---|
| `erlik_han_1` | Savaşın başı | giriş | 67 sn, 114 vuruş | 90–140 sn | Han, demir, ağır söz |
| `erlik_han_2` | Can üçte ikiye inince; hanın kutunu giyer | 3,6 sn | aynı ve öfke katmanı | 90–140 sn | Zincir, alacak |
| `erlik_han_3` | Can üçte bire inince; alp'in kutunu çeker, birlik açılır | 6,4 sn | aynı ve öfke katmanı | 90–140 sn | Kopuş, sonra iki sesin birleşmesi |
| `erlik_han_son` | Diz çökünce, ateşler sönerken | | sessizlik | 10–12 sn | Soğuyan otağ |

### Yoldaki mini bosslar
Bunların kapanan arenası, giriş sahnesi ve şimdiki müziği yoktur. Dosya koymazsan bölgenin ortam sesiyle dövüşülür. Parça, mini boss alp'i görünce başlar; alp ölünce ya da kaçınca (4 saniye) susar. Yalnızca `_1` koymak yeter.

| Yuva | Ne zaman | Önerilen boy | Hava |
|---|---|---|---|
| `tugrul_1` | Bayterek, yuvaya çıkan basamaklar: Tuğrul alp'i görünce | 45–75 sn | Kanat, yel, tepeden bakan |
| `tugrul_2` | Canı yarıya inince | 45–75 sn | Aynı, daha sık tüy ve dalış |
| `tugrul_son` | Yenilince | 6–8 sn | Düşen tek tüy |
| `temir_kan_1` | Tamu demirhanesi: Temir Kan alp'i görünce | 60–90 sn | Örs, zincir, ağır adım |
| `temir_kan_2` | Canı yarıya inince | 60–90 sn | Kızgın demir |
| `temir_kan_son` | Yenilince | 6–8 sn | Soğuyan demirin sızısı |
| `yutpa_1` | Kara su kıyısı: Yutpa alp'i görünce | 45–75 sn | Boğuk, ıslak, dipten gelen |
| `yutpa_2` | Canı yarıya inince | 45–75 sn | Aynı, daha aç |
| `yutpa_son` | Yenilince | 6–8 sn | Suya batan ses |

Boş bırakılan `_son` yuvası eksik değildir: sessizlik bilerek seçildi, parça koymazsan öyle kalır.
Yolda karşılaşılan küçük bossların (Balbal Beyi, Kulaklı, Aşçıbaşı) müzik yuvası yoktur; bölgenin ortam sesiyle dövüşülür.
