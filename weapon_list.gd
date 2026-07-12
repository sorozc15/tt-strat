class_name WeaponList extends Control

@onready var list: Tree = $List

signal weapon_picked(weapon_name: String, phase: String)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameplaySingleton.show_weapon_list.connect(_on_show_weapon_list)
	GameplaySingleton.register_weapon_list(self)
	
	list.set_column_title(0, "Name")
	list.set_column_title(1, "Type")
	list.set_column_title(2, "Attacks")
	list.set_column_title(3, "Range")
	list.set_column_title(4, "Damage")
	
	list.set_column_custom_minimum_width(0, 100)
	
	list.hide_root = true
	
	visible = false

func load_weapon_list(weapons: Array[Weapon]) -> void:
	list.clear()
	
	var root = list.create_item()
	
	for weapon in weapons:
		var item = list.create_item(root)
		item.set_text(0, weapon.name)
		item.set_text(1, weapon.type)
		item.set_text(2, str(weapon.attacks))
		item.set_text(3, str(weapon.range) + "\"")
		item.set_text(4, str(weapon.damage))

func _on_show_weapon_list(weapons: Array[Weapon]) -> void:
	visible = true
	load_weapon_list(weapons)




func _on_list_item_activated() -> void:
	var item_name = list.get_selected().get_text(0)
	var item_type = list.get_selected().get_text(1)
	weapon_picked.emit(item_name, item_type)
	visible = false
