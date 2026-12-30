extends CharacterBody2D

@export var speed := 250.0
@onready var sprite: AnimatedSprite2D = $Sprite

#referencias para morir, revivir y demas xd
@onready var entidad: Entidad = $Entidad
@export var pulsaciones_para_revivir := 10
var progreso_revivir := 0
@onready var interfaz_revivir = $Revivir
@onready var label_revivir = $Revivir/VBoxContainer/Label
@onready var barra_revivir = $Revivir/VBoxContainer/ProgressBar

# Ataque cuerpo a cuerpo
@onready var zona_ataque: Area2D = $ZonaAtaqueMelee
@export var danio_basico := 30.0
@export var duracion_ataque := 0.6
var enemigos_golpeados: Array[Node] = []

@export var locura_maxima := 100.0
@export var locura_por_danio := 30.0
var locura_actual := 0.0
signal locura_actualizada(valor: float, maximo: float)
signal locura_iniciada
#@onready var barra_locura: ProgressBar = $"../../UI/BarrasAbajo/UI-Lobizon/VBoxContainer/locura-Lobizon"
#@onready var oscuridad: ColorRect = $"../../UI/locura/ColorRect"
var en_locura := false

var esta_atacando := false

func _ready():
	entidad.entidad_muerta.connect(morir)
	interfaz_revivir.visible = false
	zona_ataque.monitoring = false

func _physics_process(delta):
	if not entidad.esta_muerta:
		if en_locura:
			perseguir_hermano(delta)
			return
			
		var direction = Input.get_vector(
			"move_left", "move_right",
			"move_up", "move_down"
		)

		velocity = direction * speed
		move_and_slide()
		
		

		if velocity.x != 0:
			sprite.flip_h = velocity.x < 0

		if Input.is_action_just_pressed("player2_basico"):
			atacar()

		if not esta_atacando:
			sprite.play("walk" if velocity != Vector2.ZERO else "idle")
		
		if esta_atacando:
			for enemigo in zona_ataque.get_overlapping_bodies():
				if enemigo in enemigos_golpeados:
					continue

				if enemigo.has_method("recibir_danio"):
					enemigo.recibir_danio(danio_basico)
					enemigos_golpeados.append(enemigo)
					print("¡El Lobizón mordió a ", enemigo.name, "!")

	elif entidad.esta_muerta:
		if Input.is_action_just_pressed("player2_revivir"):
			progreso_revivir += 1
			barra_revivir.value = progreso_revivir
			print("Progreso de reanimación: ", progreso_revivir, "/", pulsaciones_para_revivir)

			if progreso_revivir >= pulsaciones_para_revivir:
				progreso_revivir = 0
				revivir()
	
func recibir_danio(cantidad: float):
	#entidad.recibir_danio(cantidad)
	if entidad.esta_muerta:
		return

	entidad.recibir_danio(cantidad)
	aumentar_locura(locura_por_danio)
	sprite.play("hurt")

func recibir_chancla(_cantidad: float):
	if entidad.esta_muerta:
		return

	bajar_locura(locura_por_danio)
	sprite.play("hurt")

func bajar_locura(cantidad: float):
	if locura_actual <= 0:
		return

	locura_actual = maxf(locura_actual - cantidad, 0.0)
	locura_actualizada.emit(locura_actual, locura_maxima)
	

func aumentar_locura(cantidad: float):
	if locura_actual >= locura_maxima:
		return

	locura_actual = minf(locura_actual + cantidad, locura_maxima)
	locura_actualizada.emit(locura_actual, locura_maxima)

	if locura_actual >= locura_maxima:
		print("AGHHHHHHHHHHH ME ENLOQUECIIIIIIIII")
		iniciar_locura()

func iniciar_locura():
	$Entidad.vida_actual = 10000000
	$Entidad.vida_maxima = 10000000
	process_mode = Node.PROCESS_MODE_ALWAYS

	locura_iniciada.emit()

	get_tree().paused = true
	await get_tree().create_timer(3.0).timeout
	get_tree().paused = false

	en_locura = true
	
func perseguir_hermano(_delta):
	var hermano = get_tree().get_first_node_in_group("hermanomayor")

	if not is_instance_valid(hermano):
		return

	var direccion = global_position.direction_to(hermano.global_position)

	velocity = direccion * speed
	move_and_slide()

	if direccion.x != 0:
		sprite.flip_h = direccion.x < 0
		
	if hermano.global_position.distance_to(global_position) < 50:
		sprite.play("basico")
		await get_tree().create_timer(duracion_ataque).timeout
		
		hermano.entidad.morir()
		entidad.morir()

func revivir():
	entidad.revivir()
	interfaz_revivir.visible = false
	sprite.play("idle")
	print(name, " volvió a la batalla")

func morir():
	interfaz_revivir.visible = true
	barra_revivir.value = 0
	print(name, " ha caído en batalla")
	velocity = Vector2.ZERO
	sprite.play("die")


func atacar():
	if esta_atacando or entidad.esta_muerta:
		return

	esta_atacando = true
	enemigos_golpeados.clear()

	sprite.play("basico")
	zona_ataque.monitoring = true

	await get_tree().create_timer(duracion_ataque).timeout

	zona_ataque.monitoring = false
	esta_atacando = false
