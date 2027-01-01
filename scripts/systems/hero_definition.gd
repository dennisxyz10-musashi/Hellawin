class_name HeroDefinition
extends Resource

enum Kit { LYCAN, VESPER, FRANK, SACI, PHANTOM, ANKH, BANSHEE, CERBERUS, JACK, TAURUS, BOITATA, MEDUSA, YETI }
@export var kit: Kit
@export_range(1,10) var resonance_hits := 3
@export_range(1,150,1,"suffix:px") var bomb_radius := 55.0
@export_range(0.1,3,0.05,"suffix:s") var frost_seconds := 1.0
@export var passive: String
@export_range(0, 2, 0.01) var passive_bonus := 0.25
@export_range(1, 2000, 1, "suffix:px") var passive_distance := 400.0
@export_range(1, 5000) var max_hp := 300
@export var skill_a: AbilityDefinition
@export var skill_b: AbilityDefinition
@export var ultimate: AbilityDefinition

@export var hero_name: String
@export var color: Color
@export var movement: MovementProfile
@export_group("Ataque básico físico")
@export var attack_name: String
@export_range(1, 1000) var damage := 20
@export_range(0.05, 10, 0.01, "suffix:s") var cooldown := 0.5
@export_range(1, 2000, 1, "suffix:px") var reach := 100.0
## Zero indica ataque corpo a corpo instantâneo.
@export_range(0, 3000, 1, "suffix:px/s") var projectile_speed := 0.0
