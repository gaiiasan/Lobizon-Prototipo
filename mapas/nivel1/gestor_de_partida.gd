extends Node

@onready var game_over = $"../UI/GAMEOVER"

var jugador1
var jugador2
var partida_terminada := false


func _ready():
	jugador1 = get_tree().get_first_node_in_group("hermanomayor")
	jugador2 = get_tree().get_first_node_in_group("lobizon")

	game_over.visible = false

	# Conectar las señales de muerte
	jugador1.get_node("Entidad").entidad_muerta.connect(comprobar_game_over)
	jugador2.get_node("Entidad").entidad_muerta.connect(comprobar_game_over)

func comprobar_game_over():
	if partida_terminada:
		return

	var entidad1 = jugador1.get_node("Entidad")
	var entidad2 = jugador2.get_node("Entidad")

	if entidad1.esta_muerta and entidad2.esta_muerta:
		mostrar_game_over()


func mostrar_game_over():
	partida_terminada = true
	game_over.visible = true

	# Pausar el juego
	get_tree().paused = true

func _on_button_pressed():
	get_tree().paused = false
	Spawning.reset()
	get_tree().reload_current_scene()
