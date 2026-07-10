extends TurnState

func enter(previous_state_path: String, data := {}) -> void:
	new_turn_phase.emit("Activation")
	print("Current Phase: Activation")
	GameplaySingleton.skip_turn.connect(_on_skip_turn)
	
func _on_skip_turn():
	finished.emit(MOVEMENT)
	
func exit():
	GameplaySingleton.skip_turn.disconnect(_on_skip_turn)
