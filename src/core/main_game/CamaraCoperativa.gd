extends Camera2D

@export var suavidad := 2.0

var jugador1: Node2D
var jugador2: Node2D

var siguiendo_jugadores := false


func _ready():
	jugador1 = get_tree().get_first_node_in_group("hermanomayor")
	jugador2 = get_tree().get_first_node_in_group("lobizon")

	make_current()


func _process(delta):
	if not siguiendo_jugadores:
		return

	if not is_instance_valid(jugador1) or not is_instance_valid(jugador2):
		return

	var punto_medio = (jugador1.global_position + jugador2.global_position) / 2

	global_position = global_position.lerp(
		punto_medio,
		suavidad * delta
	)


func detener_seguimiento():
	siguiendo_jugadores = false


func iniciar_seguimiento():
	if not is_instance_valid(jugador1) or not is_instance_valid(jugador2):
		return

	var punto_medio = (jugador1.global_position + jugador2.global_position) / 2

	# Colocamos la cámara directamente en el punto medio.
	global_position = punto_medio

	siguiendo_jugadores = true
