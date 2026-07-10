extends Node

signal movement_allowed(bool)
signal skip_turn()
signal selection_allowed(bool)
signal reset_all_unit_movement_points()
signal unit_count_updated(int)
signal reset_all_exhausted_units()
signal enter_combat_phase(String)
signal show_combat_dialouges()

var active_unit: Unit
var actions_paused: bool = false
var inches_to_pixels = 100

var units: Array[Unit]

func register_turn(turn: TurnState):
	turn.new_turn_phase.connect(_on_new_turn_phase)
	if turn.has_signal("show_phase_selection"):
		turn.show_phase_selection.connect(_on_turn_show_phase_selection)
	
func register_unit(unit: Unit):
	units.append(unit)
	
func register_combat_phase_decision(node: CombatPhaseDecision):
	node.enter_combat_phase.connect(_on_combat_phase_decision_enter_combat)
	
func set_active_unit(unit: Unit):
	active_unit = unit
	
func get_unactivated_units() -> int:
	var num = 0;
	for unit in units:
		if not unit.exhausted:
			num += 1
	return num
	
func _on_new_turn_phase(phase: String):
	match phase:
		"Upkeep":
			movement_allowed.emit(false)
			selection_allowed.emit(false)
			unit_count_updated.emit(get_unactivated_units())
		"Activation":
			selection_allowed.emit(true)
			print("GPS: Selection allowed")
		"Movement":
			movement_allowed.emit(true)
			selection_allowed.emit(false)
			reset_all_unit_movement_points.emit()
		"Ranged":
			movement_allowed.emit(false)
			active_unit.enter_ranged_combat()
		"End":
			movement_allowed.emit(false)
			selection_allowed.emit(false)
			active_unit.exhaust_unit()
			if get_unactivated_units() == 0:
				reset_all_exhausted_units.emit()
		_:
			print("GPS: Units Unselectable")
			movement_allowed.emit(false)
			selection_allowed.emit(false)

func _on_combat_phase_decision_enter_combat(phase: String):
	print("GPS: Enter phase -> " + phase)
	enter_combat_phase.emit(phase)

func _on_turn_show_phase_selection():
	show_combat_dialouges.emit()

func pause_all_actions():
	print("GPS: Pausing all actions")
	actions_paused = true

func resume_all_actions():
	print("GPS: Resuming all actions")
	actions_paused = false
	
func skip_current_turn():
	skip_turn.emit()

func _unhandled_input(event: InputEvent) -> void:
	if not actions_paused:
		if event.is_action_pressed("skip_turn"):
			skip_turn.emit()
		
