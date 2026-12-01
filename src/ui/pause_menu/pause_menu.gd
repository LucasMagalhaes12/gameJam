extends CanvasLayer

@export_file("*.tscn") var main_menu_path: String = "res://src/ui/menus/main_menu/main_menu.tscn"
@export var use_scene_transition: bool = true

@onready var root: Control = $Root
@onready var resume_button: Button = $Root/Panel/VBoxContainer/ResumeButton
@onready var menu_button: Button = $Root/Panel/VBoxContainer/MenuButton
@onready var quit_button: Button = $Root/Panel/VBoxContainer/QuitButton

var _is_open: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root.visible = false
	_is_open = false

	resume_button.pressed.connect(resume_game)
	menu_button.pressed.connect(return_to_menu)
	quit_button.pressed.connect(quit_game)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or event.is_echo():
		return

	if _is_open:
		get_viewport().set_input_as_handled()
		resume_game()
		return

	if _has_open_modal():
		return

	get_viewport().set_input_as_handled()
	open_pause()


func _has_open_modal() -> bool:
	for node in get_tree().get_nodes_in_group("modal_ui"):
		if _is_node_actually_open(node):
			return true

	var current_scene := get_tree().current_scene
	if current_scene != null and _any_modal_visible_in(current_scene):
		return true

	for child in get_tree().root.get_children():
		if child == self or child == current_scene:
			continue
		if _any_modal_visible_in(child):
			return true

	return false


func _is_node_actually_open(node: Node) -> bool:
	if node == null or not is_instance_valid(node):
		return false

	if node is CanvasItem:
		return (node as CanvasItem).is_visible_in_tree()

	if node is CanvasLayer:
		if not (node as CanvasLayer).visible:
			return false
		for child in node.get_children():
			if child is CanvasItem and (child as CanvasItem).is_visible_in_tree():
				return true
		return false

	if node is Window:
		return (node as Window).visible

	return false


func _any_modal_visible_in(node: Node) -> bool:
	if node == self:
		return false

	var lower_name := node.name.to_lower()
	var script_path := ""
	if node.get_script() != null:
		script_path = (node.get_script() as Script).resource_path.to_lower()

	var is_modal_match := (
		"item_viewer" in lower_name
		or "itemviewer" in lower_name
		or "item_viewer" in script_path
		or "word_input" in lower_name
		or "wordinput" in lower_name
		or "word_input" in script_path
	)

	if is_modal_match and _is_node_actually_open(node):
		return true

	for child in node.get_children():
		if _any_modal_visible_in(child):
			return true

	return false


func open_pause() -> void:
	if _is_open:
		return
	_is_open = true
	root.visible = true
	get_tree().paused = true
	resume_button.grab_focus()


func resume_game() -> void:
	if not _is_open:
		return
	_is_open = false
	root.visible = false
	get_tree().paused = false


func return_to_menu() -> void:
	get_tree().paused = false
	_is_open = false
	root.visible = false
	if main_menu_path.is_empty():
		return
	if use_scene_transition and has_node("/root/SceneTransition"):
		get_node("/root/SceneTransition").change_scene(main_menu_path)
	else:
		get_tree().change_scene_to_file(main_menu_path)


func quit_game() -> void:
	get_tree().paused = false
	get_tree().quit()
