extends Area2D

@export var velocidad := 100.0
@export var danio := 10.0
@export var alcance_maximo := 70.0

var posicion_inicial: Vector2
var direccion := Vector2.ZERO

func _physics_process(delta):
	global_position += direccion * velocidad * delta

	if global_position.distance_to(posicion_inicial) >= alcance_maximo:
		queue_free()


func _ready():
	posicion_inicial = global_position
	body_entered.connect(_on_body_entered)


func _on_body_entered(body):
	if body.is_in_group("lobizon"):
		body.recibir_chancla(danio)
		print(body.name, " recibió un chancletazo")

	queue_free()
