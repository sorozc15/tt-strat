extends TurnState

var is_match_started: bool = false
signal match_start

func enter(previous_state_path: String, data := {}) -> void:
	if not is_match_started:
		match_start.emit()
		is_match_started = true
	new_turn_phase.emit("Upkeep")
	GameplaySingleton.skip_turn.connect(_on_skip_turn)
	
func _on_skip_turn():
	finished.emit(ACTIVATION)
	
func exit():
	GameplaySingleton.skip_turn.disconnect(_on_skip_turn)
