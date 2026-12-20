# Büyüler: bugünkü durum ve öneri (OT-41, OT-42)

Onaylandı ve uygulandı (20 Aralık 2026). "Bugün" bölümü değişiklikten önceki hali anlatır; güncel hal `CLAUDE.md`, "Kam yetenekleri".

## Bugün

| Büyü | Tin | Menzil | Etki | Görüntü | Ses |
|---|---|---|---|---|---|
| Davul | 35 | 96, çevre | 2 hasar, duruşu ve kalkanı kırar | Sarı halka | kam_davul |
| Alazlama | 30 | 72, çevre | 6 hasar, ruhanilere 4 kat | Turuncu halka | kam_alaz |
| Aba Töz | 40 | Kendine | 5 sn %40 az hasar, sendelenmez | Kahverengi halka | kam_davul |
| Kut Çekme | 25 | 80, çevre | Kutu kopmuş her düşmandan 40 can | Açık mavi halka | kut_recover |
| Yel Soluğu | 30 | 110, ön | 1 hasar, düşmanı ve oku savurur | Beyazımsı halka | kam_yel |
| Böri Çağrısı | 50 | 260, ön | Kurt gölgesi ilk düşmanı serer, 22 hasar | Mavi halka ve kurt | kam_davul |

**Neden aynı hissettiriyor:** Altısı da aynı davul hareketiyle, aynı sürede (0,9 sn) yapılıyor. Altısında da yalnızca rengi değişen aynı halka (`SpellRing`) çıkıyor. Üçünün sesi aynı. Hiçbiri yerde iz ya da süren bir etki bırakmıyor.

## Öneri

| Büyü | Alp'in hareketi | Görüntü ve ışık | Davranış | Ses |
|---|---|---|---|---|
| **Davul** | Üç tokmak vuruşu | Yerden kalkan toz, art arda üç dalga; davul derisinde altın tamga | Tuş basılı tutulursa üç vuruş: her vuruş bir dalga ve 12 Tin. İlki sarsar, ikincisi kalkanı düşürür, üçüncüsü yere serer | Her vuruşu daha kalın davul |
| **Alazlama** | Tokmağı yere sürter, çevresinde döner | Çevrede yanan gerçek alev çemberi, sıcak turuncu ışık, köz | Çember 4 sn yanar. Üstünden geçen yanar, ruhani yaratık içeri giremez | Tutuşma, süren çıtırtı |
| **Aba Töz** | Davulu göğsüne basar | Alp'in ardında iri ayı gölgesi, omuzlarında keçe; vurulunca post tüyü saçılır | Üç darbe taşır. Her darbede ayı pençesi vurana karşılık verir; 12 sn ya da üç darbede biter | Ayı homurtusu |
| **Kut Çekme** | Elini uzatıp yumruğunu kapar | Düşmanlardan alp'e akan gök rengi iplikler | Basılı tutulur: kutu kopmuş düşmandan iplikle sürekli can akar; hareket ederse kopar. Kutu kopmamış zayıf düşmanda da az işler | Ters çalınan ıslık, kalp atışı |
| **Yel Soluğu** | Derin soluk alıp üfler | Yere yakın yürüyen beyaz hortum, savrulan yaprak ve ot | İleri giden dar hortum (200 px): önüne çıkanı taşır, duvara çarpan ek hasar alır. Okları geri çevirir | Yükselen yel uğultusu |
| **Böri Çağrısı** | Başını kaldırıp ulur | Asena'nın gök rengi gölgesi, ay ışığı, ayak izleri | Kurt 6 sn kalır, en yakın düşmana üç kez atılır; sonuncusu yere serer | Uluma, hırlama |

İlke değişmez: büyü hasar değil açıklık yaratır. Bosslara duruş etkisi bugünkü gibi işlemez. Tin bedelleri toplamda aynı kalır (Davul üç vuruşta 36).

## Arayüz (OT-42)

- **Yuvalar:** Kemerin sağında, kemerle aynı çerçeve dilinde ama **yuvarlak** (kam davulu biçiminde) üç yuva. Seçili olan büyük ve altın kenarlıdır, Tin bedeli altında yazar. Tin yetmezse söner, Aldaçı susturunca üstüne çizgi iner.
- **Tuşlar:** Kemerin 1-4 ve LB + yön tuşlarına dokunulmaz. C (RT) büyüyü yapar, V (sol ok) sıradakine geçer; ikisi de bugünkü tuşlar.
- **Büyü seçimi:** V **basılı tutulunca** davul çemberi açılır: öğrenilen altı büyü çember biçiminde dizilir, oyun ağır çekime girer, yön tuşlarıyla seçilir, bırakınca seçili yuvaya girer. Heybe'nin Kam sekmesi de kalır.
- **Açılışı (OT-36 ile):** Kam davulu bulunana kadar büyü arayüzü hiç görünmez. Davul Kurgan Yazısı'ndaki kam mezarında alınınca kısa bir an yaşanır: davul üç kez çalar, yuvalar belirir, tuş bir kez yazıyla gösterilir. Davuldan önce bulunan büyü (Oba'daki Alazlama, Kut Çekme) öğrenilir ama açıklamasında "davulun yok" yazar. Büyüsü olan eski kayıtta arayüz açık gelir.
