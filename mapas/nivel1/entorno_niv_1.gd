extends Node2D

@onready var puerta: Area2D = $"../entorno/EntradaAIglesia"
var jugadores_cerca: Array[Node2D] = []

func _ready() -> void:
	# entrada a la iglesia
	puerta.body_entered.connect(_on_entrada_a_iglesia_body_entered)
	puerta.body_exited.connect(_on_entrada_a_iglesia_body_exited)
	

func _process(_delta):
	if Input.is_action_just_pressed("interactuar"):
		if jugadores_cerca.size() == 2:
			entrar_iglesia()
			

# entrar a la iglesia
func entrar_iglesia():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://escenas/lugares/iglesia1.tscn")
	
func _on_entrada_a_iglesia_body_entered(body: Node2D) -> void:
	if body.is_in_group("hermanomayor") or body.is_in_group("lobizon"):
		if not jugadores_cerca.has(body):
			jugadores_cerca.append(body)

func _on_entrada_a_iglesia_body_exited(body: Node2D) -> void:
	jugadores_cerca.erase(body)
