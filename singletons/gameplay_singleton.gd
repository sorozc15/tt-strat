extends Node

signal movement_allowed(bool)
signal skip_turn()
signal selection_allowed(bool)
signal reset_all_unit_movement_points()
signal unit_count_updated(int)
signal reset_all_exhausted_units()
signal enter_combat_phase(String)
signal show_combat_dialouges()
signal update_priorty_team(String)

var active_unit: Unit
var actions_paused: bool = false
var inches_to_pixels = 100

var units: Array[Unit]
var team_1: Array[Unit]
var team_2: Array[Unit]
var priortiy_team: String
var next_priority_team: Array[Unit]

func register_turn(turn: TurnState):
	turn.new_turn_phase.connect(_on_new_turn_phase)
	if turn.has_signal("match_start"):
		turn.match_start.connect(_on_turn_match_start)
	if turn.has_signal("show_phase_selection"):
		turn.show_phase_selection.connect(_on_turn_show_phase_selection)
	
func register_unit(unit: Unit):
	units.append(unit)
	if unit.team == "1":
		team_1.append(unit)
	else:
		team_2.append(unit)
	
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
			print("Team " + priortiy_team + " has priority")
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
			if next_priority_team.filter(func(u): return not u.exhausted).size() > 0:
				swap_priorty_team()
			if units.filter(func (u): return not u.exhausted).size() == 0:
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

func _on_turn_match_start():
	var team_1_roll: int = 0
	var team_2_roll: int = 0
	
	while(team_1_roll == team_2_roll):
		team_1_roll = randi_range(0, 6)
		team_2_roll = randi_range(0, 6)
		
	if team_1_roll > team_2_roll:
		priortiy_team = "1"
		next_priority_team= team_2
	else:
		priortiy_team = "2"
		next_priority_team = team_1
	print("Team " + priortiy_team + " has priorty")
	update_priorty_team.emit(priortiy_team)

func swap_priorty_team():
	if priortiy_team == "1":
		priortiy_team = "2"
		next_priority_team = team_1
	else:
		priortiy_team = "1"
		next_priority_team = team_2
	update_priorty_team.emit(priortiy_team)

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
		
