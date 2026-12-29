extends Node

@onready var jugador1 = $"../../World/EntityRoot/Jugador"
@onready var jugador2 = $"../../World/EntityRoot/Jugador2"

@onready var entidad1 = $"../../World/EntityRoot/Jugador/Entidad"
@onready var entidad2 = $"../../World/EntityRoot/Jugador2/Entidad"

@onready var game_over = $"../../HUD/Hud/GAMEOVER"
@onready var boton_reiniciar: Button = $"../../HUD/Hud/GAMEOVER/PanelContainer/VBoxContainer/Button"

var partida_terminada := false


func _ready():
	game_over.visible = false

	entidad1.entidad_muerta.connect(comprobar_game_over)
	entidad2.entidad_muerta.connect(comprobar_game_over)

	boton_reiniciar.pressed.connect(_on_button_pressed)


func comprobar_game_over():
	if partida_terminada:
		return

	if entidad1.esta_muerta and entidad2.esta_muerta:
		mostrar_game_over()


func mostrar_game_over():
	partida_terminada = true
	game_over.visible = true
	get_tree().paused = true


func _on_button_pressed():
	get_tree().paused = false
	Spawning.reset()
	get_tree().reload_current_scene()
