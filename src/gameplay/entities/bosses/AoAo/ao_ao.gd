extends CharacterBody2D

# generales
@onready var sprite = $Sprite
@onready var spawn_point = $SpawnPoint
@onready var globo_dialogo = $Dialogo
@onready var label_dialogo = $Dialogo/Label
var encuentro_iniciado := false
var derrota_activa := false

# dialgoo cinematico
var dialogo_activo := false
@onready var panel_dialogoC = $CanvasLayer/DialogoNPC
@onready var label_dialogoC = $CanvasLayer/DialogoNPC/HBoxContainer/VBoxContainer/Label2

var dialogos: Array[String] = [
	"Vaya, vaya... Así que este es el cachorro que tanto buscan.",
	"Hijo de Tau y Kerana. Tu lugar está con ellos... y con tus hermanos. No acá, entre humanos.",
	"El amuleto que buscaban... Qué descuidados fueron al dejarlo atrás. Ahora me pertenece.",
	"Vas a volver conmigo, Lobizón. Tus padres y tus hermanos te esperan.",
    "¿Te negás? Entonces voy a terminar lo que empezaron los humanos. Esta vez, no voy a fallar."
]

var indice_dialogo := 0

#refes de meurte
@onready var entidad: Entidad = $Entidad
@onready var vida_boss_aoao: ProgressBar = $"CanvasLayer/AoAo-BossBar/ProgressBar"

#dash
@export var velocidad_anticipacion := 70.0
@export var velocidad_dash := 600.0
@export var duracion_anticipacion := 0.8
@export var duracion_dash := 0.5
@onready var zona_danio: Area2D = $ZonaDeDanio
@export var danio_estampida := 40.0

var jugadores_golpeados: Array[Node] = []

var posicion_inicial: Vector2

func _ready():
	activar_encuentro()
	process_mode = Node.PROCESS_MODE_ALWAYS
	var aoao = get_tree().get_first_node_in_group("aoao")
	
	if aoao:
		var entidad3: Entidad = $Entidad
		vida_boss_aoao.max_value = entidad3.vida_maxima
		vida_boss_aoao.value = entidad3.vida_actual
		entidad3.vida_cambiada.connect(actualizar_vida_aoao)
		
	zona_danio.monitoring = false
	zona_danio.visible = false
	entidad.entidad_muerta.connect(morir)
	globo_dialogo.hide()
	posicion_inicial = global_position
	$SpawnPoint.active = false

func _process(_delta):
	if dialogo_activo:
		if Input.is_action_just_pressed("interactuar"):
			avanzar_dialogo()

func actualizar_vida_aoao(vida_actual, vida_maxima):
	vida_boss_aoao.max_value = vida_maxima
	vida_boss_aoao.value = vida_actual

func activar_encuentro():
	if encuentro_iniciado:
		return

	encuentro_iniciado = true
	iniciar_dialogo()

func iniciar_combate():
	$"CanvasLayer/AoAo-BossBar".show()
	await dialogo("¡¿TODAVÍA SIGUEN ACÁ?! ¡QUÉ INSISTENTES!", 2.0)
	await dialogo("¡A VER CUÁNTO LES DURA ESA VALENTÍA!", 2.0)

	# PRIMER ATAQUE: LLUVIA DE MONOS
	await lluvia_monos()

	await get_tree().create_timer(3.2, false).timeout
	await dialogo("¡JA! ¿ESO ES TODO LO QUE PUEDEN HACER?", 2.0)

	# SEGUNDO ATAQUE: PISOTÓN
	await get_tree().create_timer(1.0, false).timeout
	await pisoton()

	await get_tree().create_timer(3.2, false).timeout
	await dialogo("¡DEJEN DE CORRETEAR Y ENFRÉNTENME DE UNA VEZ!", 2.0)

	# TERCER ATAQUE: ESTAMPIDA
	await get_tree().create_timer(1.0, false).timeout
	await estampida()

	# FIN DE LA SECUENCIA
	await get_tree().create_timer(2.0, false).timeout
	await dialogo("¡ARGH! ¡DEJEN DE ENTROMETERSE! ¡ESE CACHORRO VIENE CONMIGO!", 2.0)
	
	

## PRIMER ATAQUE
func lluvia_monos():
	#patrón a usar: LluviaDeMonos
	spawn_point.auto_pattern_id = "LluviaDeMonos"
	
	var hermano = get_tree().get_first_node_in_group("hermanomayor")
	var lobizon = get_tree().get_first_node_in_group("lobizon")

	var jugadores = [hermano, lobizon]
	var objetivo_anterior = null

	for i in range(3):
		var objetivo = jugadores.pick_random()
		while objetivo == objetivo_anterior :
			objetivo = jugadores.pick_random()
			
		objetivo_anterior = objetivo
		
		spawn_point.look_at(objetivo.global_position)
		
		#inicio de las balas
			# Reactivar el SpawnPoint
		spawn_point.active = true
		spawn_point.can_respawn = true
		spawn_point.set_physics_process(true)
		
		await get_tree().create_timer(1.0).timeout
		print("mi objetivo es: ", objetivo)
		
		spawn_point.active = false
		await get_tree().process_frame
	

func pisoton():
	#patrón a usar: Pisoton
	spawn_point.auto_pattern_id = "Pisoton"
	
	#inicio de las balas
			# Reactivar el SpawnPoint
	spawn_point.active = true
	spawn_point.can_respawn = true
	spawn_point.set_physics_process(true)
	
	await get_tree().create_timer(1.0).timeout
	
	spawn_point.active = false
	await get_tree().process_frame

func estampida():
	var hermano = get_tree().get_first_node_in_group("hermanomayor")
	var lobizon = get_tree().get_first_node_in_group("lobizon")

	var jugadores = [hermano, lobizon]
	var direccion: Vector2

	for objetivo in jugadores:
		if not is_instance_valid(objetivo):
			continue

		# ANTICIPACIÓN
		
		var posicion_objetivo = objetivo.global_position
		direccion = global_position.direction_to(posicion_objetivo)

		var tiempo = 0.0

		while tiempo < duracion_anticipacion:
			velocity = direccion * velocidad_anticipacion
			move_and_slide()

			await get_tree().physics_frame
			tiempo += get_physics_process_delta_time()

		# FIJAR LA POSICIÓN DEL JUGADOR
		posicion_objetivo = objetivo.global_position
		direccion = global_position.direction_to(posicion_objetivo)

		# DASH
		var distancia = global_position.distance_to(posicion_objetivo)
		var recorrido = 0.0

		jugadores_golpeados.clear()
		zona_danio.monitoring = true
		zona_danio.visible = true

		while recorrido < distancia:
			var movimiento = velocidad_dash * get_physics_process_delta_time()
			velocity = direccion * velocidad_dash
			move_and_slide()

			recorrido += movimiento

			await get_tree().physics_frame

			# Revisar si golpeó a algún jugador
			for jugador in zona_danio.get_overlapping_bodies():
				if jugador in jugadores_golpeados:
					continue

				if jugador.has_method("recibir_danio"):
					jugador.recibir_danio(danio_estampida)
					jugadores_golpeados.append(jugador)
					print("¡AOAO embistió a ", jugador.name, "!")

		zona_danio.monitoring = false
		zona_danio.visible = false
		velocity = Vector2.ZERO

		await get_tree().create_timer(1.0).timeout
		
	# Volver lentamente al punto inicial
	direccion = global_position.direction_to(posicion_inicial)

	while global_position.distance_to(posicion_inicial) > 5.0:
		velocity = direccion * velocidad_anticipacion
		move_and_slide()
		await get_tree().physics_frame

	global_position = posicion_inicial
	velocity = Vector2.ZERO

# DIALOGO COMUN
func dialogo(frase: String, duracion: float):
	if not is_instance_valid(globo_dialogo):
		return

	label_dialogo.text = frase
	globo_dialogo.show()

	await get_tree().create_timer(duracion).timeout

	globo_dialogo.hide()

# DIALOGO CINEMATICO
func iniciar_dialogo():
	dialogo_activo = true
	get_tree().paused = true
	indice_dialogo = 0

	panel_dialogoC.show()
	mostrar_dialogo()

func mostrar_dialogo():
	if indice_dialogo < dialogos.size():
		label_dialogoC.text = dialogos[indice_dialogo]
	else:
		terminar_dialogo()

func avanzar_dialogo():
	indice_dialogo += 1
	mostrar_dialogo()

func terminar_dialogo():
	dialogo_activo = false
	panel_dialogoC.hide()
	# Despausar el juego
	get_tree().paused = false

	if derrota_activa:
		queue_free()
	else:
		print("Misión iniciada: Derrota a AoAo")
		iniciar_combate()

# morir y eso
func recibir_danio(cantidad: float):
	entidad.recibir_danio(cantidad)

func morir():
	dialogos = [
	"¡NO...! ¡¿Cómo pudieron derrotarme ustedes?!",
	"¡Ese cachorro tenía que venir conmigo...! ¡Sus hermanos lo necesitan!",
	"¡No entienden nada! ¡El amuleto no es suyo...! ¡Pertenece a nuestra familia!",
	"¡Esto no termina acá...! Los otros no van a quedarse de brazos cruzados..."
	]
	Spawning.reset()
	await iniciar_dialogo()
	$"CanvasLayer/AoAo-BossBar".hide()
	
	derrota_activa = true
	print("¡Ao Ao fue derrotado!")
	
	#queue_free()
