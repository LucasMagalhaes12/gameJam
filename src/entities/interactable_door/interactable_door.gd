extends Area2D

const WORD_INPUT_SCENE: PackedScene = preload("res://src/ui/word_input/word_input.tscn")

@export var target_door: Node # opcional: se ainda quiser abrir/esconder a porta visualmente antes de trocar
@export var expected_word: String = "abertura"
@export var title_key: String = "KEY_DOOR_LV_TITLE"
@export var placeholder_key: String = "KEY_WORD_PLACEHOLDER"
@export var wrong_word_key: String = "INPUT_DOOR_LV_TIP"
@export var prompt_key: String = "KEY_DOOR_INTERACT"

@export var success_sound: AudioStream # arraste o arquivo de som (.wav / .ogg / .mp3) aqui no Inspetor
@export_file("*.tscn") var next_scene_path: String = "" # selecione a cena da proxima fase (ex.: res://src/levels/level2.tscn)
@export var wait_for_sound: bool = false # se true, aguarda o som terminar antes de iniciar a transicao

@onready var prompt_label: Label = get_node_or_null("PromptLabel")
@onready var sfx_player: AudioStreamPlayer = get_node_or_null("SuccessSfx")

var is_player_nearby: bool = false
var active_input: CanvasLayer = null
var door_unlocked: bool = false
var is_transitioning: bool = false


func _ready() -> void:
	# Garante que o som e a transicao funcionem mesmo se a cena estiver em contexto pausado
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Cria um AudioStreamPlayer automaticamente caso nao exista um no filho chamado SuccessSfx
	if sfx_player == null:
		sfx_player = AudioStreamPlayer.new()
		sfx_player.name = "SuccessSfx"
		sfx_player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(sfx_player)
	
	if success_sound != null:
		sfx_player.stream = success_sound
	
	if prompt_label != null:
		prompt_label.text = tr(prompt_key)
		prompt_label.visible = false
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and prompt_label != null:
		prompt_label.text = tr(prompt_key)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "Player":
		is_player_nearby = true
		if not door_unlocked and not is_transitioning and prompt_label != null:
			prompt_label.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "Player":
		is_player_nearby = false
		if prompt_label != null:
			prompt_label.visible = false


func _process(_delta: float) -> void:
	if door_unlocked or is_transitioning:
		return
	
	if is_player_nearby and active_input == null and Input.is_action_just_pressed("interact"):
		open_word_input()


func open_word_input() -> void:
	if prompt_label != null:
		prompt_label.visible = false
	
	active_input = WORD_INPUT_SCENE.instantiate()
	active_input.setup(expected_word, title_key, placeholder_key, wrong_word_key)
	
	get_tree().paused = true
	active_input.word_submitted.connect(_on_word_submitted)
	active_input.closed.connect(_on_input_closed)
	
	get_tree().current_scene.add_child(active_input)


func _on_word_submitted(_entered_word: String, is_correct: bool) -> void:
	if not is_correct or is_transitioning:
		return
	
	door_unlocked = true
	is_transitioning = true
	
	# Abre a porta fisica caso ainda exista uma referenciada
	if target_door != null and target_door.has_method("open_door"):
		target_door.call("open_door")
	
	# Fecha a janela da senha se ainda estiver aberta e despausa antes de trocar de fase
	if active_input != null and is_instance_valid(active_input):
		active_input.queue_free()
		active_input = null
	get_tree().paused = false
	
	# Toca o som de acerto
	if success_sound != null:
		sfx_player.stream = success_sound
		sfx_player.play()
		if wait_for_sound:
			await sfx_player.finished
	
	_go_to_next_level()


func _go_to_next_level() -> void:
	if next_scene_path.is_empty():
		push_warning("Next Scene Path nao foi definido no Inspetor.")
		is_transitioning = false
		return
	
	var transition := _find_global_transition()
	if transition != null:
		# Adapta ao metodo existente no seu autoload/singleton de transicao
		if transition.has_method("change_scene"):
			transition.call("change_scene", next_scene_path)
			return
		elif transition.has_method("transition_to"):
			transition.call("transition_to", next_scene_path)
			return
		elif transition.has_method("fade_to_scene"):
			transition.call("fade_to_scene", next_scene_path)
			return
	
	# Fallback padrao caso nao haja metodo compativel no singleton
	get_tree().change_scene_to_file(next_scene_path)


func _find_global_transition() -> Node:
	# Procura nos autoloads registrados na raiz (/root) por um no de transicao
	var root := get_tree().root
	for child in root.get_children():
		var lower_name := child.name.to_lower()
		if "transition" in lower_name or "fade" in lower_name or "scene_manager" in lower_name:
			return child
	return null


func _on_input_closed() -> void:
	get_tree().paused = false
	await get_tree().process_frame
	active_input = null
	
	if not door_unlocked and not is_transitioning and prompt_label != null:
		prompt_label.visible = is_player_nearby
