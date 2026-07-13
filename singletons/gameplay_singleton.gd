extends Node

signal skip_turn()
signal reset_all_unit_movement_points()
signal unit_count_updated(int)
signal reset_all_exhausted_units()
signal enter_combat_phase(String)
signal update_priorty_team(String)
signal update_current_phase(String)
signal update_unit_ui(Dictionary)
signal show_weapon_list(list: Array[Weapon])
signal update_log(text: String)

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
	unit.show_unit_preview.connect(_on_show_unit_preview)
	units.append(unit)
	if unit.team == "1":
		team_1.append(unit)
	else:
		team_2.append(unit)

func register_weapon_list(list: WeaponList):
	list.weapon_picked.connect(_on_weapon_picked)

func set_active_unit(unit: Unit):
	active_unit = unit
	update_unit_ui.emit(active_unit.get_stats_as_dictionary())
	
func get_unactivated_units() -> int:
	var num = 0;
	for unit in units:
		if not unit.exhausted:
			num += 1
	return num
	
func _on_new_turn_phase(phase: String):
	update_current_phase.emit(phase)
	match phase:
		"Upkeep":
			print("Team " + priortiy_team + " has priority")
			unit_count_updated.emit(get_unactivated_units())
		"Activation":
			pause_all_actions()
			for unit in units.filter(func(u): if u.team == priortiy_team: return u):
				unit.set_input_pickable(true)
		"Movement":
			reset_all_unit_movement_points.emit()
		"Ranged":
			active_unit.enter_combat()
		"Melee":
			active_unit.enter_combat()
		"End":
			active_unit.exhaust_unit()
			if next_priority_team.filter(func(u): return not u.exhausted and not u.is_dead).size() > 0:
				swap_priorty_team()
			if units.filter(func (u): return not u.exhausted and not u.is_dead).size() == 0:
				reset_all_exhausted_units.emit()
		_:
			print("GPS: Units Unselectable")

func _on_turn_show_phase_selection():
	print("GPS: Showing weapon list")
	show_weapon_list.emit(active_unit.get_weapon_as_list())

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

func _on_show_unit_preview(unit_stats: Dictionary):
	update_unit_ui.emit(unit_stats)

func _on_weapon_picked(weapon_name: String, phase: String):
	active_unit.set_active_weapon(weapon_name)
	enter_combat_phase.emit(phase)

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
	if not actions_paused:
		skip_turn.emit()

func print_to_log(text: String) -> void:
	update_log.emit(text)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("skip_turn"):
		skip_current_turn()
		
