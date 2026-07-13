class_name Log extends Control

@onready var log: RichTextLabel = $RichTextLabel

func _ready() -> void:
	GameplaySingleton.update_log.connect(_on_update_log)
	
func _on_update_log(text: String):
	log.add_text("\n" + text)
