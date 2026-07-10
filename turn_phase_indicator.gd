extends Label

func _ready() -> void:
	UiSingleton.update_turn_indicator_UI.connect(_on_update_text)
	

func _on_update_text(updated_text: String):
	text = updated_text
