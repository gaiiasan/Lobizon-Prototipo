extends CharacterBody2D

@export var speed := 250.0
@onready var sprite: AnimatedSprite2D = $Sprite

#REFES APRA ATACAR
#@export var proyectil_hermano: PackedScene
@export var proyectil_hermano: PackedScene
@onready var punto_disparo: Marker2D = $PuntoDisparo
var esta_disparando := false

#referencias para morir, revivir y demas xd
@onready var entidad: Entidad = $Entidad
@export var pulsaciones_para_revivir := 10
var progreso_revivir := 0
@onready var interfaz_revivir = $Revivir
@onready var label_revivir = $Revivir/VBoxContainer/Label
@onready var barra_revivir = $Revivir/VBoxContainer/ProgressBar

# refes de habilidades
var esta_chancleando = false
@export var chancla_hermano: PackedScene



func _ready():
	entidad.entidad_muerta.connect(morir)
	interfaz_revivir.visible = false

func _physics_process(_delta):
	
	if not entidad.esta_muerta:
		var direction = Input.get_vector(
			"move_left2", "move_right2",
			"move_up2", "move_down2"
		)

		velocity = direction * speed
		move_and_slide()

		if velocity.x != 0:
			sprite.flip_h = velocity.x < 0

		if Input.is_action_just_pressed("player1_basico"):
			disparar()
		if Input.is_action_just_pressed("player1_chancla"):
			chancletazo()

		# No interrumpir la animación de disparo
		if not esta_disparando:
			sprite.play("walk" if velocity != Vector2.ZERO else "idle")

	
	elif entidad.esta_muerta:
		if Input.is_action_just_pressed("player1_revivir"):
			progreso_revivir += 1
			barra_revivir.value = progreso_revivir
			print("Progreso de reanimación: ", progreso_revivir, "/", pulsaciones_para_revivir)

			if progreso_revivir >= pulsaciones_para_revivir:
				progreso_revivir = 0
				revivir()
	
func recibir_danio(cantidad: float):
	entidad.recibir_danio(cantidad)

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
	
	
# A PARTIR DE ACA COSAS PROPAIS DE ESTE HERMANO

func disparar():
	if esta_disparando:
		return

	esta_disparando = true
	sprite.play("shoot")

	var proyectil = proyectil_hermano.instantiate()

	var direccion = global_position.direction_to(
		get_global_mouse_position()
	)

	await get_tree().create_timer(0.2).timeout
	esta_disparando = false
		

	proyectil.global_position = punto_disparo.global_position
	proyectil.direccion = direccion

	get_tree().current_scene.add_child(proyectil)
	
func chancletazo():
	if esta_chancleando:
		return

	esta_chancleando = true
	sprite.play("shoot")

	var chancla = chancla_hermano.instantiate()

	var direccion = global_position.direction_to(
		get_global_mouse_position()
	)

	await get_tree().create_timer(0.2).timeout
	esta_chancleando = false
		

	chancla.global_position = punto_disparo.global_position
	chancla.direccion = direccion

	get_tree().current_scene.add_child(chancla)
