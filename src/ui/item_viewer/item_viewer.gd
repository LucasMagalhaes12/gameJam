extends CanvasLayer

signal closed

@export var default_image: Texture2D
@export var default_text_key: String = ""
@export var default_narration: AudioStream # arraste o audio do narrador aqui quando for uma cena/item com narracao

@onready var image_rect: TextureRect = $DarkOverlay/CenterContainer/PanelContainer/MarginContainer/HBoxContainer/ItemImage
@onready var text_label: RichTextLabel = $DarkOverlay/CenterContainer/PanelContainer/MarginContainer/HBoxContainer/ItemText
@onready var narration_player: AudioStreamPlayer2D = get_node_or_null("NarrationPlayer")

var can_close: bool = false


func _ready() -> void:
	# Permite fechar a tela e manter a narracao tocando mesmo enquanto o jogo estiver pausado
	process_mode = Node.PROCESS_MODE_ALWAYS
	if narration_player != null:
		narration_player.process_mode = Node.PROCESS_MODE_ALWAYS

	_update_content()
	_play_narration()

	# Aguarda 1 frame para a tecla E que abriu o item nao fechar a janela na hora
	await get_tree().process_frame
	can_close = true


func setup(new_image: Texture2D, new_text_key: String, new_narration: AudioStream = null) -> void:
	default_image = new_image
	default_text_key = new_text_key
	if new_narration != null:
		default_narration = new_narration

	# Garante que os dados sejam aplicados mesmo se setup() for chamado antes do add_child()
	if is_node_ready():
		_update_content()
		_play_narration()


func _update_content() -> void:
	if default_image:
		image_rect.texture = default_image
	# Puxa o texto traduzido a partir da chave do arquivo CSV
	text_label.text = tr(default_text_key)


func _play_narration() -> void:
	if narration_player == null:
		return

	narration_player.stop()
	if default_narration != null:
		narration_player.stream = default_narration
		narration_player.play()


func _notification(what: int) -> void:
	# Atualiza o texto automaticamente se o idioma mudar com a janela aberta
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		text_label.text = tr(default_text_key)


func _process(_delta: float) -> void:
	if not can_close:
		return

	# Fecha ao apertar E (acao "interact") ou ESC (acao padrao "ui_cancel")
	if Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("ui_cancel"):
		close()


func close() -> void:
	can_close = false
	if narration_player != null and narration_player.playing:
		narration_player.stop()
	closed.emit()
	queue_free()
