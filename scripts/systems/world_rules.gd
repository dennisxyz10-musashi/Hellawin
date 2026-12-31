class_name WorldRules
extends Resource

## Proporção da altura física do salto original.
@export_range(0.05,1,0.0025) var jump_height_ratio := 1.0
@export_range(100,1000,10,"suffix:px/s") var lift_speed := 550.0

@export_range(10, 100, 1, "suffix:px") var jump_clearance := 35.0

@export_range(0.01, 2000, 0.01) var wave_interval := 14.00
@export_range(1, 5) var first_wave := 3
@export_range(3, 5) var wave_limit := 5
@export_range(1, 10000) var creep_hp := 120
@export_range(0.01, 2000, 0.01) var creep_speed := 86.00
@export_range(1, 10000) var creep_damage := 12
@export_range(0.01, 2000, 0.01) var creep_range := 68.00
@export_range(1, 10000) var neutral_hp := 170
@export_range(1, 10000) var neutral_damage := 16
@export_range(0.01, 2000, 0.01) var neutral_range := 175.00
@export_range(0.01, 2000, 0.01) var neutral_return := 42.00
@export_range(1, 10000) var tower_hp := 2400
@export_range(1.0, 8.0, 0.1) var tower_hp_3v3 := 1.0
@export_range(1.0, 8.0, 0.1) var core_hp_3v3 := 1.0
@export_range(1, 10000) var tower_damage := 32
@export_range(1.0, 10.0, 0.1) var tower_creep_multiplier := 2.5
@export_range(0.0, 1.0, 0.05) var tower_splash_ratio := 0.30
@export_range(0.0, 300.0, 5.0, "suffix:px") var tower_splash_radius := 38.0
@export_range(0.01, 2000, 0.01) var tower_range := 310.00
@export_range(0.01, 2000, 0.01) var tower_bonus := 0.30
@export_range(1, 10000) var core_hp := 5500
@export_range(0.1, 10, 0.1, "suffix:s") var recall_seconds := 3.0
@export_range(0.01, 1, 0.01) var base_heal_per_second := 0.3
@export_range(1, 10000) var core_damage := 44
@export_range(0.01, 2000, 0.01) var core_range := 340.00
@export_range(0.01, 2000, 0.01) var core_bonus := 0.25
@export_range(0.01, 2000, 0.01) var attack_interval := 1.10
@export_range(0.01, 2000, 0.01) var warning_time := 0.80
@export_range(0.01, 2000, 0.01) var root_duration := 0.70
@export_range(0.01, 2000, 0.01) var respawn_delay := 4.00
@export_range(0, 600, 1, "suffix:s") var blood_moon_interval := 90.0
@export_range(1, 120, 1, "suffix:s") var blood_moon_duration := 20.0
@export_range(1, 30, 1, "suffix:s") var blood_moon_warning := 5.0
@export_range(0.0, 2.0, 0.05) var blood_moon_bonus := 0.30
