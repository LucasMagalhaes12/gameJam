extends Control

func _ready() -> void:
	pass # Replace with function body.

func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouseButton:
		if event.is_pressed() and not event.is_echo():
			_go_to_next_scene()

func _go_to_next_scene() -> void:
	set_process_input(false)
	AudioManager.play_click()
	SceneTransition.change_scene("res://src/ui/menus/main_menu/main_menu.tscn")
