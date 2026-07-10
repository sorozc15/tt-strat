class_name UIActivator extends Control

var unit_selected: bool = false
var active: bool = false

signal activate_unit

func _ready() -> void:
	UiSingleton.register_activator(self)
	UiSingleton.move_activator.connect(_on_move_activator)
	UiSingleton.activate_activation_ui.connect(_on_activate_activation_ui)
	UiSingleton.deactivate_all_ui.connect(_on_deactivate_all_ui)
	
func _on_move_activator(updated_position: Vector2):
	if active:
		global_position = updated_position
		visible = true
		unit_selected = true

func _on_button_pressed() -> void:
	if unit_selected:
		activate_unit.emit()
		visible = false
		GameplaySingleton.skip_current_turn()
		GameplaySingleton.resume_all_actions()
		
func _on_activate_activation_ui():
	active = true

func _on_deactivate_all_ui():
	active = false
