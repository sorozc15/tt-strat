extends Node2D

var should_draw_range: bool = false
var range_radius: float = 0.0
var circle_color: Color = Color(1,0,0,0.15)
var border_color: Color = Color(1,0,0,0.6)

func _draw() -> void:
	if should_draw_range and range_radius > 0:
		draw_circle(Vector2.ZERO, range_radius, circle_color)
		draw_arc(Vector2.ZERO, range_radius, 0, TAU, 64, border_color, 2.0, true)
		
func update_range_preview(is_visible: bool, radius: float) -> void:
	should_draw_range = is_visible
	range_radius = radius
	queue_redraw()
