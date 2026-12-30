extends "res://tools/sprites/albasti.gd"
## Boss Albastı: iskeleti albasti.gd, boyu onun 1,3 katı (OT-206). Şekiller büyük çizilir, piksel büyütülmez;
## yüzü bu boy için yeniden çizilmiştir. Gölge klonu, ocak iyesi ve Sarı Albastı eski iskeletten türer.

const FACE_BIG := [
	".....hhhhhhhhh........",
	"...hhHHHHHHHHHhhh.....",
	"..hHHHHHIIHHHHHHHh....",
	".hHHHHIIHHHHHHHHHHh...",
	".hHHoOoOoOoOoOoOoOoh..",
	"hHHHcgcGcgcGcgcGcgcGh.",
	"hHHHhfcFFcFFFcFFcFFch.",
	"hHHHhffFcFFcFFFcFFWc..",
	"hHHHhfFFFFFFFFFFFFWWh.",
	"hHIHhfFFFFFFFFFFFFFWW.",
	"hHIHhfkkFFFFFFFFFkkFW.",
	"hHIHhfkkkkFFFFFkkkkFW.",
	"hHIHhkkkkkkFFFkkkkkkW.",
	"hHHHhkkkrRkkFkkrRkkkW.",
	"hHHHhfkkrrkkFkkrrkkFW.",
	"hHHHhffkkkkFFFFkkkkFW.",
	"hHHHhhfFFrFFFFFFrFFFW.",
	".hHHHhffFrFFfkFFFFFWW.",
	".hHHHhffFrFFFkkFFFFWW.",
	".hHHHhffFFFFFFFFFFFW..",
	".hHHHhfkkkkkkkkkkkkk..",
	"..hHHhffktktktktktkW..",
	"..hhHHhffFkkkkkkkFFW..",
	"...hHHhhffFFFFFFFFF...",
	"...hhHHHhfffFFFFFF....",
	"....hHHHh..ffFFF......",
]
const SCREAM_BIG := [
	".....hhhhhhhhh........",
	"...hhHHHHHHHHHhhh.....",
	"..hHHHHHIIHHHHHHHh....",
	".hHHHHIIHHHHHHHHHHh...",
	".hHHoOoOoOoOoOoOoOoh..",
	"hHHHcgcGcgcGcgcGcgcGh.",
	"hHHHhfcFFcFFFcFFcFFch.",
	"hHHHhffFcFFcFFFcFFWc..",
	"hHIHhfkFFFFFFFFFFFkWh.",
	"hHIHhfkkkFFFFFFFkkkFW.",
	"hHIHhkkkkkkFFFkkkkkkW.",
	"hHIHhkkrRRkFFFkrRRkkW.",
	"hHHHhkkrrRkFFFkrrRkkW.",
	"hHHHhfkkkkFFFFFkkkkFW.",
	"hHHHhhfFrFFFFFFFrFFFW.",
	"hHHHhffFrFFfkkFFFFFWW.",
	".hHHHhfkkkkkkkkkkkkkW.",
	".hHHHhfktktktktktktkW.",
	".hHHHhfkktkdddddktkk..",
	".hHHHhfkkddddddddkkk..",
	".hhHHhhkkddDDDDddkk...",
	"..hHHHhkkddDDDDddkk...",
	"..hhHHhfkkddddddkk....",
	"..hhHHhfktktktktkk....",
	"...hHHhhfkkkkkkkF.....",
	"...hhHHhhffFFFFFF.....",
	"....hHHHhfffFFFF......",
	"....hhHHh..fFFF.......",
]


func _init() -> void:
	super()
	zoom = 1.3
	frame_size = Vector2i(240, 220)
	foot = Vector2(120, 182)
	face_rows = FACE_BIG
	scream_rows = SCREAM_BIG
	face_anchor = Vector2(9, 23)
