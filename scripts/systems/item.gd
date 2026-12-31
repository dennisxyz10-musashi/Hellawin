class_name HellItem
extends Resource

@export var id: StringName
@export var title: String
@export_multiline var description: String
@export var icon: Texture2D
@export_range(0,4) var category := 0
@export_range(1,9999) var price := 450
@export_range(0,1000,0.001) var value := 0.1
@export var secondary := 0.0
@export var exclusive_to: StringName
