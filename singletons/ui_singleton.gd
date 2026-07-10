extends Node

signal update_turn_indicator_UI(String)
signal update_unit_count(int)
signal move_activator(Vector2)
signal activate_movement_ui()
signal activate_activation_ui()
signal deactivate_all_ui()
signal connect_unit_ui(Unit)

var selected_unit: Unit

func _ready() -> void:
	update_unit_count.emit(GameplaySingleton.get_unactivated_units())

func register_turn(turn: TurnState):
	turn.new_turn_phase.connect(_on_turn_phase_changed)
	
func register_unit(unit: Unit):
	unit.query_activation.connect(_on_unit_query_activation)
	
func register_activator(activator: UIActivator):
	activator.activate_unit.connect(_on_activator_activate_unit)
	
func _on_turn_phase_changed(phase: String):
	update_turn_indicator_UI.emit(phase)
	deactivate_all_ui.emit()
	match phase:
		"Activation":
			activate_activation_ui.emit()
			GameplaySingleton.pause_all_actions()
		"Movement":
			activate_movement_ui.emit()
		_:
			return

func _on_unit_query_activation(unit: Unit):
	selected_unit = unit
	move_activator.emit(unit.global_position)
	
func _on_activator_activate_unit():
	selected_unit.activate(true)
	connect_unit_ui.emit(selected_unit)
