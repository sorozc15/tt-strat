extends Label


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameplaySingleton.unit_count_updated.connect(_on_update_unit_count)
	
func _on_update_unit_count(num: int):
	text = "Units: " + String.num(num)
