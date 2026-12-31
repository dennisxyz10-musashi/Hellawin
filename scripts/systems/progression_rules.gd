class_name ProgressionRules
extends Resource

@export_range(1, 2000, 1, "suffix:px") var radius := 480.0
@export_range(0.1, 60, 0.1, "suffix:s") var credit_window := 6.0
@export_range(1, 5000) var xp_step := 100
@export_range(1, 1000) var creep_xp := 24
@export_range(1, 1000) var neutral_xp := 60
@export_range(1, 1000) var creep_gold := 40
@export_range(1, 1000) var neutral_gold := 100
@export_range(1, 200, 1, "suffix:px") var pickup_radius := 50.0
@export_range(1, 300, 1, "suffix:s") var lifetime := 35.0
@export_range(0.01, 0.03, 0.001) var growth := 0.02
@export_range(1, 14) var comeback_gap := 3
@export_range(0, 0.2, 0.01) var comeback := 0.08
@export_range(0, 2, 0.05) var return_per_level := 0.25
@export_range(1, 60, 1) var return_cap := 10.0
@export_range(0, 0.3, 0.01) var talent_bonus := 0.08
@export_range(0, 0.5, 0.01) var ascension_bonus := 0.16
