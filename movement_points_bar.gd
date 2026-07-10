extends ProgressBar


func _ready() -> void:
	visible = false
	UiSingleton.activate_movement_ui.connect(_on_activate_movement_ui)
	UiSingleton.deactivate_all_ui.connect(on_deactivate_all_ui)
	UiSingleton.connect_unit_ui.connect(_on_connect_unit_ui)

func _on_activate_movement_ui():
	visible = true

func _on_connect_unit_ui(unit: Unit):
	max_value = unit.max_movement_points
	value = unit.max_movement_points
	unit.movement_points_changed.connect(_on_unit_movement_points_changed)
	
func _on_unit_movement_points_changed(points: float):
	value = points

func on_deactivate_all_ui():
	visible = false
