
extends Node

@export_group("Campaign")
@export var start_campaign_on_ready: bool = false

@onready var camara = $Camera2D
@onready var colisiones_camara = $Camera2D/StaticBody2D
var formas_colision_camara: Array[CollisionShape2D] = []

@onready var chapter_flow = $Systems/ChapterFlow
@onready var chapter_transition = $TransitionLayer/ChapterTransition
@onready var level_root: Node2D = $World/LevelRoot

@onready var hud = $HUD/Hud
@onready var oscuridad: ColorRect = $LocuraEfecto/ColorRect
@onready var boton_siguiente = $DebugLayer/BotonSiguienteCapitulo

@onready var jugador = $World/EntityRoot/Jugador
@onready var jugador2 = $World/EntityRoot/Jugador2

@onready var entidad_hermano = $World/EntityRoot/Jugador/Entidad
@onready var entidad_lobizon = $World/EntityRoot/Jugador2/Entidad

var current_level: Node = null

func _ready() -> void:
	formas_colision_camara.clear()

	for hijo in colisiones_camara.get_children():
		if hijo is CollisionShape2D:
			formas_colision_camara.append(hijo)
	
	# Botón temporal de testing.
	boton_siguiente.focus_mode = Control.FOCUS_NONE
	boton_siguiente.pressed.connect(_probar_siguiente_capitulo)

	# Vida de los jugadores.
	entidad_hermano.vida_cambiada.connect(hud.actualizar_vida_hermano)
	entidad_lobizon.vida_cambiada.connect(hud.actualizar_vida_lobizon)

	# Locura del Lobizón.
	jugador2.locura_actualizada.connect(hud.actualizar_locura)
	jugador2.locura_iniciada.connect(activar_efecto_locura)

	# Inicializar HUD.
	hud.actualizar_vida_hermano(
		entidad_hermano.vida_actual,
		entidad_hermano.vida_maxima
	)
	hud.actualizar_vida_lobizon(
		entidad_lobizon.vida_actual,
		entidad_lobizon.vida_maxima
	)
	hud.actualizar_locura(
		jugador2.locura_actual,
		jugador2.locura_maxima
	)

	# Conectar progresión UNA sola vez.
	chapter_flow.chapter_requested.connect(_on_chapter_requested)
	chapter_flow.campaign_finished.connect(_on_campaign_finished)

	if start_campaign_on_ready:
		chapter_flow.start_campaign()

func _probar_siguiente_capitulo():
	print("BOTON PRESIONADO")
	chapter_flow.advance_to_next()

func activar_efecto_locura():
	oscuridad.visible = true
	oscuridad.color.a = 0.0

	var tween = create_tween()
	tween.tween_property(oscuridad, "color:a", 0.6, 3.0)


func _on_chapter_requested(data: ChapterData) -> void:
	if data == null:
		push_warning("MainGame: Se recibió un capítulo vacío.")
		return

	if data.chapter_scene == null:
		push_warning("MainGame: El capítulo no tiene una escena asignada.")
		return

	# Detener cámara y comenzar transición.
	camara.detener_seguimiento()

	await chapter_transition.play_transition(data)

	# Desactivar colisiones.
	await activar_colisiones_camara(false)

	# Cargar capítulo.
	load_level(data.chapter_scene)

	await get_tree().process_frame

	# Ubicar jugadores.
	_ubicar_jugadores_en_spawn()

	# Sincronizar cámara con las nuevas posiciones.
	camara.iniciar_seguimiento()

	await get_tree().physics_frame

	# Reactivar colisiones.
	await activar_colisiones_camara(true)

	await chapter_transition.reveal_level()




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
	
func _ubicar_jugadores_en_spawn() -> void:
	print("=== SISTEMA DE SPAWN ===")

	print("Cantidad de niveles en LevelRoot: ", level_root.get_child_count())

	if level_root.get_child_count() == 0:
		print("ERROR: No hay ningún nivel cargado.")
		return

	var nivel_actual = level_root.get_child(0)
	print("Nivel actual: ", nivel_actual.name)

	var puntos_spawn = nivel_actual.get_node_or_null("SpawnPuntos")

	if puntos_spawn == null:
		print("ERROR: No se encontró PuntosDeSpawn.")
		return

	print("Puntos de spawn encontrados.")

	var spawn_hermano = puntos_spawn.get_node_or_null("HermanoMayor")
	var spawn_lobizon = puntos_spawn.get_node_or_null("Lobizon")

	print("Spawn hermano: ", spawn_hermano)
	print("Spawn lobizon: ", spawn_lobizon)

	if spawn_hermano != null:
		print("Posición hermano: ", spawn_hermano.global_position)
		$World/EntityRoot/Jugador.global_position = spawn_hermano.global_position

	if spawn_lobizon != null:
		print("Posición lobizon: ", spawn_lobizon.global_position)
		$World/EntityRoot/Jugador2.global_position = spawn_lobizon.global_position

	print("Posición final jugador 1: ", $World/EntityRoot/Jugador.global_position)
	print("Posición final jugador 2: ", $World/EntityRoot/Jugador2.global_position)

# problemitas ocn la camara y sus colisioens
func activar_colisiones_camara(activar: bool) -> void:
	for forma in formas_colision_camara:
		forma.set_deferred("disabled", not activar)

	await get_tree().physics_frame
