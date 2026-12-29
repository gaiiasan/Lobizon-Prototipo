
extends Node

@export_group("Campaign")
@export var start_campaign_on_ready: bool = false

@onready var chapter_flow = $Systems/ChapterFlow
@onready var chapter_transition = $TransitionLayer/ChapterTransition
@onready var level_root: Node2D = $World/LevelRoot

var current_level: Node = null


func _ready() -> void:
	# Conectar los sistemas de progresión.
	chapter_flow.chapter_requested.connect(_on_chapter_requested)
	chapter_flow.campaign_finished.connect(_on_campaign_finished)

	# Iniciar la campaña solamente si está habilitado.
	if start_campaign_on_ready:
		chapter_flow.start_campaign()



func _on_chapter_requested(data: ChapterData) -> void:
	if data == null:
		push_warning("MainGame: Se recibió un capítulo vacío.")
		return

	if data.chapter_scene == null:
		push_warning("MainGame: El capítulo no tiene una escena asignada.")
		return

	await chapter_transition.play_transition(data)

	load_level(data.chapter_scene)

	# Darle un frame al motor para incorporar el nivel.
	await get_tree().process_frame

	chapter_transition.reveal_level()



func load_level(level_scene: PackedScene) -> void:
	if level_scene == null:
		push_warning("MainGame: No se puede cargar una escena vacía.")
		return

	# Eliminar el nivel anterior.
	if current_level != null and is_instance_valid(current_level):
		level_root.remove_child(current_level)
		current_level.queue_free()

	# Instanciar el nuevo nivel.
	current_level = level_scene.instantiate()
	level_root.add_child(current_level)

	print("Nivel cargado: ", level_scene.resource_path)


func _on_campaign_finished() -> void:
	print("Campaña finalizada.")
