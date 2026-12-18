class_name RiddleQuestion
extends Resource
## Yayuçı'nın bir sorusu: doğru söz dünyadaki yankılardan öğrenilir.

@export_multiline var text := ""
@export var answers: PackedStringArray = []
@export var right := 0 ## Doğru cevabın sırası
