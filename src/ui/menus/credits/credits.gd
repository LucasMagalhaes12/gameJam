extends Control

@onready var credits_label: RichTextLabel = $Background/CenterContainer/RichTextLabel
@export_file("*.tscn") var main_menu_path: String = "res://src/ui/menus/main_menu/main_menu.tscn"

var _just_clicked_link: bool = false
var _is_exiting: bool = false


func _ready() -> void:
	credits_label.bbcode_enabled = true
	credits_label.meta_clicked.connect(_on_credits_meta_clicked)


func _on_credits_meta_clicked(meta: Variant) -> void:
	_just_clicked_link = true
	var url := str(meta)
	if url.begins_with("http://") or url.begins_with("https://"):
		OS.shell_open(url)
	await get_tree().process_frame
	await get_tree().process_frame
	_just_clicked_link = false


func _input(event: InputEvent) -> void:
	if _is_exiting:
		return

	if event.is_action_pressed("ui_cancel"):
		_go_to_menu()
		return

	# Verifica ao SOLTAR o clique (not event.pressed), que e quando o RichTextLabel dispara meta_clicked
	if event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		await get_tree().process_frame
		await get_tree().process_frame
		if not _just_clicked_link and not _is_exiting:
			_go_to_menu()


func _go_to_menu() -> void:
	if _is_exiting or main_menu_path.is_empty():
		return
	_is_exiting = true
	get_tree().change_scene_to_file(main_menu_path)
