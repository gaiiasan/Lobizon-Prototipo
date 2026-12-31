extends CharacterBody2D

# ==================================================
# 1. REFERENCIAS GENERALES
# ==================================================

# Referencias a nodos visuales y de funcionamiento del jefe.
# Adaptar las rutas según la estructura de cada escena.

@onready var sprite = $Sprite
@onready var spawn_point = $SpawnPoint

# Globo de diálogo sobre el jefe (si corresponde).
@onready var globo_dialogo = $Dialogo
@onready var label_dialogo = $Dialogo/Label

# Estados generales del encuentro.
var encuentro_iniciado := false
var derrota_activa := false

@export var iniciar_automaticamente := true


# ==================================================
# 2. DIÁLOGO CINEMÁTICO
# ==================================================

# Referencias a la interfaz de diálogo.
# Adaptar las rutas según la escena de cada jefe.

var dialogo_activo := false
@onready var panel_dialogoC = $CanvasLayer/DialogoNPC
@onready var label_dialogoC = $CanvasLayer/DialogoNPC/HBoxContainer/VBoxContainer/Label2

# Diálogos narrativos del jefe.
# Reemplazar los textos según su personalidad e historia.
# Pueden incluir presentación, contexto y despedida.

var dialogos: Array[String] = [
	"Diálogo inicial...",
	"Diálogo durante el encuentro...",
    "Diálogo final..."
]

var indice_dialogo := 0


# ==================================================
# 3. VIDA Y DERROTA
# ==================================================

# Referencia al componente de vida del jefe.
# Se encarga de recibir daño y detectar la muerte.

@onready var entidad: Entidad = $Entidad

# Barra de vida del jefe.
# Adaptar el nombre y la ruta según la interfaz utilizada.

@onready var vida_boss: ProgressBar = $"CanvasLayer/BossBar/ProgressBar"


# ==================================================
# 4. VARIABLES DE ATAQUES
# ==================================================

# Colocar acá las variables exportadas que necesiten
# los ataques del jefe: velocidad, daño, duración,
# distancia, tiempo de anticipación, etc.

var posicion_inicial: Vector2

# Ejemplo:
# @export var velocidad_ataque := 300.0
# @export var danio_ataque := 20.0


# Referencias a áreas de daño, hitboxes y otros nodos.
# Agregar únicamente los que necesite este jefe.

# Ejemplo:
# @onready var zona_danio: Area2D = $ZonaDeDanio

# Registrar jugadores golpeados si un ataque necesita
# evitar que el mismo jugador reciba daño repetidamente.

# var jugadores_golpeados: Array[Node] = []


# ==================================================
# 5. INICIALIZACIÓN
# ==================================================

func _ready() -> void:
	# Configurar el procesamiento del jefe.
	process_mode = Node.PROCESS_MODE_ALWAYS
	spawn_point.process_mode = Node.PROCESS_MODE_PAUSABLE

	# Conectar señales del componente de vida.
	entidad.entidad_muerta.connect(morir)
	entidad.vida_cambiada.connect(actualizar_vida)

	# Inicializar la barra de vida.
	vida_boss.max_value = entidad.vida_maxima
	vida_boss.value = entidad.vida_actual

	# Configurar elementos visuales.
	globo_dialogo.hide()
	panel_dialogoC.hide()

	# Guardar la posición inicial del jefe.
	posicion_inicial = global_position

	# Desactivar elementos de combate hasta que sean necesarios.
	# Adaptar según los nodos que tenga cada jefe.
	if spawn_point:
		spawn_point.active = false

	# Configurar áreas de daño.
	# Agregar acá las hitboxes que necesiten inicializarse desactivadas.
	# zona_danio.monitoring = false
	# zona_danio.visible = false

	# Iniciar el encuentro automáticamente si corresponde.
	# Si depende de un evento externo, dejarlo desactivado.
	if iniciar_automaticamente:
		activar_encuentro()


func _process(_delta: float) -> void:
	# Detectar la interacción del jugador durante diálogos cinemáticos.
	if dialogo_activo:
		if Input.is_action_just_pressed("interactuar"):
			avanzar_dialogo()

# ==================================================
# 6. VIDA Y ACTUALIZACIÓN DE INTERFAZ
# ==================================================

func actualizar_vida(vida_actual, vida_maxima):
	# Actualizar el vaLor máximo y actual de la barra de vida.
	vida_boss.max_value = vida_maxima
	vida_boss.value = vida_actual


func recibir_danio(cantidad: float):
	# Enviar el daño recibido al componente Entidad.
	entidad.recibir_danio(cantidad)


# ==================================================
# 7. INICIO DEL ENCUENTRO
# ==================================================

func activar_encuentro():
	if encuentro_iniciado:
		return

	encuentro_iniciado = true

	# Iniciar diálogo de presentación, si corresponde.
	iniciar_dialogo()
	
	# Luego comenzar la secuencia de combate.


func iniciar_combate():
	$"CanvasLayer/BossBar".show()   # Mostrar la barra de vida.
	
	# Reproducir diálogo de inicio.
	await dialogo("¡¿TODAVÍA SIGUEN ACÁ?! ¡QUÉ INSISTENTES!", 2.0)
	await dialogo("¡A VER CUÁNTO LES DURA ESA VALENTÍA!", 2.0)
	
	
	# Ejecutar los ataques y patrones del jefe.
	# PRIMER ATAQUE: ______
	await ataque_1()

	await get_tree().create_timer(3.2, false).timeout
	await dialogo("¡JA! ¿ESO ES TODO LO QUE PUEDEN HACER?", 2.0)

	# SEGUNDO ATAQUE: ______
	await get_tree().create_timer(1.0, false).timeout
	await ataque_2()

	await get_tree().create_timer(3.2, false).timeout
	await dialogo("¡DEJEN DE CORRETEAR Y ENFRÉNTENME DE UNA VEZ!", 2.0)

	# TERCER ATAQUE: ______
	await get_tree().create_timer(1.0, false).timeout
	await ataque_3()

	# FIN DE LA SECUENCIA
	await get_tree().create_timer(2.0, false).timeout
	await dialogo("¡ARGH! ¡DEJEN DE ENTROMETERSE! ¡ESE CACHORRO VIENE CONMIGO!", 2.0)
	
	
	pass


# ==================================================
# 8. ATAQUES Y PATRONES
# ==================================================

# Cada jefe debe tener sus propios ataques.
#
# Recomendación:
# - Crear una función por ataque.
# - Configurar el patrón de proyectiles correspondiente.
# - Activar y desactivar las áreas de daño cuando sea necesario.
# - Comprobar colisiones con ambos jugadores.
# - Esperar entre fases para dar tiempo de reacción.
#
# Cada jefe debe contar como mínimo con:
# 3 ataques diferentes y 2 patrones de proyectiles.


func ataque_1():
	# Implementar primer ataque.
	spawn_point.auto_pattern_id = "PatternAtaque1"
	
	#inicio de las balas
	# Reactivar el SpawnPoint
	spawn_point.active = true
	spawn_point.can_respawn = true
	spawn_point.set_physics_process(true)
	
	await get_tree().create_timer(1.0).timeout
	
	spawn_point.active = false
	await get_tree().process_frame
	
	pass


func ataque_2():
	# Implementar segundo ataque.
	pass


func ataque_3():
	# Implementar tercer ataque.
	pass


# ==================================================
# 9. DIÁLOGOS DURANTE EL COMBATE
# ==================================================

func dialogo(frase: String, duracion: float):
	# Mostrar una frase sobre el jefe durante el combate.
	
	if not is_instance_valid(globo_dialogo):
		return

	label_dialogo.text = frase
	globo_dialogo.show()
	
	# Esperar la duración indicada y ocultar el globo.
	await get_tree().create_timer(duracion).timeout
	globo_dialogo.hide()


# ==================================================
# 10. DIÁLOGO CINEMÁTICO
# ==================================================

func iniciar_dialogo():
	dialogo_activo = true # Activar el estado de diálogo.
	get_tree().paused = true # Pausar el juego.
	indice_dialogo = 0
	
	# Mostrar el panel y el primer texto.
	panel_dialogoC.show()
	mostrar_dialogo()


func mostrar_dialogo():
	# Mostrar el texto correspondiente al índice actual.
	if indice_dialogo < dialogos.size():
		label_dialogoC.text = dialogos[indice_dialogo]
	else:
		# Si no quedan diálogos, terminar la secuencia.
		terminar_dialogo() 


func avanzar_dialogo():
	# Avanzar al siguiente texto cuando el jugador interactúa.
	indice_dialogo += 1
	mostrar_dialogo()


func terminar_dialogo():
	dialogo_activo = false
	panel_dialogoC.hide() # Ocultar el panel.

	# Reanudar el juego.
	get_tree().paused = false

	if derrota_activa:
		# Si el jefe fue derrotado, continuar con la secuencia de derrota.
		queue_free()
	else:
		# Si es el diálogo inicial, comenzar el combate.
		print("Misión iniciada: Derrota a ______")
		iniciar_combate()


# ==================================================
# 11. MUERTE Y DERROTA DEL JEFE
# ==================================================


func morir() -> void:
	# Evitar ejecutar la derrota más de una vez.
	if derrota_activa:
		return

	derrota_activa = true
	velocity = Vector2.ZERO

	# Detener y limpiar los ataques del jefe.
	# Desactivar hitboxes y patrones activos.
	# Reiniciar el sistema de spawning.
	Spawning.reset()

	# Ocultar la barra de vida.
	$"CanvasLayer/BossBar".hide()

	# Preparar los diálogos de derrota.
	dialogos = [
		"¡NO...! ¡¿Cómo pudieron derrotarme ustedes?!",
		"¡Ese cachorro tenía que venir conmigo...! ¡Sus hermanos lo necesitan!",
		"¡No entienden nada! ¡El amuleto no es suyo...! ¡Pertenece a nuestra familia!",
        "¡Esto no termina acá...! ¡Los otros no van a quedarse de brazos cruzados!"
	]

	# Reiniciar el índice y mostrar el diálogo de derrota.
	indice_dialogo = 0
	await iniciar_dialogo()

	# El diálogo terminó: finalizar el encuentro.
	print("Jefe derrotado: ______")

	# Avisar al sistema de capítulos que el jefe fue derrotado.
	# TODO: conectar con ChapterFlow.

	# Liberar la escena si corresponde.
	# queue_free()
