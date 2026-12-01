extends Node2D

@onready var mapa: TextureRect = $TextureRect
@onready var camera: Camera2D = $Player/Camera2D

func _ready() -> void:
	AudioManager.stop_intro()
	var limites := mapa.get_rect()
	camera.limit_left = int(limites.position.x)
	camera.limit_top = int(limites.position.y)
	camera.limit_right = int(limites.end.x)
	camera.limit_bottom = int(limites.end.y)
