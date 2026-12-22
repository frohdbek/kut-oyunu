extends RefCounted
## Oyunun ortak paleti. Her dizi koyudan açığa: [kenar, gölge, orta, ışık].

const OUTLINE := Color("0a0912")

const CRIMSON: Array[Color] = [Color("2b0a14"), Color("5c141e"), Color("8f2229"), Color("c04036")]
const GOLD: Array[Color] = [Color("4d3018"), Color("8f6226"), Color("cf9836"), Color("f6d36e")]
const BONE: Array[Color] = [Color("4a4240"), Color("8c7f6e"), Color("c9bb9d"), Color("f1e6ca")]
const FUR: Array[Color] = [Color("1c1b24"), Color("3f3d48"), Color("6b6770"), Color("a09a9c")]
const SKIN: Array[Color] = [Color("4a2b28"), Color("8a5942"), Color("c18a64"), Color("e3b488")]
const NAVY: Array[Color] = [Color("10132a"), Color("1f2648"), Color("364170"), Color("5768a0")]
const LEATHER: Array[Color] = [Color("1b1015"), Color("3a2422"), Color("5e3d2e"), Color("8a6042")]
const STEEL: Array[Color] = [Color("2a2e40"), Color("666f88"), Color("a9b3c4"), Color("eef3f5")]
const HAIR: Array[Color] = [Color("0d0b12"), Color("1a161d"), Color("2c252b"), Color("463a3c")]

## Alp: kanı çekilmiş ak ten, yıpranmış kumaş, post ve sargı.
const ASHEN: Array[Color] = [Color("4a4656"), Color("878294"), Color("bdb7c3"), Color("e6e1e4")]
const WINE: Array[Color] = [Color("16080d"), Color("32101a"), Color("561a22"), Color("7d2c2b")]
const COAL: Array[Color] = [Color("0c0b12"), Color("1c1a24"), Color("302d39"), Color("4d4853")]
const DUST: Array[Color] = [Color("17120f"), Color("352a24"), Color("564438"), Color("7d6653")]
const PELT: Array[Color] = [Color("12121b"), Color("2b2c38"), Color("4b4c5a"), Color("7d7c86")]
const WRAP: Array[Color] = [Color("2c2622"), Color("5c5047"), Color("8d7e6c"), Color("b5a68d")]

## Kutu çalınmışların renkleri: soluk mor gölge, paslı demir, kül rengi ten ve kor.
const SHADE: Array[Color] = [Color("120f1f"), Color("2a2342"), Color("463b66"), Color("6d6096")]
const IRON: Array[Color] = [Color("171724"), Color("353649"), Color("595b72"), Color("8f93a8")]
const RAG: Array[Color] = [Color("150e1a"), Color("2f1f30"), Color("4d3145"), Color("744f62")]
const MOSS: Array[Color] = [Color("0d1719"), Color("1f3434"), Color("38574f"), Color("638473")]
const WOLF: Array[Color] = [Color("0e0f1a"), Color("262a3d"), Color("434963"), Color("747c9a")]
const ASH: Array[Color] = [Color("201d2a"), Color("4b475a"), Color("787388"), Color("a7a2b2")]
const EMBER: Array[Color] = [Color("3d0a16"), Color("8c1a22"), Color("dd3a2c"), Color("ffa05a")]

## Albastı ve klonları. EYE renkleri başka yerde kullanılmaz; karanlıktaki göz katmanı onlardan ayrılır.
const VEIL: Array[Color] = [Color("080611"), Color("19122b"), Color("30254b"), Color("5f4f88")]
const GOWN: Array[Color] = [Color("140e22"), Color("2b2046"), Color("48376c"), Color("7963a0")]
const PALE: Array[Color] = [Color("3b3347"), Color("8b8196"), Color("c6bcc4"), Color("f2eae6")]
const EYE: Array[Color] = [Color("ff3324"), Color("ffb489")]
const GHOST_VEIL: Array[Color] = [Color("0a0d1d"), Color("171d38"), Color("2a3560"), Color("4d5f98")]
const GHOST_GOWN: Array[Color] = [Color("0d1124"), Color("1f2848"), Color("36446f"), Color("5d70a6")]
const GHOST_SKIN: Array[Color] = [Color("1a2140"), Color("3f4d7c"), Color("6575a8"), Color("95a6d2")]

## Orman ruhları: yaşlı kabuk, yosun ve kovuktan bakan göz.
const BARK: Array[Color] = [Color("100c10"), Color("2b2220"), Color("4b3c31"), Color("75604a")]
const FOREST: Array[Color] = [Color("0c1612"), Color("1d3323"), Color("365333"), Color("69834a")]
const WISP: Array[Color] = [Color("7d8f2e"), Color("d8e06a"), Color("fbffc4")]

## Yelbegen: pas rengi kalın deri, solgun göbek, kehribar göz. HIDE_FAR gövdenin gerisinde kalanlar.
const HIDE: Array[Color] = [Color("190d14"), Color("4a2329"), Color("7e4036"), Color("b96f4c")]
const HIDE_FAR: Array[Color] = [Color("140b13"), Color("361c26"), Color("5c3032"), Color("8a5140")]
const HIDE_DEAD: Array[Color] = [Color("121019"), Color("2b2530"), Color("463c45"), Color("655660")]
const BELLY: Array[Color] = [Color("3a241f"), Color("7d5a42"), Color("b08a62"), Color("d8b98a")]
const BRASS: Array[Color] = [Color("2c1c12"), Color("60431f"), Color("9a7130"), Color("d3a850")]
const AMBER: Array[Color] = [Color("a3541a"), Color("ffb02e"), Color("fff0a0")]

## Tepegöz'ün mağarasındakiler: gün görmemiş sarımtırak ten, çiğ et, kaynar yağ.
const SALLOW: Array[Color] = [Color("2a2218"), Color("6b5a3c"), Color("a4905f"), Color("d6c48e")]
const BLIND: Array[Color] = [Color("241f28"), Color("5a5058"), Color("8f8283"), Color("c9bcb2")]
const BROTH: Array[Color] = [Color("5a1f0a"), Color("b84a12"), Color("f08a24"), Color("ffd676")]

## Asena'nın gök rengi kürkü.
const SKY: Array[Color] = [Color("13233f"), Color("2f5482"), Color("6296c2"), Color("c4e6f5")]
