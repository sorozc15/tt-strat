extends Node

signal movement_allowed(bool)
signal skip_turn()
signal selection_allowed(bool)
signal reset_all_unit_movement_points()
signal unit_count_updated(int)
signal reset_all_exhausted_units()

var active_unit: Unit
var actions_paused: bool = false
var inches_to_pixels = 100

var units: Array[Unit]
var targets: Array[Unit]

func register_turn(turn: TurnState):
	turn.new_turn_phase.connect(_on_new_turn_phase)
	
func register_unit(unit: Unit):
	units.append(unit)
	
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
			targets = active_unit.get_valid_targets()
			for body in targets:
				body.input_event.connect(_on_unit_target_input_event.bind(body))
				body.input_pickable = true
		"End":
			for body in targets:
				body.input_event.disconnect(_on_unit_target_input_event)
				body.input_pickable = false
			targets.clear()
			movement_allowed.emit(false)
			selection_allowed.emit(false)
			active_unit.exhaust_unit()
			if get_unactivated_units() == 0:
				reset_all_exhausted_units.emit()
		_:
			print("GPS: Units Unselectable")
			movement_allowed.emit(false)
			selection_allowed.emit(false)
	
func pause_all_actions():
	print("GPS: Pausing all actions")
	actions_paused = true

func resume_all_actions():
	print("GPS: Resuming all actions")
	actions_paused = false
	
func skip_current_turn():
	skip_turn.emit()

func combat(defender: Unit):
	var hits = 0
	for num in range(0, active_unit.stats.attacks):
		var roll = randi_range(1, 6)
		if roll >= active_unit.stats.accuracy:
			hits += 1
		
	print(active_unit.name + " landed " + str(hits) + " hits!")
	
	var wounds = 0
	for num in range(0, hits):
		var roll = randi_range(1, 6)
		if roll < defender.stats.save:
			wounds += 1
			
	print(defender.name + " takes " + str(wounds) + " wounds!")
	defender.take_wounds(wounds)

func _on_unit_target_input_event(viewport: Node, event: InputEvent, shape_idx: int, targeted_unit: Unit):
	if event.is_action_pressed("left_mouse_press"):
		print("You clicked on: ", targeted_unit.name)
		combat(targeted_unit)
		targeted_unit.input_pickable = false
		if targeted_unit.exhausted == true:
			targeted_unit.modulate = Color.BLUE
		else:
			targeted_unit.modulate = Color.WHITE

func _unhandled_input(event: InputEvent) -> void:
	if not actions_paused:
		if event.is_action_pressed("skip_turn"):
			skip_turn.emit()
		
