@tool
extends Area2D

const ITEM_VIEWER_SCENE: PackedScene = preload("res://src/ui/item_viewer/item_viewer.tscn")

@export var world_texture: Texture2D:
	set(value):
		world_texture = value
		if is_node_ready() and texture_rect != null:
			texture_rect.texture = world_texture

@export var item_image: Texture2D
@export var item_text_key: String = ""
@export var prompt_key: String = "KEY_PROMPT_INTERACT"
@export var narration_audio: AudioStream

@onready var texture_rect: TextureRect = get_node_or_null("TextureRect")
@onready var prompt_label: Label = get_node_or_null("PromptLabel")

var is_player_nearby: bool = false
var active_viewer: CanvasLayer = null


func _ready() -> void:
	# Aplica a textura no TextureRect caso tenha sido definida no Inspetor
	if world_texture != null and texture_rect != null:
		texture_rect.texture = world_texture

	# Evita executar a logica de jogo dentro do editor do Godot
	if Engine.is_editor_hint():
		return

	# Traduz a chave do aviso e garante que comece oculto
	if prompt_label != null:
		prompt_label.text = tr(prompt_key)
		prompt_label.visible = false

	# Conecta os sinais de entrada e saida da area de interacao
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _notification(what: int) -> void:
	if Engine.is_editor_hint():
		return

	# Atualiza o texto do aviso caso o jogador troque o idioma durante a fase
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and prompt_label != null:
		prompt_label.text = tr(prompt_key)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "Player":
		is_player_nearby = true
		if prompt_label != null:
			prompt_label.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "Player":
		is_player_nearby = false
		if prompt_label != null:
			prompt_label.visible = false


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return

	if is_player_nearby and active_viewer == null and Input.is_action_just_pressed("interact"):
		open_inspection()


func open_inspection() -> void:
	# Oculta o prompt enquanto a janela de leitura estiver aberta
	if prompt_label != null:
		prompt_label.visible = false

	active_viewer = ITEM_VIEWER_SCENE.instantiate()
	active_viewer.setup(item_image, item_text_key, narration_audio)

	get_tree().paused = true
	active_viewer.closed.connect(_on_inspection_closed)

	get_tree().current_scene.add_child(active_viewer)


func _on_inspection_closed() -> void:
	get_tree().paused = false

	# Aguarda 1 frame para o mesmo aperto de E que fechou a janela nao reabrir o item
	await get_tree().process_frame

	active_viewer = null
	if prompt_label != null:
		prompt_label.visible = is_player_nearby
