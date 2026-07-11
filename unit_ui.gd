class_name UnitUI extends Control

@onready var sprite = $Sprite
@onready var name_label = $Stats/Name
@onready var wound_label = $Stats/WNDContainer/WNDCount
@onready var move_label = $Stats/MOVContainer/MOVCount
@onready var accuracy_label = $Stats/ACCContainer/ACCCount
@onready var save_label = $Stats/SAVContainer/SAVCount

func _ready() -> void:
	GameplaySingleton.update_unit_ui.connect(_on_update_unit_ui)
	visible = false
	
func _on_update_unit_ui(stats: Dictionary):
	visible = true
	sprite.texture = stats["texture"]
	name_label.text = stats["name"]
	wound_label.text = str(stats["wounds"])
	move_label.text =  str(stats["move"]) + "\""
	accuracy_label.text = str(stats["accuracy"])
	save_label.text = str(stats["save"])
