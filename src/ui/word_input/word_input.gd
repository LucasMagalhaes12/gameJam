extends CanvasLayer

signal word_submitted(entered_word: String, is_correct: bool)
signal closed

@export var expected_word: String = ""
@export var case_sensitive: bool = false
@export var title_key: String = ""
@export var placeholder_key: String = ""
@export var wrong_word_key: String = ""
@export var close_on_success: bool = true

@onready var title_label: Label = $DarkOverlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/TitleLabel
@onready var word_input: LineEdit = $DarkOverlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/WordLineEdit
@onready var feedback_label: Label = $DarkOverlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/FeedbackLabel

var can_close: bool = false


func _ready() -> void:
	# Permite digitar e fechar mesmo com a arvore do jogo pausada
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	_apply_translations()
	feedback_label.text = ""
	
	word_input.text_submitted.connect(_on_text_submitted)
	
	# Da foco automatico ao campo de texto assim que a cena abre
	word_input.grab_focus()
	
	# Aguarda 1 frame para a tecla que abriu a cena nao disparar fechamento imediato
	await get_tree().process_frame
	can_close = true


func setup(p_expected_word: String, p_title_key: String = "", p_placeholder_key: String = "", p_wrong_word_key: String = "") -> void:
	expected_word = p_expected_word
	if p_title_key != "":
		title_key = p_title_key
	if p_placeholder_key != "":
		placeholder_key = p_placeholder_key
	if p_wrong_word_key != "":
		wrong_word_key = p_wrong_word_key
	
	if is_node_ready():
		_apply_translations()


func _apply_translations() -> void:
	if title_key != "":
		title_label.text = tr(title_key)
	if placeholder_key != "":
		word_input.placeholder_text = tr(placeholder_key)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_apply_translations()


func _on_text_submitted(new_text: String) -> void:
	var typed := new_text.strip_edges()
	if typed.is_empty():
		return
	
	var target := expected_word.strip_edges()
	var is_match := false
	
	if expected_word.is_empty():
		# Se nao houver palavra esperada fixa, aceita qualquer palavra enviada
		is_match = true
	elif case_sensitive:
		is_match = typed == target
	else:
		is_match = typed.to_lower() == target.to_lower()
	
	word_submitted.emit(typed, is_match)
	
	if is_match:
		if close_on_success:
			close()
	else:
		if wrong_word_key != "":
			feedback_label.text = tr(wrong_word_key)
		else:
			feedback_label.text = "Palavra incorreta."
		word_input.clear()
		word_input.grab_focus()


func _process(_delta: float) -> void:
	if not can_close:
		return
	
	# Fecha ao apertar ESC (ui_cancel)
	if Input.is_action_just_pressed("ui_cancel"):
		close()


func close() -> void:
	can_close = false
	closed.emit()
	queue_free()
