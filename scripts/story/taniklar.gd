class_name Taniklar
extends RefCounted
## Kam sonunun tanıkları (docs/hikaye_son.md, Bölüm 6): beş tanık ve kamlık andı. Oyun bunları listelemez;
## ölü kam eksiği sezdirir, hanın zinciri eksiği kızıl düğümle gösterir. Bayraklar kayıttadır.

const OATH := "olu_kam:and" ## Kamlık andı içildi
const FIRST_MEETING := "olu_kam:1"
const SECOND_MEETING := "olu_kam:2"
const SECRET := "olu_kam:sir" ## "Biz gitmedik" sözü duyuldu, and bekliyor

## flags: hepsi gerekir. early: bunlar tamsa ölü kam susar (Tamu'daki parçayı henüz bilemez).
## kam: Yer Ucu'ndaki ölü kamın sözü. han: ruh zincirdeki kızıl düğüme dokununca hanın kaçışı.
const LIST: Array[Dictionary] = [
	{id = &"kayin", flags = ["oba:kesik_kayin"], early = ["oba:kesik_kayin"],
		kam = "Kesileni görmeden kesene gidiyorsun.",
		han = "Obanın kayınını sorma bana."},
	{id = &"yazit", flags = ["yazi:han_yazit"], early = ["yazi:han_yazit"],
		kam = "Han kendini taşa yazdırdı. Okumadın.",
		han = "Yazıtımı okuyan oldu mu? Olmasın."},
	{id = &"tamga", flags = ["esya:kirik_tamga"], early = ["esya:kirik_tamga"],
		kam = "Göçenler ocakta bir şey bıraktı. Senindi.",
		han = "Göçenler unuttu beni. Ocakları soğumuştur."},
	{id = &"kirik_yazit", flags = ["esya:balbal_tasi", "tamu:balbal_yarisi"], early = ["esya:balbal_tasi"],
		kam = "İlk öldürdüğü beyin yanında bir taş gömülü. Duvar kalın değil.",
		han = "O taşı ikiye böldürdüm. Biri beyin yanında, biri adakların."},
	{id = &"boy_taslari", flags = ["tamu:boy_taslari"], early = [],
		kam = "",
		han = "Adakların odasında son taşlara bakma."},
	{id = &"and", flags = [OATH], early = [],
		kam = "",
		han = "Seni kim çağırdı? Davulun sahibine sormadın mı?"},
]


static func is_found(index: int) -> bool:
	return _has_all(LIST[index].flags)


static func is_complete() -> bool:
	return range(LIST.size()).all(is_found)


## Ölü kamın sezdireceği eksikler, sırayla.
static func missing_hints() -> PackedStringArray:
	var hints := PackedStringArray()
	for witness in LIST:
		if not _has_all(witness.early):
			hints.append(witness.kam)
	return hints


static func _has_all(flags: Array) -> bool:
	return flags.all(func(flag: String) -> bool: return GameManager.has_flag(flag))
