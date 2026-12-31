extends CharacterBody2D

enum Estado {
	QUIETO,
	PERSIGUIENDO,
	REGRESANDO
}
# MOVIMIENTO
@export var velocidad := 180.0
@export var rango_persecucion := 1000.0

@onready var vision = $Vision
@onready var sprite = $Sprite

var estado = Estado.QUIETO
var posicion_inicial: Vector2
var objetivo: CharacterBody2D = null

#DAÑO
@export var daño_mordida := 10
@export var tiempo_entre_mordidas := 1.5
@export var distancia_mordida := 55.0
@onready var mordida = $Ataque

var esta_mordiendo := false

#refes de meurte
@onready var entidad: Entidad = $Entidad

#INICIO DEL CODIGO
func _ready():
	entidad.entidad_muerta.connect(morir)
	posicion_inicial = global_position
	vision.body_entered.connect(_on_body_entered)
	vision.body_exited.connect(_on_body_exited)
	sprite.play("idle")

func _on_body_entered(body: Node2D):
	if body.is_in_group("hermanomayor"):
		objetivo = body


func _on_body_exited(body: Node2D):
	if body == objetivo:
		if not mordida.overlaps_body(body):
			objetivo = null


func _physics_process(_delta):
	if is_instance_valid(objetivo):
		if posicion_inicial.distance_to(objetivo.global_position) <= rango_persecucion:
			estado = Estado.PERSIGUIENDO
		else:
			objetivo = null

	if estado == Estado.PERSIGUIENDO and is_instance_valid(objetivo):
		var _distancia = global_position.distance_to(objetivo.global_position)

		if mordida.overlaps_body(objetivo):
			if not esta_mordiendo:
				velocity = Vector2.ZERO
				morder()
			else:
				velocity = Vector2.ZERO
		else:
			mover_hacia(objetivo.global_position)
			
	elif global_position.distance_to(posicion_inicial) > 100:
		sprite.play("idle")
		await get_tree().create_timer(2.0).timeout
		
		estado = Estado.REGRESANDO
		mover_hacia(posicion_inicial)
	else:
		estado = Estado.QUIETO
		velocity = Vector2.ZERO
		sprite.play("idle")

	move_and_slide()


func mover_hacia(destino: Vector2):
	var direccion = global_position.direction_to(destino)
	velocity = direccion * velocidad
	sprite.play("walk")
	if direccion.x != 0:
		sprite.flip_h = direccion.x < 0

func morder():
	esta_mordiendo = true
	sprite.play("bite")

	# Guardamos quién era el objetivo al comenzar la mordida
	var victima = objetivo

	await get_tree().create_timer(1.2).timeout

	sprite.play("idle")
	print("ñam ñam")

	# Comprobamos que la víctima siga existiendo
	if is_instance_valid(victima):
		if victima.is_in_group("hermanomayor") or victima.is_in_group("lobizon"):
			if victima.has_method("recibir_danio"):
				victima.recibir_danio(daño_mordida)
				print("¡El perro mordió a ", victima.name, "!")

	await get_tree().create_timer(tiempo_entre_mordidas).timeout

	esta_mordiendo = false
	print("Puede volver a morder")

func recibir_danio(cantidad: float):
	entidad.recibir_danio(cantidad)

func morir():
	print("¡El perro salvaje fue derrotado!")
	queue_free()
