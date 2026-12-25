extends "res://tools/sprites/alp.gd"
## TASLAK: alp'in yeni görünüşü için üç tasarım. Oyunda kullanılmaz, build_sprites.gd listesinde yoktur; seçim bekliyor.
## design: "a" uzun kaftan ve tek kalın örgü, "b" çan etekli kaftan ve tepe topuzu, "c" eteği şalvara sokulmuş akıncı ve iki ince örgü.
## is_torn: kut koptuktan sonra. Kılıç ve kalkan şimdiki alp'inkiyle aynı yerdedir: el, eski elin dünyadaki yerine uzanır.

const LONG_THIGH := 11.7
const LONG_SHIN := 11.3
const ARM_PART := 7.6
const TRUNK := 13.6
const LEG_SCALE := 1.2 ## Kalça yüksekliğinin eskisine oranı

const FRESH: Array[Color] = [Color("2a0a14"), Color("5a1620"), Color("8a2a2c"), Color("b4503e")] ## Boyası solmamış kaftan
const YOUNG: Array[Color] = [Color("4a2b28"), Color("965f46"), Color("cf9670"), Color("efc49a")] ## Kanı çekilmemiş ten
const LINEN: Array[Color] = [Color("3a332e"), Color("7a6d5c"), Color("a99a80"), Color("d2c4a4")]
const TAMGA := ["gg.gg", "g.g.g", "..g..", "..g.."] ## Boyun koçboynuzu damgası (balbal.gd tamga_lines), kemer levhasının boyunda

## Baş on iki sütundur: h saç, l parlak saç, T ten, S/s gölge, r göz çevresi, E göz, W göz akı, B kaş, w alın bağı.
const FACES := {
	"a": [
		"...hhhhh....", "..hhlhhlh...", ".hhlhhhhlh..", ".hhhhhhhhh..", ".hhhhTTTTh..", ".hhsBBTBBT..",
		".hhsWETWE...", ".hhsTTTTTT..", "..hsSTTTT...", "...sSTss....", "....sSSS....", "....sSs.....",
	],
	"a_torn": [
		"...hh.hh....", "..hhlhhlhh..", ".hlhhhhhlhh.", ".hhlhhhhhhh.", "hhhhhThTThh.", "hhhsrrrrrh..",
		"hlhsrErrE...", "hhhsTrTTrT..", ".hhsSTTTT...", ".hhsSTss....", "hhh.sSSS....", ".h..sSs.....",
	],
	"b": [
		"..hhh.......", ".hhlhh......", ".hlhhh......", "..gghhhh....", "..hhlhhlh...", "..hlhhhhhh..",
		"..hhhTTTTT..", "..hsBBTBBT..", "..hsWETWE...", "..hsTTTTTT..", "...sSTTTT...", "...sSTss....",
		"....sSSS....", "....sSs.....",
	],
	"b_torn": [
		"....hhh.....", "..hhlhhhh...", ".hhlhhhlhh..", "hhhhhhhhhh..", ".hhhThTThh..", ".hhsrrrrrr..",
		".hhsrErrE...", "..hsTrTTrT..", "..hsSTTTT...", "...sSTss....", "....sSSS....", "....sSs.....",
	],
	"c": [
		"...hhhhh....", "..hhlhhlh...", ".hhlhhhhhh..", ".hhhhhhhhh..", ".wwwwwwwww..", ".hhsBBTBBT..",
		".hhsWETWE...", ".hhsTTTTTT..", "..hsSTTTT...", "...sSTss....", "....sSSS....", "....sSs.....",
	],
	"c_torn": [
		"...hh.hh....", "..hhlhhlhh..", ".hhlhhhhhhh.", ".hhhhhhhlhh.", ".hhhTTThThh.", ".hhsrrrrrhh.",
		".hhsrErrE.h.", "hhhsTrTTrTh.", ".hhsSTTTT...", ".h.sSTss....", "h...sSSS....", "....sSs.....",
	],
}

var design := "a"
var is_torn := false
var rift := 0 ## Kopuş anı, yalnızca yüz: 1 kan çekilir, 2 gözlerden kan gelir, 3 eliyle siler ve kızıl yayılır


func animations() -> Dictionary:
	var result := super()
	for id: String in result:
		var is_strike := id.contains("_") and not id.begins_with("Cast") and id != "Block_move"
		for frame: Dictionary in result[id].frames:
			frame["strike"] = 1.0 if is_strike or id in ["Ride", "Block"] else 0.0
	return result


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
	return shoulder(p) + (Vector2(-1.8, 2.0) if side == "near" else Vector2(2.2, 2.0))


func draw(canvas: Canvas, raw: Dictionary) -> void:
	var p := _fit(raw)
	var guard: bool = p.get("guard", false)
	_hair_behind(canvas, p)
	if not guard:
		_far_arm(canvas, p)
	if design == "a":
		_panel(canvas, p, "far")
	_leg(canvas, p, "far")
	if design == "a":
		_leg(canvas, p, "near")
		_panel(canvas, p, "near")
	else:
		_leg(canvas, p, "near")
	if design == "b":
		_bell(canvas, p)
	elif design == "c" and is_torn:
		_loose_tail(canvas, p)
	_trunk(canvas, p)
	_belt(canvas, p)
	_face(canvas, p)
	_hair_front(canvas, p)
	_near_arm(canvas, p)
	if guard:
		_far_arm(canvas, p)


func _skin() -> Array[Color]:
	return ASHEN_SKIN if is_torn or rift > 0 else YOUNG


const ASHEN_SKIN: Array[Color] = Palette.ASHEN


func _cloth() -> Array[Color]:
	return Palette.WINE if is_torn else FRESH


func _trim() -> Array[Color]:
	return Palette.DUST if is_torn else Palette.BRASS


# --- Saç -------------------------------------------------------------------

## Örgü: boncuk boncuk kalınlaşıp incelen, ucu bağlı tek kuyruk.
func _braid(canvas: Canvas, p: Dictionary, root: Vector2, flow: Vector2, length: float, thick: float) -> void:
	var beads := int(length / (thick * 1.25))
	var chain := strand(root, flow, length, beads, p.sway * 0.1, 0.6, true)
	for i in beads:
		var middle := chain[i].lerp(chain[i + 1], 0.5)
		var size := lerpf(thick, thick * 0.62, i / float(beads))
		canvas.capsule(chain[i], chain[i + 1], size, size, Palette.HAIR)
		canvas.line(middle + Vector2(-size * 0.7, -size * 0.6), middle + Vector2(size * 0.6, size * 0.4), Palette.HAIR[3], true)
	canvas.dot(chain[beads], Palette.CRIMSON[3])
	canvas.dot(chain[beads] + Vector2(0, -1), Palette.CRIMSON[3])
	canvas.dot(chain[beads] + Vector2(0, 1), Palette.HAIR[2])


## Çözülmüş tutamlar: uçları ayrı ayrı savrulur.
func _locks(canvas: Canvas, p: Dictionary, root: Vector2, count: int, length: float, spread: float, thick: float) -> void:
	var flow := clampf(p.sway, -1.0, 6.0)
	for k in count:
		var lock := strand(root + Vector2(-k * 0.5, k * 1.3), Vector2(-0.12 - k * spread - flow * 0.13, 0.95 - flow * 0.09), length - k * 1.6, 5, p.get("flutter", 0.0) + k * 0.23, 1.2 + absf(p.sway) * 0.4, true)
		for part: Array in chain_capsules(lock, thick, 0.45):
			canvas.capsule(part[0], part[1], part[2], part[3], Palette.HAIR)


func _nape(p: Dictionary) -> Vector2:
	return shoulder(p) + Vector2(-2.6, -5.5).rotated(deg_to_rad(p.lean * 0.5 + p.head))


func _hair_behind(canvas: Canvas, p: Dictionary) -> void:
	var nape := _nape(p)
	var flow: float = clampf(p.sway, 0.0, 6.0)
	match design:
		"a":
			if is_torn:
				_locks(canvas, p, nape + Vector2(-0.5, -3), 5, 23.0, 0.09, 1.9)
			else:
				_braid(canvas, p, nape, Vector2(-0.22 - flow * 0.1, 0.97 - flow * 0.06), 22.0, 2.0)
		"b":
			if is_torn: # Topuz çözülmüş, bağı hâlâ tepede: at kuyruğu gibi savrulur
				_locks(canvas, p, nape + Vector2(-1.2, -6), 4, 17.0, 0.12, 1.7)
		"c":
			if is_torn:
				_locks(canvas, p, nape + Vector2(0, -2), 4, 18.0, 0.16, 1.6)
			else:
				_braid(canvas, p, nape + Vector2(0, 1), Vector2(-0.3 - flow * 0.12, 0.95 - flow * 0.07), 17.0, 1.35)
				_ribbon(canvas, p, nape + Vector2(-1.4, -2.6), 9.0, Palette.CRIMSON)


## Alın bağının ve kuşağın uçları.
func _ribbon(canvas: Canvas, p: Dictionary, root: Vector2, length: float, ramp: Array[Color]) -> void:
	for k in 2:
		var chain := strand(root, Vector2(-0.28 - k * 0.16 - clampf(p.sway, 0.0, 5.0) * 0.14, 0.9 - clampf(p.sway, 0.0, 5.0) * 0.1), length - k * 2.0, 4, p.get("flutter", 0.0) + k * 0.3, 1.5, true)
		for i in 4:
			canvas.line(chain[i], chain[i + 1], ramp[3 - k])
			canvas.line(chain[i] + Vector2(0, 1), chain[i + 1] + Vector2(0, 1), ramp[2 - k])


func _hair_front(canvas: Canvas, p: Dictionary) -> void:
	var at := _nape(p) + (Vector2(1.0, 4.4) if design == "c" else Vector2(2.4, 1.2))
	if design == "c":
		if is_torn: # Öndeki örgünün yarısı duruyor
			_braid_end(canvas, p, at)
		else:
			_braid(canvas, p, at, Vector2(0.06 - p.sway * 0.05, 1.0), 12.0, 1.35)
	elif design == "a" and is_torn:
		var lock := strand(at + Vector2(-1.2, -1), Vector2(-0.05 - p.sway * 0.06, 1.0), 11.0, 4, p.get("flutter", 0.0), 1.2, true)
		for part: Array in chain_capsules(lock, 1.3, 0.4):
			canvas.capsule(part[0], part[1], part[2], part[3], Palette.HAIR)


func _braid_end(canvas: Canvas, p: Dictionary, at: Vector2) -> void:
	var flow := Vector2(-0.05 - p.sway * 0.06, 1.0)
	for i in 3:
		canvas.capsule(at + flow * i * 2.0, at + flow * (i * 2.0 + 1.6), 1.3, 1.3, Palette.HAIR)
		canvas.dot(at + flow * (i * 2.0 + 0.8), Palette.HAIR[3], true)
	for k in 3:
		canvas.line(at + flow * 5.6, at + flow * 5.6 + Vector2(-2.6 + k * 1.8 - p.sway * 0.4, 6.0 - k), Palette.HAIR[1 + k % 2])


func _face(canvas: Canvas, p: Dictionary) -> void:
	var skin := _skin()
	var rows: Array = FACES[design + ("_torn" if is_torn else "")].duplicate()
	if rift > 0:
		var eyes := rows.size() - 6
		rows[eyes] = rows[eyes].replace("WETWE", "rErrE" if rift == 3 else "TETTE")
		if rift == 3:
			rows[eyes - 1] = rows[eyes - 1].replace("BBTBBT", "rrrrrr")
		if rift > 1:
			rows[eyes + 1] = rows[eyes + 1].replace("TTTTTT", "TrTTrT")
			rows[eyes + 2] = rows[eyes + 2].replace("STTTT", "SrTTr")
	var colors := {
		h = Palette.HAIR[1], l = Palette.HAIR[3], T = skin[3], S = skin[2], s = skin[1], B = Palette.HAIR[2], W = Palette.BONE[3],
		r = Palette.CRIMSON[2], E = Palette.EMBER[3] if is_torn or rift > 0 else Palette.OUTLINE,
		w = Palette.CRIMSON[2], g = Palette.GOLD[2],
	}
	var neck := shoulder(p) + Vector2(1.0, -1.2).rotated(deg_to_rad(p.lean))
	canvas.stamp(rows, colors, neck, Vector2(5.0, rows.size() - 1.0), p.lean * 0.35 + p.head)


# --- Giysi -----------------------------------------------------------------

func _leg(canvas: Canvas, p: Dictionary, side: String) -> void:
	var hip := hip_joint(p, side)
	var bend := knee(p, side)
	var foot := ankle(p, side)
	var tip := toe(p, side, 3.8)
	match design:
		"c": # Geniş şalvar, dizin altında büzülür; koncu kısa edik
			var gather := bend.lerp(foot, 0.5)
			var wide: Array[Color] = Palette.DUST if is_torn else Palette.LEATHER
			canvas.merged([[hip, bend, 3.6, 4.2], [bend, gather, 4.2, 2.6]], wide, wide[0])
			canvas.line(hip.lerp(bend, 0.4) + Vector2(1, 0), gather + Vector2(0.5, -1), wide[1], true)
			if is_torn and side == "near":
				for i in 3:
					canvas.line(bend + Vector2(0.4, i - 1), bend + Vector2(3.0, i - 1.4), [wide[0], _skin()[1], _skin()[2]][i], true)
			canvas.capsule(gather, foot, 2.3, 1.9, Palette.COAL)
			canvas.line(gather + Vector2(-2.4, 0), gather + Vector2(2.4, 0), _trim()[2], true)
		"b": # Dize kadar tam çizme, koncunun ağzı önde yüksek
			canvas.capsule(hip, bend, 3.0, 2.4, Palette.DUST)
			canvas.capsule(bend + (bend - foot).normalized() * 1.5, foot, 2.8, 1.9, Palette.COAL)
			canvas.line(bend + Vector2(-2.6, 0.6), bend + Vector2(2.8, -1.6), Palette.PELT[2], true)
			canvas.line(foot + Vector2(-2, -1.6), foot + Vector2(2, -1.6), Palette.PELT[2], true)
		_: # Keçe çizme, çapraz bağlı
			canvas.capsule(hip, bend, 2.9, 2.3, Palette.COAL)
			canvas.capsule(bend, foot, 2.4, 1.9, Palette.WRAP if not is_torn else Palette.DUST)
			for t: float in [0.35, 0.65]:
				var at := bend.lerp(foot, t)
				canvas.line(at + Vector2(-2.2, 1), at + Vector2(2.2, -1), Palette.LEATHER[1], true)
	canvas.capsule(foot + Vector2(0, 0.6), tip, 1.9, 1.4, Palette.COAL)


func _waist(p: Dictionary) -> Vector2:
	return p.hip + Vector2(0, -2)


## A: önden ve yandan yırtmaçlı uzun kaftanın bir kanadı. Kendi bacağıyla açılır, ucu geride kalır.
func _panel(canvas: Canvas, p: Dictionary, side: String) -> void:
	var waist := _waist(p)
	var bend := knee(p, side)
	var foot := ankle(p, side)
	var low := bend.lerp(foot, 0.62)
	var drag: float = p.sway * 1.1
	var is_near := side == "near"
	var front := low + Vector2(2.8, 0)
	var back := Vector2(minf(low.x, waist.x - 2.0) - 3.6 - drag, low.y + 0.6 - maxf(drag, 0.0) * 0.4)
	if is_torn and not is_near: # Öndeki kanat dizin üstünden kopmuş
		front = bend + Vector2(2.6, 0)
		back = Vector2(back.x + 2.0, bend.y + 3.0)
	var points := PackedVector2Array([waist + Vector2(-4.4, 0), waist + Vector2(4.4, 0), bend + Vector2(2.9, -0.5)])
	var edge := PackedVector2Array()
	for i in 7:
		var t := i / 6.0
		var at := front.lerp(back, t) + Vector2(_hem_wave(p, t * 1.2) * t, 0)
		if is_torn:
			at.y -= [0.0, 4.0, -0.5, 5.5, 1.0, 6.5, 0.0][i]
		edge.append(at)
	points.append_array(edge)
	points.append(Vector2(lerpf(waist.x - 4.4, back.x, 0.6), bend.y - 1.0))
	canvas.cloth(points, _cloth(), 3)
	if not is_torn:
		for i in 6:
			canvas.line(edge[i] + Vector2(0, -1), edge[i + 1] + Vector2(0, -1), _trim()[2], true)
		canvas.line(waist + Vector2(3.6, 0), bend + Vector2(2.2, 0), _trim()[1], true)
		canvas.line(bend + Vector2(2.2, 0), front + Vector2(-0.6, -1), _trim()[2], true)


## B: belden çan gibi açılan, diz üstünde biten etek; eteğinde ve önünde geniş şerit.
func _bell(canvas: Canvas, p: Dictionary) -> void:
	var waist := _waist(p)
	var near := knee(p, "near")
	var far := knee(p, "far")
	var hem := maxf(near.y, far.y) - 0.5
	var front := maxf(maxf(near.x, far.x) + 3.0, waist.x + 6.5)
	var back: float = minf(minf(near.x, far.x) - 3.0, waist.x - 7.0) - p.sway * 0.9
	var points := PackedVector2Array([waist + Vector2(-4.2, 0), waist + Vector2(4.4, 0), Vector2(front - 1.0, lerpf(waist.y, hem, 0.6))])
	var edge := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		var at := Vector2(lerpf(front, back, t) + _hem_wave(p, t) * t, hem + sin(t * PI) * 1.2)
		if is_torn:
			at.y -= [0.0, 3.5, 0.0, 0.5, 6.0, 2.0, 0.0, 5.0, 1.0][i]
		edge.append(at)
	points.append_array(edge)
	points.append(Vector2(back + 1.6, lerpf(waist.y, hem, 0.6)))
	canvas.cloth(points, _cloth(), 4)
	for i in 8:
		if is_torn and i in [1, 3, 4, 6]:
			continue
		for row in 2:
			canvas.line(edge[i] + Vector2(0, -1 - row), edge[i + 1] + Vector2(0, -1 - row), _trim()[2 - row], true)
	var opening := edge[2] if not is_torn else edge[3]
	canvas.line(waist + Vector2(2, 0), opening, _trim()[2], true)
	canvas.line(waist + Vector2(3, 0), opening + Vector2(1, 0), _trim()[1], true)
	if is_torn: # Sökülmüş şerit sarkar
		canvas.line(edge[6], edge[6] + Vector2(-1.4 - p.sway * 0.6, 3), _trim()[2])


## C: şalvardan çıkmış, arkada sarkan yırtık etek ucu.
func _loose_tail(canvas: Canvas, p: Dictionary) -> void:
	var waist := _waist(p)
	var x: float = waist.x - 7.0 - p.sway * 1.2
	var low: float = knee(p, "near").y
	canvas.cloth(PackedVector2Array([
		waist + Vector2(-4.4, 0), waist + Vector2(1.0, 0), Vector2(waist.x - 0.5 - p.sway * 0.4, low - 5), Vector2(waist.x - 2.4 - p.sway * 0.7, low + 1),
		Vector2(x + 3.0, low - 3), Vector2(x + 1.0, low + 4), Vector2(x, low - 1),
	]), _cloth(), 2)


func _trunk(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var waist := _waist(p)
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var ramp := _cloth()
	var skin := _skin()
	canvas.cloth(PackedVector2Array([
		top - across * 4.8 + Vector2(0, 1.4), top - across * 2.0 + Vector2(0, -0.8), top + across * 2.6 + Vector2(0, -0.8), top + across * 5.0 + Vector2(0, 1.8),
		top.lerp(waist, 0.55) + across * 4.8, waist + Vector2(3.9, 0.5), waist + Vector2(-3.7, 0.5), top.lerp(waist, 0.5) - across * 4.2,
	]), ramp)
	if is_torn: # Açılmış yaka, göğüste sargı
		canvas.cloth(PackedVector2Array([top + across * 0.4 + Vector2(0, 0.6), top + across * 4.4 + Vector2(0, 1.6), top.lerp(waist, 0.6) + across * 3.8, waist + Vector2(1.6, -2.4)]), skin)
		for t: float in [0.42, 0.58, 0.72]:
			var at := top.lerp(waist, t)
			canvas.line(at + Vector2(0.5, 1), at + Vector2(5, -0.6), Palette.WRAP[2], true)
		canvas.line(top + Vector2(1.6, 2.4), top + Vector2(3.6, 5.4), Palette.CRIMSON[2], true)
	match design:
		"a": # Devrik yaka: iki geniş kanat
			var wing := Palette.LEATHER if is_torn else LINEN
			canvas.cloth(PackedVector2Array([top + across * 0.6 + Vector2(0, -0.6), top - across * 3.4 + Vector2(0, 0.6), top - across * 1.2 + Vector2(0, 5.6), top + across * 1.8 + Vector2(0, 3.0)]), wing)
			if not is_torn:
				canvas.cloth(PackedVector2Array([top + across * 2.0 + Vector2(0, -0.6), top + across * 5.0 + Vector2(0, 1.2), top + across * 4.4 + Vector2(0, 5.2), top + across * 2.4 + Vector2(0, 3.0)]), wing)
				canvas.line(top + across * 2.1 + Vector2(0, 3), waist + Vector2(2.4, 0), _trim()[2], true)
		"b": # Sağdan sola kapanan çapraz yaka, geniş şeritli
			if not is_torn:
				canvas.line(top + across * 3.4 + Vector2(0, -0.5), waist + Vector2(-2.6, -2), _trim()[1], true)
				canvas.line(top + across * 2.4 + Vector2(0, -0.5), waist + Vector2(-3.2, -2.6), _trim()[3], true)
				canvas.line(top + across * 1.6 + Vector2(0, -0.5), waist + Vector2(-3.8, -3.4), _trim()[2], true)
			else:
				canvas.line(top + Vector2(0.2, 0), waist + Vector2(1.0, -2.5), _trim()[3], true)
				canvas.line(top + Vector2(-0.8, 0), waist + Vector2(0.0, -2.5), _trim()[1], true)
		"c": # Dik kürk yaka
			var fur := Palette.PELT if is_torn else Palette.FUR
			canvas.capsule(top - across * 3.0 + Vector2(0, 0.8), top + across * 2.6 + Vector2(0, 1.0), 2.0, 1.7, fur)
			for i in 4:
				canvas.dot(top + across * (i * 1.7 - 3.0) + Vector2(0, 2.6 + i % 2), fur[3], true)


func _belt(canvas: Canvas, p: Dictionary) -> void:
	var waist := _waist(p)
	var leather: Array[Color] = Palette.LEATHER
	var metal: Color = Palette.IRON[2] if is_torn else Palette.GOLD[2]
	if design == "c": # Kayışın altında geniş kuşak, uçları yanda uçar
		var sash: Array[Color] = Palette.WRAP if is_torn else LINEN
		for row in 4:
			canvas.line(waist + Vector2(-4.2, row - 2.5), waist + Vector2(4.4, row - 2.5), sash[2 if row < 2 else 1], true)
		var knot := waist + Vector2(-4.2, 0)
		for k in 1 if is_torn else 2:
			var tail := strand(knot + Vector2(k, 0), Vector2(-0.25 - k * 0.16 - clampf(p.sway, -2.0, 4.0) * 0.1, 0.95), 12.0 - k * 3.0, 4, p.get("flutter", 0.0) + k * 0.25, 1.3, true)
			for part: Array in chain_capsules(tail, 1.2, 1.5):
				canvas.capsule(part[0], part[1], part[2], part[3], sash)
	for row in 2:
		canvas.line(waist + Vector2(-4.2, row - 0.5), waist + Vector2(4.6, row - 0.5), leather[2 - row], true)
	if design != "c":
		for i in 4: # Halkalı ve tokalı kayış
			if not is_torn or i != 1:
				canvas.dot(waist + Vector2(-3.4 + i * 1.8, -0.5), metal, true)
	if design == "a": # Kemerden sarkan kayışlar
		for i in 2 if is_torn else 3:
			var from := waist + Vector2([-4.0, 1.8, 3.6][i], 1)
			var to := from + Vector2(-0.6 - p.sway * 0.35, 6.0 - i)
			canvas.line(from, to, leather[3])
			canvas.dot(to, metal)
	_tamga(canvas, waist + Vector2(-1.4, 0.5))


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
	_arm(canvas, start, joint(start, hand, ARM_PART, ARM_PART, -1.0), hand, is_torn)


func _far_arm(canvas: Canvas, p: Dictionary) -> void:
	var start := _joint_of(p, "far")
	var hand := reach(start, start + p.far_hand, ARM_PART * 2.0)
	_arm(canvas, start, joint(start, hand, ARM_PART, ARM_PART, -1.0), hand, false)
	if p.get("drum", false):
		_drum(canvas, hand)
	elif not p.get("no_shield", false):
		_shield(canvas, hand, p.get("shield_width", 3.6))


func _arm(canvas: Canvas, start: Vector2, elbow: Vector2, hand: Vector2, bare: bool) -> void:
	var ramp := _cloth()
	var skin := _skin()
	match design:
		"b": # Dirsekte biten geniş yen, altında dar iç gömlek
			canvas.capsule(elbow, hand, 1.9, 1.6, Palette.WRAP if bare else Palette.COAL)
			canvas.capsule(start, start.lerp(elbow, 0.7 if bare else 1.0), 2.5, 3.0, ramp)
			if bare:
				canvas.capsule(start.lerp(elbow, 0.75), elbow, 2.0, 1.9, skin)
			else:
				var cuff := (elbow - start).normalized().orthogonal() * 3.0
				canvas.line(elbow - cuff, elbow + cuff, _trim()[2], true)
		"c":
			canvas.capsule(start, elbow, 2.6, 2.2, skin if bare else ramp)
			canvas.capsule(elbow, hand, 2.2, 1.8, Palette.LEATHER)
			if bare:
				canvas.capsule(start, start.lerp(elbow, 0.35), 2.9, 2.5, ramp)
			for t: float in [0.3, 0.7]:
				var at := elbow.lerp(hand, t)
				canvas.line(at + Vector2(-1.4, -1.4), at + Vector2(1.4, 1.4), Palette.LEATHER[3], true)
		_:
			canvas.capsule(start, elbow, 2.6, 2.2, ramp)
			canvas.capsule(elbow, hand, 2.2, 1.9, Palette.WRAP if bare else ramp)
			if not bare:
				canvas.capsule(elbow.lerp(hand, 0.72), hand, 2.2, 2.1, LINEN)
			else:
				for t: float in [0.3, 0.6]:
					var at := elbow.lerp(hand, t)
					canvas.line(at + Vector2(-1.4, -1.4), at + Vector2(1.4, 1.4), Palette.WRAP[1], true)
	canvas.capsule(hand, hand, 1.8, 1.8, skin)
