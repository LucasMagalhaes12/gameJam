extends Control

@export var images: Array[Texture2D] = []
@export_range(0.2, 30.0, 0.1) var hold_time: float = 3.0
@export_range(0.05, 5.0, 0.05) var fade_duration: float = 0.8
@export var loop_images: bool = true
@export var finish_action: String = "none" # "none", "hide", ou "next_scene"
@export_file("*.tscn") var next_scene_path: String = ""

@onready var back_rect: TextureRect = $BackImage
@onready var front_rect: TextureRect = $FrontImage

var _current_index: int = 0
var _active_tween: Tween = null
var _is_running: bool = false


func _ready() -> void:
	AudioManager.play_intro()
	back_rect.modulate.a = 0.0
	front_rect.modulate.a = 0.0

	if images.is_empty():
		return

	start_slideshow()


func start_slideshow() -> void:
	if images.is_empty():
		return

	_kill_tween()
	_current_index = 0
	_is_running = true

	front_rect.texture = images[0]
	front_rect.modulate.a = 1.0
	back_rect.modulate.a = 0.0

	_schedule_next()


func _schedule_next() -> void:
	if not _is_running or images.size() <= 1:
		return

	_kill_tween()
	_active_tween = create_tween()
	_active_tween.tween_interval(hold_time)
	_active_tween.tween_callback(_step_next_image)


func _step_next_image() -> void:
	if not _is_running:
		return

	var next_index := _current_index + 1
	if next_index >= images.size():
		if loop_images:
			next_index = 0
		else:
			_on_finished()
			return

	_transition_to(images[next_index], next_index)


func _transition_to(next_texture: Texture2D, next_index: int) -> void:
	if next_texture == null:
		_current_index = next_index
		_schedule_next()
		return

	# Coloca a proxima imagem atras e faz o fade-out da atual para revelar com suavidade
	back_rect.texture = next_texture
	back_rect.modulate.a = 1.0

	_kill_tween()
	_active_tween = create_tween()
	_active_tween.set_trans(Tween.TRANS_SINE)
	_active_tween.set_ease(Tween.EASE_IN_OUT)
	_active_tween.tween_property(front_rect, "modulate:a", 0.0, fade_duration)
	_active_tween.tween_callback(_finish_transition.bind(next_texture, next_index))


func _finish_transition(next_texture: Texture2D, next_index: int) -> void:
	front_rect.texture = next_texture
	front_rect.modulate.a = 1.0
	back_rect.modulate.a = 0.0
	_current_index = next_index
	_schedule_next()


func _on_finished() -> void:
	_is_running = false
	match finish_action:
		"hide":
			visible = false
		"next_scene":
			if not next_scene_path.is_empty():
				get_tree().change_scene_to_file(next_scene_path)


func _kill_tween() -> void:
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
		_active_tween = null








#func _ready() -> void:
	#pass
#
#func _input(event: InputEvent) -> void:
	#if event is InputEventKey or event is InputEventMouseButton:
		#if event.is_pressed() and not event.is_echo():
			#_go_to_next_scene()
#
#
#func _go_to_next_scene() -> void:
	#set_process_input(false)
	#SceneTransition.change_scene("res://src/levels/level1/level1.tscn")
	##get_tree().change_scene_to_file("res://src/levels/level_1.tscn")
