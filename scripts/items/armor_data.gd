class_name ArmorData
extends ItemData
## Tam zırh takımı: tek yuvaya kuşanılır, alp'in görünüşünü de değiştirir.

enum Weight { LIGHT, MEDIUM, HEAVY }

const WEIGHT_NAMES: Array[String] = ["Hafif", "Orta", "Ağır"]

@export_range(0.0, 0.9) var defense := 0.0 ## Gelen hasardan düşülen oran
@export var weight := Weight.LIGHT ## Takla hızını ve bedelini belirler (PlayerStats "Zırh" grubu)
@export_range(0.0, 0.9) var projectile_defense := 0.0 ## Ok ve fırlatılanlara karşı ayrıca düşülen oran
@export var rip_cost_scale := 1.0 ## Kut koparmanın Tin bedelinin çarpanı
@export_range(0.0, 1.0) var spell_cost_cut := 0.0 ## Büyülerin Tin bedelinden düşülen oran (Kam Elbisesi)
@export_range(0.0, 1.0) var spirit_drain_cut := 0.0 ## Ruh dışarıdayken Tin'in daha yavaş gitmesi, oran
## Silah kimliği → bu zırhla o silahı taşıyan alp çizimi. Silah listede yoksa silahın kendi çizimi kullanılır.
## Yalnızca yollar durur; çizimleri gerekince `AlpSheets` yükler.
@export var sheets: Dictionary[String, String] = {}
## Aynı liste, kut henüz bedendeyken (girişin başı). Silah burada yoksa `sheets` geçerlidir.
@export var bound_sheets: Dictionary[String, String] = {}


func save_flag() -> String:
	return GameManager.ARMOR + id


func sheet_for(weapon: WeaponData, is_kut_bound := false) -> String:
	if is_kut_bound and bound_sheets.has(weapon.id):
		return bound_sheets[weapon.id]
	return sheets.get(weapon.id, weapon.sheet)


## Çizimin kendisi; bellekte değilse o anda yüklenir (araçlar ve testler için).
func frames_for(weapon: WeaponData, is_kut_bound := false) -> SpriteFrames:
	return load(sheet_for(weapon, is_kut_bound))
