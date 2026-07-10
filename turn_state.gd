class_name TurnState extends State

const UPKEEP = "Upkeep"
const ACTIVATION = "Activation"
const MOVEMENT = "Movement"
const MELEE = "Melee"
const RANGED = "Ranged"
const END = "End"

signal new_turn_phase(String)
signal skip_turn_available

var active_player
var allow_skip_turn: bool = true:
	set(value):
		allow_skip_turn = value
		if allow_skip_turn == true:
			skip_turn_available.emit()

func _ready() -> void:
	UiSingleton.register_turn(self)
	GameplaySingleton.register_turn(self)
	
	await owner.ready

func _on_pause_all_actions():
	allow_skip_turn = false
	
func _on_resume_all_actions():
	allow_skip_turn = true
