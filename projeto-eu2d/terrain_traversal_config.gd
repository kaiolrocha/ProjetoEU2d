extends Resource

@export var enabled := true
@export_group("Alturas em unidades do mundo")
@export_range(0.0, 8.0, 0.5) var micro_tolerance := 4.0
@export_range(8.0, 32.0, 1.0) var step_up_limit := 32.0
@export_range(32.0, 64.0, 1.0) var high_step_up_limit := 64.0
@export_range(8.0, 16.0, 1.0) var micro_step_down_limit := 16.0
@export_range(16.0, 32.0, 1.0) var step_down_limit := 32.0
@export_range(32.0, 64.0, 1.0) var high_step_down_limit := 64.0

@export_group("Sondagem")
@export_range(12.0, 32.0, 1.0) var look_ahead := 20.0
@export_range(0.1, 1.0, 0.05) var support_tolerance := 0.35
@export_range(8.0, 24.0, 1.0) var minimum_depth := 16.0
@export_range(0.2, 2.0, 0.05) var clearance := 0.45

@export_group("Progressão")
@export_range(0.1, 0.25, 0.01, "suffix:s") var micro_adjustment_time := 0.20
@export_range(0.7, 1.3, 0.05) var playback_rate := 1.0
@export_range(1.0, 1.7, 0.05) var run_rate := 1.35
@export_range(0.0, 20.0, 0.5) var visual_offset_limit := 16.0
@export var debug_events := false
