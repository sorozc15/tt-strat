class_name Unit extends CharacterBody2D

# -References to Nodes
@onready var line_preview: Node2D = $MovementPreviewLine
@onready var targeting_area: Area2D = $TargetingArea
@onready var targeting_shape: CollisionShape2D = $TargetingArea/CollisionShape2D
@onready var sprite: Sprite2D = $UnitSprite
@onready var health_bar: ProgressBar = $HealthBar

# -Exported Values
@export var stats: Stats = load("res://Resources/Knight.tres")
@export_enum("1", "2") var team: String


# -Movement Variables
var current_movement_points: float
var max_movement_points: float
var drag_target_position: Vector2 = Vector2.ZERO
var is_dragging: bool = false
var inital_position = Vector2(0,0)
var current_position = Vector2(0,0)
var is_moving: bool = false

# -Combat Variables
var current_wounds: int
var targets: Array[Unit] = []
var active_weapon: Weapon = null

# -Turn Variables
var activated = false
var exhausted = false
var team_has_priorty = false
var current_phase: String
var is_dead = false

#- Signals
signal query_activation(Unit)
signal movement_points_changed(float)
signal show_unit_preview(Dictionary)

func _ready() -> void:
	GameplaySingleton.reset_all_unit_movement_points.connect(_on_reset_all_unit_movement_points)
	GameplaySingleton.reset_all_exhausted_units.connect(_on_reset_all_exhausted_units)
	GameplaySingleton.update_current_phase.connect(_on_update_current_phase)
	GameplaySingleton.register_unit(self)
	GameplaySingleton.update_priorty_team.connect(_on_update_priorty_team)
	UiSingleton.register_unit(self)
	
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	sprite.texture = stats.texture
	name = stats.name
	max_movement_points = stats.move * GameplaySingleton.inches_to_pixels
	current_movement_points = max_movement_points
	current_wounds = stats.wounds
	
	health_bar.max_value = stats.wounds
	health_bar.value = health_bar.max_value
	
	input_pickable = false
	targeting_area.input_pickable = false
	if targeting_shape.shape is CircleShape2D:
		targeting_shape.shape.radius = stats.weapons[0].range * GameplaySingleton.inches_to_pixels

func _physics_process(delta: float) -> void:
	if is_dragging  and current_phase == "Movement":
		var target_velocity = drag_target_position - global_position
		move_and_collide(target_velocity)
		
		current_position = global_position
		line_preview.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if current_phase != "Movement":
		return
		
	if event.is_action_released("left_mouse_press") and is_moving:
		GameplaySingleton.resume_all_actions()
		is_moving = false
		is_dragging = false
		current_movement_points -= inital_position.distance_to(global_position)
		
		if current_movement_points < 0.1:
			current_movement_points = 0.0
		
		movement_points_changed.emit(current_movement_points)
		line_preview.queue_redraw()
		
		if current_movement_points <= 0:
			activated = false
			GameplaySingleton.resume_all_actions()
			GameplaySingleton.skip_current_turn()
			return
			
	if event.is_action_pressed("left_mouse_press") and activated and not is_dragging: #aka the unit just got picked up
		GameplaySingleton.pause_all_actions()
		is_moving = true
		is_dragging = true
		inital_position = global_position
		current_position = inital_position
		drag_target_position = inital_position
		return
	
	if is_dragging and event is InputEventMouseMotion: #while we're still holding down the mouse button
		var mouse_pos = get_global_mouse_position()
		var distance_to_mouse = inital_position.distance_to(mouse_pos)
		
		if distance_to_mouse > current_movement_points:
			var direction = (mouse_pos - inital_position).normalized()
			drag_target_position = inital_position + (direction * current_movement_points)
		else:
			drag_target_position = mouse_pos

func activation(event: InputEvent) -> void:
	if event.is_action_pressed("left_mouse_press") and not activated and not exhausted and team_has_priorty:
		query_activation.emit(self)

func enter_combat():
	if not active_weapon:
		return
	targets.clear()
	targets = get_valid_targets()
	input_pickable = false
	if stats.weapons.size() > 0:
		line_preview.update_range_preview(true, stats.weapons[0].range * GameplaySingleton.inches_to_pixels)
	
	for body in targets:
				body.input_event.connect(_on_unit_target_input_event.bind(body))
				body.input_pickable = true

func get_valid_targets() -> Array[Unit]:
	print(name + " gettign valid units")
	var valid_targets: Array[Unit] = []
	var overlapping_bodies = targeting_area.get_overlapping_bodies()
	
	for body in overlapping_bodies:
		if body is Unit and body != self and body.current_wounds > 0 and body.team != team:
			valid_targets.append(body)
			body.modulate = Color.RED
			
	return valid_targets

func take_wounds(wounds: int):
	current_wounds -= wounds
	health_bar.value = current_wounds
	if current_wounds <= 0:
		GameplaySingleton.print_to_log(name + " has Died!")
		modulate = Color.BLACK
		is_dead = true

func combat(defender: Unit):
	if exhausted or active_weapon == null:
		return
	var hits = 0
	var hit_rolls = ""
	for num in range(0, active_weapon.attacks):
		var roll = randi_range(1, 6)
		hit_rolls = hit_rolls + str(roll)
		if roll >= stats.accuracy:
			hits += 1
		
	GameplaySingleton.print_to_log(name + " landed " + str(hits) + " hits!" + "(" + hit_rolls + ")")
	
	var wounds = 0
	var wound_rolls = ""
	for num in range(0, hits):
		var roll = randi_range(1, 6)
		wound_rolls = wound_rolls + str(roll)
		if roll < defender.stats.save:
			wounds += 1
	
	wounds = wounds * active_weapon.damage
	GameplaySingleton.print_to_log(defender.name + " takes " + str(wounds) + " wounds!" + "(" + wound_rolls + ")")
	defender.take_wounds(wounds)
	
	if current_phase == "Melee":
		exhaust_unit()
		
		if not defender.exhausted:
			var melee_weapons = defender.get_weapon_as_list().filter(func(u): return u.type == "Melee")
			if melee_weapons.is_empty():
				defender.active_weapon = load("res://Resources/Weapons/unarmed.tres")
			else:
				defender.active_weapon = melee_weapons[0]
			defender.combat(self)
			defender.active_weapon = null

func exhaust_unit():
	exhausted = true
	if not is_dead:
		modulate = Color.BLUE

func get_weapon_as_list() -> Array[Weapon]:
	return stats.weapons

func get_stats_as_dictionary() -> Dictionary:
	return {
		"name": name,
		"texture": stats.texture,
		"wounds": stats.wounds,
		"move": stats.move,
		"accuracy": stats.accuracy,
		"save": stats.save,
	}

func activate(is_activated: bool):
	activated = is_activated
	if activated:
		GameplaySingleton.set_active_unit(self)

func set_input_pickable(is_pickable: bool):
	input_pickable = is_pickable

func set_active_weapon(name: String):
	for weapon in stats.weapons:
		if weapon.name == name:
			active_weapon = weapon

#- Signal Handlers

func _on_update_priorty_team(priorty_team: String) -> void:
	if team == priorty_team:
		team_has_priorty = true
	else:
		team_has_priorty = false

func _on_movement_preview_line_draw() -> void: #telling the movement preview line to draw a line
	if is_dragging and current_phase == "Movement":
		var local_start = to_local(inital_position)
		var local_current = to_local(current_position)
		line_preview.draw_line(local_start, local_current, Color.WHITE, 2, true)

	
func _on_reset_all_unit_movement_points():
	current_movement_points = max_movement_points
	
func _on_reset_all_exhausted_units():
	if not is_dead:
		exhausted = false
		modulate = Color.WHITE
	
func _on_unit_target_input_event(viewport: Node, event: InputEvent, shape_idx: int, targeted_unit: Unit):
	if event.is_action_pressed("left_mouse_press"):
		viewport.set_input_as_handled()
		print("You clicked on: ", targeted_unit.name)
		combat(targeted_unit)
		
		line_preview.update_range_preview(false, 0.0)
		
		for body in targets:
				if body.input_event.is_connected(_on_unit_target_input_event):
					body.input_event.disconnect(_on_unit_target_input_event)
				body.input_pickable = false
				if body.exhausted == true and not is_dead:
					body.modulate = Color.BLUE
				elif not is_dead:
					body.modulate = Color.WHITE
		input_pickable = true
		activated = false

func _on_update_current_phase(phase: String):
	current_phase = phase

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("left_mouse_press") and not is_dead:
		match current_phase:
			"Activation":
				activation(event)
