@tool
extends Node2D

@export var circle_color: Color = Color(1.0, 1.0, 1.0, 0.9):
	set(value):
		circle_color = value
		queue_redraw()

@export_range(1.0, 128.0, 0.5) var base_radius: float = 6.0:
	set(value):
		base_radius = value
		queue_redraw()

@export_range(0.0, 64.0, 0.5) var pulse_amplitude: float = 2.0:
	set(value):
		pulse_amplitude = value
		queue_redraw()

@export_range(0.1, 20.0, 0.1) var pulse_speed: float = 4.0

var _time: float = 0.0


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	_time += delta * pulse_speed
	queue_redraw()


func _draw() -> void:
	var current_radius: float = maxf(0.5, base_radius + sin(_time) * pulse_amplitude)
	draw_circle(Vector2.ZERO, current_radius, circle_color)
