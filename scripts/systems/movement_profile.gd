class_name MovementProfile
extends Resource

@export_range(0, 1000, 1, "suffix:px/s") var glide_limit := 0.0

@export_range(1, 1500, 1, "suffix:px/s") var speed := 320.0
@export_range(1, 6000, 1, "suffix:px/s²") var acceleration := 2400.0
@export_range(0, 1, 0.01) var air_control := 0.75
@export_range(0,0.15,0.005,"suffix:s") var drop_buffer := 0.09
@export_range(0,0.15,0.005,"suffix:s") var edge_grace := 0.075
@export_range(1,2,0.05) var turn_boost := 1.25
@export_range(0, 0.2, 0.01, "suffix:s") var jump_buffer := 0.10
@export_range(1, 2000, 1, "suffix:px/s") var jump_speed := 800.0
@export_range(1, 5000, 1, "suffix:px/s²") var gravity := 1800.0
@export_range(1, 3000, 1, "suffix:px/s") var fall_limit := 1000.0
