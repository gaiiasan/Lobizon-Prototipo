extends Camera2D

@export var suavidad := 2.0

var distancia_maxima := 500.0
var jugador1: Node2D
var jugador2: Node2D


func _ready():
	jugador1 = get_tree().get_first_node_in_group("hermanomayor")
	jugador2 = get_tree().get_first_node_in_group("lobizon")


func _process(delta):
	var punto_medio = (jugador1.global_position + jugador2.global_position) / 2

	global_position = global_position.lerp(
		punto_medio,
		suavidad * delta
	)
