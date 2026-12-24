class_name SonSahnesi
extends Node2D
## Seçilen sonun kapanışı. Kayda dokunmaz: kayıt seçimden önceki anda, kökün dibinde durur.

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const LINES := {
	&"alp": "Borç gömülmez. Bekler.",
	&"kam": "Ben ödedim. Kalan sizindir.",
	&"han": "Bana verileni aldım.",
}

static var ending := &"alp" ## Kökün dibi seçimden sonra yazar

@onready var line_label: Label = %Line


func _ready() -> void:
	AudioManager.stop_music()
	UI.mark_ending(ending)
	line_label.text = LINES[ending]
	await get_tree().create_timer(5.0).timeout
	ScreenFade.change_scene(MAIN_MENU)
