class_name AbilityDefinition
extends Resource

@export var damages_structures := false
@export_range(0,1,0.01) var resistance := 0.0
@export_range(0,1,0.01) var drain := 0.0
@export_range(0,1,0.01) var ally_haste := 0.0

@export_range(1, 600, 1, "suffix:px") var area_radius := 120.0

@export_range(1, 200, 1, "suffix:px") var snare_radius := 24.0
@export_range(1, 250, 1, "suffix:px") var wave_height := 76.0

@export var title: String
@export_range(0.1, 120, 0.1, "suffix:s") var cooldown := 5.0
@export_range(0.05, 30, 0.05, "suffix:s") var duration := 1.0
@export_range(0.05, 5, 0.05, "suffix:s") var interval := 0.5
@export_range(1, 2000, 1, "suffix:px") var reach := 200.0
@export_range(1, 3000, 1, "suffix:px/s") var speed := 600.0
@export_range(0, 2000, 1, "suffix:px/s") var impulse := 0.0
@export_range(0, 1000) var damage := 0
@export_range(0, 1000) var periodic_damage := 0
@export_range(1, 20) var bleed_ticks := 4
@export_range(0, 1000) var healing := 0
@export_range(0, 1000) var cost := 0
@export_range(0, 1, 0.01) var bonus := 0.0
