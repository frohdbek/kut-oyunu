extends "res://tools/sprites/alp.gd"
## Alp'in yeni görünüşü (docs/alp_tasarimi.md, A): uzun, ince, genç; belinde boy damgası olan yırtmaçlı uzun kaftan.
## Bu sayfa kut koptuktan sonrasıdır: ak ten, çözülmüş saç, parçalanmış kaftan. Öncesi: alp_uzun_once.gd.
## Kılıç ve kalkan eski alp'inkiyle aynı yerdedir: el, eski elin dünyadaki yerine uzanır, vuruş alanları değişmez.

const LONG_THIGH := 11.7
const LONG_SHIN := 11.3
const ARM_PART := 7.6
const TRUNK := 13.6
const LEG_SCALE := 1.2 ## Kalça yüksekliğinin eskisine oranı

const FRESH: Array[Color] = [Color("2a0a14"), Color("5a1620"), Color("8a2a2c"), Color("b4503e")] ## Boyası solmamış kaftan
const TORN: Array[Color] = [Color("1c0910"), Color("4a1520"), Color("742029"), Color("a03c37")] ## Karanlıkta da seçilen eski kızıl
const YOUNG: Array[Color] = [Color("4a2b28"), Color("965f46"), Color("cf9670"), Color("efc49a")] ## Kanı çekilmemiş ten
const LOOSE: Array[Color] = [Color("0d0b12"), Color("1f1a26"), Color("373142"), Color("4e475b")] ## Çözülmüş saç, soğuk ışıkta
const LINEN: Array[Color] = [Color("3a332e"), Color("7a6d5c"), Color("a99a80"), Color("d2c4a4")]
const HAIR_RIM := Color("646f91") ## Saçın üst kenarındaki ince ışık
const CLOTH_RIM := Color("c98a86") ## Omuzdaki ince ışık
const SHOULDER_LINE := 30.0 ## Kumaşın ışığı bundan aşağıya inmez, eteğin ucu parlamaz
const TAMGA := ["gg.gg", "g.g.g", "..g..", "..g.."] ## Boyun koçboynuzu damgası (balbal.gd tamga_lines)

## Baş on iki sütundur: h saç, l parlak saç, T ten, S/s gölge, r göz çevresi, E göz, W göz akı, B kaş.
const FACE := [
	"...hhhhh....", "..hhlhhlh...", ".hhlhhhhlh..", ".hhhhhhhhh..", ".hhhhTTTTh..", ".hhsBBTBBT..",
	".hhsWETWE...", ".hhsTTTTTT..", "..hsSTTTT...", "...sSTss....", "....sSSS....", "....sSs.....",
]
const TORN_FACE := [
	"...hh.hh....", "..hhlhhlhh..", ".hlhhhhhlhh.", ".hhlhhhhhhh.", "hhhhhThTThh.", "hhhsrrrrrh..",
	"hlhsrErrE...", "hhhsTrTTrT..", ".hhsSTTTT...", ".hhsSTss....", "hhh.sSSS....", ".h..sSs.....",
]
const EYES := 6 ## İki yüzde de gözlerin satırı

var is_torn := true


func animations() -> Dictionary:
	var result := super()
	for id: String in result:
		var is_strike := id.contains("_") and not id.begins_with("Cast") and id != "Block_move"
		for frame: Dictionary in result[id].frames:
			frame["strike"] = 1.0 if is_strike or id in ["Ride", "Block"] else 0.0
	result.Kopus = {fps = 8.0, loop = false, frames = _rift_fall() if is_torn else _rift_pull()}
	return result


# --- Kopuş -----------------------------------------------------------------
# `rift` yalnızca yüzü değiştirir: 1 kan çekilir, 2 gözlerden kan gelir. Yoksa yüz sayfanın kendi yüzüdür.

## Kopuştan önce: elini göğsüne atar, kut onu ayak uçlarına kaldırır, yüzünden kan çekilir.
func _rift_pull() -> Array:
	var clutch := pose({lean = 14.0, head = 16.0, hand = Vector2(4, 11), far_hand = Vector2(0, 3), blade = 140.0, no_shield = true, guard = true, rift = 0})
	var fight := pose({hip = Vector2(-1, -18.5), lean = -4.0, head = -8.0}, clutch)
	var lifted := pose({
		hip = Vector2(-2, -20.5), lean = -20.0, head = -26.0, near_foot = Vector2(-5, -1), far_foot = Vector2(2, -1), near_toe = 35.0, far_toe = 35.0,
		hand = Vector2(-8, 9), far_hand = Vector2(9, 6), blade = 165.0, sway = -2.0, rift = 1,
	}, clutch)
	var shaken := pose({hip = Vector2(-2, -21.0), lean = -23.0, hand = Vector2(-9, 8), far_hand = Vector2(10, 5)}, lifted)
	return [pose({no_shield = true, guard = true, rift = 0}), clutch, clutch, fight, clutch, fight, lifted, shaken, lifted, shaken, lifted, shaken]


## Kopuştan sonra: savrulur, kılıcına dayanıp çöker. Gözlerinden kan gelir; eliyle siler, kızıl yayılır ve kalır.
func _rift_fall() -> Array:
	var extra := {no_shield = true, guard = true, rift = 1}
	var burst := pose({
		hip = Vector2(-2, -20.5), lean = -22.0, head = -28.0, near_foot = Vector2(-6, -1), far_foot = Vector2(3, -1), near_toe = 35.0, far_toe = 35.0,
		hand = Vector2(-9, 8), far_hand = Vector2(10, 4), blade = 165.0, sway = 4.0,
	}.merged(extra))
	var knees: Dictionary = pose(extra, _kneel()[2])
	var gaze := pose({lean = 2.0, head = -8.0, far_hand = Vector2(7, 8), rift = 2}, knees) # Başını kaldırır, kan yanaklarında
	var touch := pose({lean = 6.0, head = 0.0, far_hand = Vector2(2.5, -5.5)}, gaze)
	var wiped := pose({far_hand = Vector2(7.0, -4.0)}, touch)
	wiped.erase("rift")
	var again := pose({far_hand = Vector2(2.0, -4.5)}, wiped)
	var looks := pose({lean = 8.0, head = 14.0, far_hand = Vector2(9, 1)}, wiped) # Eline bakar
	var rests: Dictionary = pose({no_shield = true, guard = true}, _kneel()[2])
	return [
		burst, pose({hip = Vector2(-2, -18.0), lean = -10.0, sway = 6.0}, burst), blend(burst, knees, 0.7), knees, knees, knees,
		gaze, gaze, gaze, gaze, gaze, gaze, gaze, touch, touch, touch, wiped, again, wiped, wiped, looks, looks, looks, looks, looks, rests, rests,
	]


# --- İskelet ---------------------------------------------------------------

# Pozu uzun bacaklı, dik gövdeye uydurur.
func _fit(raw: Dictionary) -> Dictionary:
	var is_seated: bool = raw.hip.y < -30.0
	var old := super.stance(raw)
	var top: Vector2 = old.hip + Vector2(0, -TORSO).rotated(deg_to_rad(old.lean))
	var hand := reach(top + Vector2(-2.5, 2), top + Vector2(-2.5, 2) + raw.hand, UPPER_ARM + FOREARM)
	var far := reach(top + Vector2(3, 2), top + Vector2(3, 2) + raw.far_hand, UPPER_ARM + FOREARM)
	var lean: float = raw.lean * (0.45 if absf(raw.lean) < 8.0 else 0.85)
	var changes := {lean = lean}
	if not is_seated:
		changes.hip = Vector2(raw.hip.x, raw.hip.y * LEG_SCALE)
	else:
		changes.near_foot = raw.near_foot + Vector2(0, 4.0)
		changes.far_foot = raw.far_foot + Vector2(0, 4.0)
	var p := pose(changes, raw)
	if raw.has("spin"):
		p.hip = raw.hip
		p.lean = raw.lean
		return p
	var lift := Vector2(0, -3.0 * (1.0 - raw.get("strike", 0.0)))
	if raw.get("flask", false): # Tulum daha yukarıdaki ağza varır
		hand += Vector2(-2.5, -3.5) * clampf(-raw.head / 22.0, 0.0, 1.0)
	p.hand = hand + lift - _joint_of(p, "near")
	p.far_hand = far + lift - _joint_of(p, "far")
	return p


func shoulder(p: Dictionary) -> Vector2:
	return p.hip + Vector2(0, -TRUNK).rotated(deg_to_rad(p.lean))


func knee(p: Dictionary, side: String) -> Vector2:
	return joint(hip_joint(p, side), ankle(p, side), LONG_THIGH, LONG_SHIN, 1.0)


func hip_joint(p: Dictionary, side: String) -> Vector2:
	return p.hip + Vector2(-1.2 if side == "near" else 1.2, 0)


func ankle(p: Dictionary, side: String) -> Vector2:
	var heel_lift := maxf(sin(deg_to_rad(p[side + "_toe"])), 0.0) * 4.0
	return reach(hip_joint(p, side), p[side + "_foot"] - Vector2(0, ANKLE + heel_lift), LONG_THIGH + LONG_SHIN)


func _joint_of(p: Dictionary, side: String) -> Vector2:
	return shoulder(p) + (Vector2(-2.6, 2.0) if side == "near" else Vector2(3.0, 2.0))


func draw(canvas: Canvas, raw: Dictionary) -> void:
	var p := _fit(raw)
	var guard: bool = p.get("guard", false)
	_hair_behind(canvas, p)
	if not guard:
		_far_arm(canvas, p)
	_front_flap(canvas, p)
	_leg(canvas, p, "far")
	_leg(canvas, p, "near")
	_back_flap(canvas, p)
	_trunk(canvas, p)
	_belt(canvas, p)
	_face(canvas, p)
	if is_torn:
		_front_lock(canvas, p)
	_near_arm(canvas, p)
	if guard:
		_far_arm(canvas, p)


func render(p: Dictionary) -> Image:
	var image := super(p)
	if is_torn:
		_rim(image)
	return image


## Karanlıkta silueti ayıran ince ışık: saçın ve omzun yalnızca yukarı bakan kenarı.
func _rim(image: Image) -> void:
	var source: Image = image.duplicate()
	for y in range(2, frame_size.y):
		for x in frame_size.x:
			if source.get_pixel(x, y - 1) != Palette.OUTLINE or source.get_pixel(x, y - 2).a > 0.0:
				continue
			var color := source.get_pixel(x, y)
			if LOOSE.any(color.is_equal_approx):
				image.set_pixel(x, y, HAIR_RIM)
			elif y < foot.y - SHOULDER_LINE and TORN.any(color.is_equal_approx):
				image.set_pixel(x, y, CLOTH_RIM)


func _skin(p: Dictionary) -> Array[Color]:
	return Palette.ASHEN if is_torn or p.get("rift", 0) > 0 else YOUNG


func _cloth() -> Array[Color]:
	return TORN if is_torn else FRESH


func _trim() -> Array[Color]:
	return Palette.DUST if is_torn else Palette.BRASS


# --- Saç -------------------------------------------------------------------

## Örgü: boncuk boncuk kalınlaşıp incelen tek kuyruk, ucunda kızıl boncuk.
func _braid(canvas: Canvas, p: Dictionary, root: Vector2, flow: Vector2, length: float, thick: float) -> void:
	var beads := int(length / (thick * 1.25))
	var chain := strand(root, flow, length, beads, p.sway * 0.1, 0.6, true)
	for i in beads:
		var middle := chain[i].lerp(chain[i + 1], 0.5)
		var size := lerpf(thick, thick * 0.62, i / float(beads))
		canvas.capsule(chain[i], chain[i + 1], size, size, Palette.HAIR)
		canvas.line(middle + Vector2(-size * 0.7, -size * 0.6), middle + Vector2(size * 0.6, size * 0.4), Palette.HAIR[3], true)
	_bead(canvas, chain[beads])
	canvas.dot(chain[beads] + Vector2(0, 1), Palette.HAIR[2])


## İki hâlde de aynı boncuk: alp'in aynı kişi olduğu buradan anlaşılır.
func _bead(canvas: Canvas, at: Vector2) -> void:
	for spot: Vector2 in [Vector2.ZERO, Vector2(0, -1), Vector2(-1, 0), Vector2(-1, -1)]:
		canvas.dot(at + spot, Palette.CRIMSON[3 if spot.x == 0.0 else 2])


func _nape(p: Dictionary) -> Vector2:
	return shoulder(p) + Vector2(-2.6, -5.5).rotated(deg_to_rad(p.lean * 0.5 + p.head))


func _hair_behind(canvas: Canvas, p: Dictionary) -> void:
	var nape := _nape(p)
	if not is_torn:
		var flow: float = clampf(p.sway, 0.0, 6.0)
		_braid(canvas, p, nape, Vector2(-0.22 - flow * 0.1, 0.97 - flow * 0.06), 22.0, 2.0)
		return
	var pull := clampf(p.sway, -1.0, 6.0)
	var bead := Vector2.ZERO
	for k in 5: # Uçları ayrı ayrı savrulan tutamlar
		var lock := strand(nape + Vector2(-0.5 - k * 0.5, k * 1.3 - 3.0), Vector2(-0.12 - k * 0.09 - pull * 0.13, 0.95 - pull * 0.09), 23.0 - k * 1.6, 5,
				p.get("flutter", 0.0) + k * 0.23, 1.2 + absf(p.sway) * 0.4, true)
		for part: Array in chain_capsules(lock, 1.9, 0.45):
			canvas.capsule(part[0], part[1], part[2], part[3], LOOSE)
		if k == 1:
			bead = lock[4]
	_bead(canvas, bead)


## Yüzün yanına düşen tutam.
func _front_lock(canvas: Canvas, p: Dictionary) -> void:
	var lock := strand(_nape(p) + Vector2(1.2, 0.2), Vector2(-0.05 - p.sway * 0.06, 1.0), 11.0, 4, p.get("flutter", 0.0), 1.2, true)
	for part: Array in chain_capsules(lock, 1.3, 0.4):
		canvas.capsule(part[0], part[1], part[2], part[3], LOOSE)


func _face(canvas: Canvas, p: Dictionary) -> void:
	var skin := _skin(p)
	var rift: int = p.get("rift", -1)
	var rows: Array = (TORN_FACE if is_torn else FACE).duplicate()
	if rift == 1 or rift == 2: # Kızıl henüz yayılmadı
		rows[EYES - 1] = rows[EYES - 1].replace("rrrrr", "BBTBB")
		rows[EYES] = rows[EYES].replace("rErrE", "TETTE").replace("WETWE", "TETTE")
		rows[EYES + 1] = rows[EYES + 1].replace("TrTTrT", "TTTTTT" if rift == 1 else "TrTTrT")
		if rift == 2:
			rows[EYES + 2] = rows[EYES + 2].replace("STTTT", "SrTTr")
	var hair := LOOSE if is_torn else Palette.HAIR
	var colors := {
		h = hair[1], l = hair[3], T = skin[3], S = skin[2], s = skin[1], B = hair[2], W = Palette.BONE[3],
		r = Palette.CRIMSON[2], E = Palette.EMBER[3] if is_torn or rift > 0 else Palette.OUTLINE,
	}
	var neck := shoulder(p) + Vector2(1.0, -1.2).rotated(deg_to_rad(p.lean))
	canvas.stamp(rows, colors, neck, Vector2(5.0, rows.size() - 1.0), p.lean * 0.35 + p.head)


# --- Giysi -----------------------------------------------------------------

## Dizden bol şalvar, dizin altında bağlanan koyu çizme: yırtmaçtan ikisi de seçilir.
func _leg(canvas: Canvas, p: Dictionary, side: String) -> void:
	var hip := hip_joint(p, side)
	var bend := knee(p, side)
	var foot := ankle(p, side)
	var cuff := bend.lerp(foot, 0.32)
	var trousers: Array[Color] = Palette.DUST if is_torn else Palette.WRAP
	canvas.merged([[hip, bend, 3.0, 2.9], [bend, cuff, 2.9, 2.5]], trousers, trousers[0])
	canvas.capsule(cuff, foot, 2.4, 1.9, Palette.COAL)
	canvas.line(cuff + Vector2(-2.4, 0.4), cuff + Vector2(2.4, -0.4), Palette.LEATHER[3] if is_torn else Palette.BRASS[2], true)
	for t: float in [0.35, 0.7]:
		var at := cuff.lerp(foot, t)
		canvas.line(at + Vector2(-2.2, 1), at + Vector2(2.2, -1), Palette.COAL[3], true)
	canvas.capsule(foot + Vector2(0, 0.6), toe(p, side, 3.8), 1.9, 1.4, Palette.COAL)


func _waist(p: Dictionary) -> Vector2:
	return p.hip + Vector2(0, -2)


## Ön kanat bacakların gerisinde kalır; önünden çıkan bacak yırtmacı açar.
func _front_flap(canvas: Canvas, p: Dictionary) -> void:
	var waist := _waist(p)
	var bend := knee(p, "far")
	var low: float = lerpf(bend.y, ankle(p, "far").y, 0.4)
	var front := maxf(bend.x, waist.x + 2.0) + 2.8
	if is_torn: # Dizin üstünden kopmuş
		low = bend.y - 1.0
		front -= 1.0
	var points := PackedVector2Array([waist + Vector2(-1.0, 0), waist + Vector2(3.8, 0), Vector2(front, lerpf(waist.y, low, 0.55))])
	var edge := PackedVector2Array()
	for i in 5:
		var t := i / 4.0
		edge.append(Vector2(lerpf(front + 0.6, waist.x - 1.0 - p.sway * 0.4, t) + _hem_wave(p, t) * t, low - ([0.0, 4.5, 0.0, 5.0, 1.0][i] if is_torn else t * 1.5)))
	points.append_array(edge)
	canvas.cloth(points, _cloth(), 1)
	if not is_torn:
		for i in 4:
			canvas.line(edge[i] + Vector2(0, -1), edge[i + 1] + Vector2(0, -1), _trim()[2], true)
		canvas.line(waist + Vector2(3.2, 0), Vector2(front - 0.6, lerpf(waist.y, low, 0.55)), _trim()[1], true)


## Arka kanat: kalçayı ve geride kalan bacağı örter, ucu arkadan savrulur. Öne atılan bacak önünden çıkar.
func _back_flap(canvas: Canvas, p: Dictionary) -> void:
	var waist := _waist(p)
	var bend := knee(p, "near")
	var foot := ankle(p, "near")
	var step := clampf(bend.x - waist.x, 0.0, 7.0)
	var low := lerpf(bend.y, foot.y, 0.5)
	var drag: float = p.sway * 1.1
	var middle := Vector2(minf(bend.x + 1.6 - step * 0.75, waist.x + 1.6), bend.y - 0.5)
	var front := Vector2(minf(lerpf(middle.x, foot.x, 0.4), middle.x) - step * 0.35, low)
	var back := Vector2(minf(lerpf(bend.x, foot.x, 0.5), waist.x - 2.4) - 3.0 - drag, low + 0.6 - maxf(drag, 0.0) * 0.4)
	var points := PackedVector2Array([waist + Vector2(-3.6, 0), waist + Vector2(1.8, 0), middle])
	var edge := PackedVector2Array()
	for i in 7:
		var t := i / 6.0
		var at := front.lerp(back, t) + Vector2(_hem_wave(p, t * 1.2) * t, 0)
		if is_torn:
			at.y -= [0.0, 4.0, -0.5, 5.0, 1.0, 4.5, 2.5][i]
		edge.append(at)
	points.append_array(edge)
	points.append(Vector2(lerpf(waist.x - 4.2, back.x, 0.55), bend.y - 1.0))
	canvas.cloth(points, _cloth(), 2)
	if not is_torn:
		for i in 6:
			canvas.line(edge[i] + Vector2(0, -1), edge[i + 1] + Vector2(0, -1), _trim()[2], true)
		canvas.line(waist + Vector2(1.4, 1), middle + Vector2(-0.8, 0), _trim()[2], true)
		canvas.line(middle + Vector2(-0.8, 0), front + Vector2(-0.4, -1), _trim()[2], true)


func _trunk(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var waist := _waist(p)
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	canvas.cloth(PackedVector2Array([ # Geniş omuz, dar bel
		top - across * 5.8 + Vector2(0, 1.4), top - across * 2.4 + Vector2(0, -0.8), top + across * 3.0 + Vector2(0, -0.8), top + across * 6.0 + Vector2(0, 1.8),
		top.lerp(waist, 0.5) + across * 5.2, waist + Vector2(3.2, 0.5), waist + Vector2(-3.0, 0.5), top.lerp(waist, 0.5) - across * 4.6,
	]), _cloth())
	if is_torn: # Açılmış yaka, göğüste sargı
		canvas.cloth(PackedVector2Array([top + across * 0.4 + Vector2(0, 0.6), top + across * 4.8 + Vector2(0, 1.6), top.lerp(waist, 0.6) + across * 4.0, waist + Vector2(1.4, -2.4)]), _skin(p))
		for t: float in [0.42, 0.58, 0.72]:
			var at := top.lerp(waist, t)
			canvas.line(at + Vector2(0.5, 1), at + Vector2(5, -0.6), Palette.WRAP[2], true)
		canvas.line(top + Vector2(1.6, 2.4), top + Vector2(3.6, 5.4), Palette.CRIMSON[2], true)
	# Devrik yaka: iki geniş kanat
	var wing := Palette.LEATHER if is_torn else LINEN
	canvas.cloth(PackedVector2Array([top + across * 0.6 + Vector2(0, -0.6), top - across * 3.4 + Vector2(0, 0.6), top - across * 1.2 + Vector2(0, 5.6), top + across * 1.8 + Vector2(0, 3.0)]), wing)
	if not is_torn:
		canvas.cloth(PackedVector2Array([top + across * 2.0 + Vector2(0, -0.6), top + across * 5.0 + Vector2(0, 1.2), top + across * 4.4 + Vector2(0, 5.2), top + across * 2.4 + Vector2(0, 3.0)]), wing)
		canvas.line(top + across * 2.1 + Vector2(0, 3), waist + Vector2(1.8, 0), _trim()[2], true)


## Belini sıkan geniş kayış: tokaları, sarkan uçları ve boyun damgası.
func _belt(canvas: Canvas, p: Dictionary) -> void:
	var waist := _waist(p)
	var metal: Color = Palette.IRON[2] if is_torn else Palette.GOLD[2]
	for row in 4:
		canvas.line(waist + Vector2(-3.8, row - 1.5), waist + Vector2(3.9, row - 1.5), Palette.LEATHER[[3, 2, 1, 0][row]])
	for i in 4:
		if not is_torn or i != 1:
			canvas.dot(waist + Vector2(-3.4 + i * 1.9, -0.5), metal, true)
	for i in 2 if is_torn else 3:
		var from := waist + Vector2([-3.6, 2.6, 3.8][i], 2)
		var to := from + Vector2(-0.6 - p.sway * 0.35, 6.0 - i)
		canvas.line(from, to, Palette.LEATHER[3])
		canvas.dot(to, metal)
	_tamga(canvas, waist + Vector2(-0.8, 0.5))


## Boyun damgası: kemerin önündeki levha. Kut kopunca levha paslanır, damga seçilmez olur.
func _tamga(canvas: Canvas, at: Vector2) -> void:
	var plate: Color = Palette.LEATHER[1] if is_torn else Palette.LEATHER[0]
	for y in range(-2, 4):
		canvas.line(at + Vector2(-3, y), at + Vector2(3, y), plate)
	var ink: Color = Palette.IRON[2] if is_torn else Palette.GOLD[3]
	for y in TAMGA.size():
		for x in 5:
			if TAMGA[y][x] == "g" and not (is_torn and (y == 2 or x == 4)):
				canvas.dot(at + Vector2(x - 2, y - 1), ink)


func _near_arm(canvas: Canvas, p: Dictionary) -> void:
	var start := _joint_of(p, "near")
	var hand := reach(start, start + p.hand, ARM_PART * 2.0)
	if p.get("stick", false):
		_stick(canvas, hand, p.blade, p.get("fire", false))
	elif p.get("flask", false):
		_flask(canvas, hand, p.blade)
	elif not p.get("no_blade", false):
		_blade(canvas, hand, p.blade)
	_arm(canvas, p, start, hand, is_torn)


func _far_arm(canvas: Canvas, p: Dictionary) -> void:
	var start := _joint_of(p, "far")
	var hand := reach(start, start + p.far_hand, ARM_PART * 2.0)
	_arm(canvas, p, start, hand, false)
	if p.get("drum", false):
		_drum(canvas, hand)
	elif not p.get("no_shield", false):
		_shield(canvas, hand, p.get("shield_width", 3.6))


## Dar kol, dönük keten yen; kopunca öndeki kolun yeni sargı olmuştur.
func _arm(canvas: Canvas, p: Dictionary, start: Vector2, hand: Vector2, is_bound: bool) -> void:
	var elbow := joint(start, hand, ARM_PART, ARM_PART, -1.0)
	canvas.capsule(start, elbow, 2.9, 2.2, _cloth())
	canvas.capsule(elbow, hand, 2.2, 1.9, Palette.WRAP if is_bound else _cloth())
	if is_bound:
		for t: float in [0.3, 0.6]:
			var at := elbow.lerp(hand, t)
			canvas.line(at + Vector2(-1.4, -1.4), at + Vector2(1.4, 1.4), Palette.WRAP[1], true)
	else:
		canvas.capsule(elbow.lerp(hand, 0.72), hand, 2.2, 2.1, Palette.DUST if is_torn else LINEN)
	canvas.capsule(hand, hand, 1.8, 1.8, _skin(p))
