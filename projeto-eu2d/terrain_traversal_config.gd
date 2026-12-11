extends Resource

@export var enabled := true
@export_group("Alturas em unidades do mundo")
@export_range(0.0, 8.0, 0.5) var micro_tolerance := 4.0
@export_range(8.0, 32.0, 1.0) var step_up_limit := 32.0
@export_range(32.0, 80.0, 1.0) var high_step_up_limit := 65.0
@export_range(8.0, 16.0, 1.0) var micro_step_down_limit := 16.0
@export_range(16.0, 32.0, 1.0) var step_down_limit := 32.0
@export_range(32.0, 80.0, 1.0) var high_step_down_limit := 65.0
@export_range(65.0, 120.0, 1.0) var climb_limit := 96.0
@export_range(8.0, 32.0, 1.0) var crouched_step_limit := 24.0
@export_range(42.0, 80.0, 1.0) var cautious_drop_height := 65.0

@export_group("Sondagem")
@export_range(12.0, 32.0, 1.0) var look_ahead := 20.0
@export_range(0.1, 1.0, 0.05) var support_tolerance := 0.35
@export_range(2.0, 24.0, 1.0) var climb_support_depth := 24.0
@export_range(0.2, 2.0, 0.05) var clearance := 0.45

@export_group("Movimentação")
@export_range(0.2, 1.0, 0.01) var shallow_speed_ratio := 0.96
@export_range(0.2, 1.0, 0.01) var tall_speed_ratio := 0.82
@export_range(0.0, 0.25, 0.01, "suffix:s") var edge_pause := 0.10
@export_range(0.0, 0.25, 0.01, "suffix:s") var climb_preparation := 0.12
@export_range(120.0, 330.0, 1.0, "suffix:u/s") var crouch_hop_speed := 245.0
@export var preview_step_art := false
@export var debug_events := false
