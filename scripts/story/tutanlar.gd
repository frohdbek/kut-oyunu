class_name Tutanlar
extends RefCounted
## Alp'i tutanlar (OT-183 – OT-187, docs/hikaye_son.md): her ölümde ataları onu geri çeker, her on ölümde biri susar.
## Hepsi susunca alp dirilmez: dördüncü son. Sayı oyuna yazılmaz; ölüm ekranındaki ışıklar, yaralar ve sözler anlatır.

const STEP := 10 ## Bir atanın susması için ölüm sayısı; geri dönüşte sayacın geri çekildiği pay
const LAST := 5 ## Uyarının açıldığı son ölümler
const ENDING := &"birakilan" ## Dördüncü sonun adı (SonSahnesi, UI.endings_seen)
const SILENT := &"sustu"
const FADING := &"son"
const RELEASED := &"birakti"

## Ölüm ekranında, susan atanın ardından
const SILENT_LINES: Array[String] = [
	"Seni tutan seslerden biri sustu.",
	"Bir ses daha sustu. Dönüşün uzadı.",
	"Bir ses daha sustu. Ötekiler yorgun.",
	"Bir ses daha sustu. Duyduğun, az kaldı.",
	"Seslerin çoğu sustu.",
]
const LAST_SILENT := "Tek bir ses kaldı."
const FADING_LINE := "Seni tutan son ses de yoruluyor. Düşmeye devam edersen bırakacak."
const FINAL_LINE := "Bir daha düşersen tutan kalmayacak."
const RELEASED_LINE := "Tutan kalmadı."

## Asena'nın bir sonraki belirişinde söylediği; sıra kalan ışığa göre, sondan başa
const ASENA_LAST := "Geride tek bir ata kaldı. O da bırakırsa ben yetmem, alp."
const ASENA_FADING := "Elleri titriyor. Düşme artık. Ağaca yakın yürü."
const ASENA_LINES: Array[String] = [
	"Bu kez seni çeken el bir eksikti.",
	"Saçına ak düşmüş. Her dönüş onlardan bir şey alıyor.",
	"Atalarını dinliyorum. Az ses var.",
	"Seni getiren iz soğuyor.",
	"Çoğu sustu. Bekleyenler yorgun.",
]


static func limit() -> int:
	return maxi(GameManager.rules().deaths, GameManager.death_floor)


static func left() -> int:
	return limit() - GameManager.deaths


## Ölüm ekranındaki ışıklar: bütün atalar ve hâlâ tutanlar.
static func total() -> int:
	return ceili(limit() / float(STEP))


static func holding() -> int:
	return clampi(ceili(left() / float(STEP)), 0, total())


## Bir ölüm sayar; ne olduğunu söyler. Girişte sayılmaz: orada alp'i tutmak daha yeni başlar.
static func count() -> StringName:
	if GameManager.is_in_giris():
		return &""
	GameManager.deaths += 1
	if left() <= 0:
		return RELEASED
	if left() <= LAST:
		GameManager.asena_word = ASENA_FADING
		return FADING
	if GameManager.deaths % STEP != 0:
		return &""
	GameManager.asena_word = ASENA_LAST if holding() == 1 else ASENA_LINES[mini(stage() - 1, ASENA_LINES.size() - 1)]
	return SILENT


static func line(word: StringName) -> String:
	match word:
		SILENT:
			return LAST_SILENT if holding() == 1 else SILENT_LINES[clampi(stage() - 1, 0, SILENT_LINES.size() - 1)]
		FADING:
			return FINAL_LINE if left() == 1 else FADING_LINE
		RELEASED:
			return RELEASED_LINE
	return ""


static func stage() -> int:
	return GameManager.deaths / STEP


## Alp'in yaraları, 0–1. Yalnızca görüntüdür. Son ışık kalınca en ağır hâlindedir.
static func scar() -> float:
	return clampf(maxf(stage() / maxf(total() - 1.0, 1.0), GameManager.scar_floor), 0.0, 1.0)


## Zorluk düşen sınırla değişirse o an ya da ilk ölümde son açılmaz: uyarılı ölümler yeniden tanınır.
static func on_difficulty_changed() -> void:
	if left() <= 0:
		GameManager.death_floor = GameManager.deaths + LAST


## Dördüncü sonun bedeli. Son başlamadan ödenir ve kaydedilir ki yarıda kapanan oyun da ağaçtan sürsün.
static func pay() -> void:
	GameManager.deaths = maxi(limit() - STEP, 0)
	GameManager.scar_floor = 1.0
	GameManager.asena_word = ASENA_LAST
	GameManager.lose_kut()
