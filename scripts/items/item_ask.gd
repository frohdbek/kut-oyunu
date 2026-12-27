class_name ItemAsk
extends RefCounted
## Bir engelin alp'ten istediği eşya (OT-173). `item_asks` grubundaki nesne `ask(player)` ile verir; o an bir şey
## istemiyorsa null döner. Adımları `StepGuide` gösterir: eşya yoksa `lack`, kuşanılmamışsa Heybe adımları, hazırsa `use`.

var item: ItemData
var use := "" ## Eşya hazırken yapılacak iş; {eylem} yerine tuş yazılır
var lack := "" ## Eşya yokken: ne gerekiyor, nerede
var why := "" ## Heybe'yi açmasının nedeni; ilk adımın başında okunur
var fits := Callable() ## Kuşanılmış sayılmanın başka ölçüsü (kıl köprü: herhangi bir hafif zırh)


static func of(new_item: ItemData, new_use: String, new_lack: String, new_why := "") -> ItemAsk:
	var made := ItemAsk.new()
	made.item = new_item
	made.use = new_use
	made.lack = new_lack
	made.why = new_why
	return made
