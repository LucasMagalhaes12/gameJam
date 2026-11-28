extends StaticBody2D

@export var remove_on_open: bool = false

@onready var collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	# Permite abrir a porta mesmo se a arvore do jogo estiver pausada
	process_mode = Node.PROCESS_MODE_ALWAYS


func open_door() -> void:
	if remove_on_open:
		queue_free()
		return
	
	# Desativa a colisao para liberar a passagem e esconde a porta
	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)
	visible = false
