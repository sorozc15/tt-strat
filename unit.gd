class_name Unit extends CharacterBody2D

@onready var line_preview: Node2D = $MovementPreviewLine
@onready var targeting_area: Area2D = $TargetingArea
@onready var targeting_shape: CollisionShape2D = $TargetingArea/CollisionShape2D
@onready var sprite: Sprite2D = $UnitSprite
@onready var health_bar: ProgressBar = $HealthBar

@export var targeting_range: float = 150.0
@export var stats: Stats = load("res://Resources/Knight.tres")
@export_enum("1", "2") var team: String

var current_movement_points: float
var max_movement_points: float
var current_wounds: int

var movement_allowed = false
var hovered: bool = false
var is_dragging: bool = false
var inital_position = Vector2(0,0)
var current_position = Vector2(0,0)
var selectable = false
var activated = false
var exhausted = false
var team_has_priorty = false
var targets: Array[Unit] = []

signal query_activation(Unit)
signal movement_points_changed(float)

var is_moving: bool = false:
	set(value):
		is_moving = value
		if is_moving == true:
			print("Unit: Emitting currently moving")
			GameplaySingleton.pause_all_actions()

func _ready() -> void:
	GameplaySingleton.movement_allowed.connect(_on_movement_allowed)
	GameplaySingleton.selection_allowed.connect(_on_selection_allowed)
	GameplaySingleton.reset_all_unit_movement_points.connect(on_reset_all_unit_movement_points)
	GameplaySingleton.reset_all_exhausted_units.connect(_on_reset_all_exhausted_units)
	GameplaySingleton.register_unit(self)
	GameplaySingleton.update_priorty_team.connect(_on_update_priorty_team)
	UiSingleton.register_unit(self)
	
	sprite.texture = stats.texture
	name = stats.name
	max_movement_points = stats.move * GameplaySingleton.inches_to_pixels
	current_movement_points = max_movement_points
	current_wounds = stats.wounds
	
	health_bar.max_value = stats.wounds
	health_bar.value = health_bar.max_value
	
	if targeting_shape.shape is CircleShape2D:
		targeting_shape.shape.radius = targeting_range

func _process(delta: float) -> void:
	if selectable:
		activation()
	if movement_allowed:
		movement()

func activation() -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and hovered and not activated and not exhausted and team_has_priorty:
		query_activation.emit(self)

func movement() -> void:
	if Input.is_action_just_released("left_mouse_press") and is_moving:
		is_moving = false
		is_dragging = false
		current_movement_points -= inital_position.distance_to(global_position)
		
		if current_movement_points < 0.1:
			current_movement_points = 0.0
		
		movement_points_changed.emit(current_movement_points)
		line_preview.queue_redraw()
		if current_movement_points <= 0:
			activated = false
			movement_allowed = false
			GameplaySingleton.resume_all_actions()
			GameplaySingleton.skip_current_turn()
			return
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and activated and hovered and not is_dragging: #aka the unit just got picked up
		is_moving = true
		is_dragging = true
		inital_position = global_position
		current_position = inital_position
	
	if is_dragging: #while we're still holding down the mouse button
		var mouse_pos = get_global_mouse_position()
		var distance_to_mouse = inital_position.distance_to(mouse_pos)
		
		if distance_to_mouse <= current_movement_points:
			current_position = mouse_pos
		else:
			var direction = (mouse_pos - inital_position).normalized()
			current_position = inital_position + (direction * current_movement_points)
			
		global_position = current_position
		line_preview.queue_redraw()

func enter_ranged_combat():
	targets.clear()
	targets = get_valid_targets()
	for body in targets:
				body.input_event.connect(_on_unit_target_input_event.bind(body))
				body.input_pickable = true

func get_valid_targets() -> Array[Unit]:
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
		print(name + " has Died!")
		modulate = Color.BLACK

func combat(defender: Unit):
	var hits = 0
	for num in range(0, stats.attacks):
		var roll = randi_range(1, 6)
		if roll >= stats.accuracy:
			hits += 1
		
	print(name + " landed " + str(hits) + " hits!")
	
	var wounds = 0
	for num in range(0, hits):
		var roll = randi_range(1, 6)
		if roll < defender.stats.save:
			wounds += 1
			
	print(defender.name + " takes " + str(wounds) + " wounds!")
	defender.take_wounds(wounds)

func _on_mouse_detection_area_mouse_entered() -> void:
	hovered = true

func _on_update_priorty_team(priorty_team: String) -> void:
	if team == priorty_team:
		team_has_priorty = true
	else:
		team_has_priorty = false

func _on_mouse_detection_area_mouse_exited() -> void:
	hovered = false

func _on_movement_preview_line_draw() -> void: #telling the movement preview line to draw a line
	if is_dragging:
		var local_start = to_local(inital_position)
		var local_current = to_local(current_position)
		line_preview.draw_line(local_start, local_current, Color.WHITE, 2, true)
		
func _on_movement_allowed(is_allowed: bool):
	movement_allowed = is_allowed

func _on_selection_allowed(is_allowed: bool):
	selectable = is_allowed
	
func on_reset_all_unit_movement_points():
	current_movement_points = max_movement_points
	
func _on_reset_all_exhausted_units():
	exhausted = false
	modulate = Color.WHITE
	
func _on_unit_target_input_event(viewport: Node, event: InputEvent, shape_idx: int, targeted_unit: Unit):
	if event.is_action_pressed("left_mouse_press"):
		print("You clicked on: ", targeted_unit.name)
		combat(targeted_unit)
		for body in targets:
				body.input_event.disconnect(_on_unit_target_input_event)
				body.input_pickable = false
				if body.exhausted == true:
					body.modulate = Color.BLUE
				else:
					body.modulate = Color.WHITE
					
func exhaust_unit():
	exhausted = true
	modulate = Color.BLUE
	

func activate(is_activated: bool):
	activated = is_activated
	if activated:
		GameplaySingleton.set_active_unit(self)
