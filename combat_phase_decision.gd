class_name CombatPhaseDecision extends Control

signal enter_combat_phase(String)
	
func _ready() -> void:
	GameplaySingleton.show_combat_dialouges.connect(_on_show_combat_dialogues)
	GameplaySingleton.register_combat_phase_decision(self)
	visible = false
	
func _on_melee_button_pressed() -> void:
	print("CPD: Melee button pressed")
	enter_combat_phase.emit("Melee")
	visible = false
	
func _on_ranged_button_pressed() -> void:
	enter_combat_phase.emit("Ranged")
	visible = false

func _on_show_combat_dialogues():
	show()
