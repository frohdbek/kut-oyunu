class_name DifficultyData
extends Resource
## Bir zorluk düzeyinin sayıları (OT-156). Zor, oyunun asıl hâlidir: bütün çarpanları birdir.

@export var display_name := ""
@export_multiline var description := ""
@export var damage_taken := 1.0 ## Düşmanın ve tuzağın alp'e verdiği hasar
@export var enemy_health := 1.0
@export var warning := 1.0 ## Vuruştan önceki hazırlık ve yerdeki işaretler bu kadar uzun sürer
@export var deaths := 40 ## Ataların alp'i geri çekebildiği ölüm sayısı (Tutanlar)
