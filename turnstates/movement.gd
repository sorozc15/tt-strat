extends TurnState

signal show_phase_selection()

func enter(previous_state_path: String, data := {}) -> void:
	new_turn_phase.emit("Movement")
	print("Current Phase: Movement")
	GameplaySingleton.skip_turn.connect(_on_skip_turn)
	GameplaySingleton.enter_combat_phase.connect(_on_enter_combat_phase)

func _on_skip_turn():
	show_phase_selection.emit()

func _on_enter_combat_phase(phase: String):
	match phase:
		"Melee":
			finished.emit(MELEE)
		"Ranged":
			finished.emit(RANGED)
		_:
			finished.emit(END)
	
func exit():
	GameplaySingleton.skip_turn.disconnect(_on_skip_turn)
	GameplaySingleton.enter_combat_phase.disconnect(_on_enter_combat_phase)
