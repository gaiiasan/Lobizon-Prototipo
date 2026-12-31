extends CharacterBody2D

@onready var area_interaccion: Area2D = $AreaDeInteraccion

var jugadores_cerca: Array[Node2D] = []
var dialogo_activo := false

@onready var panel_dialogo = $CanvasLayer/DialogoNPC
@onready var label_dialogo = $CanvasLayer/DialogoNPC/HBoxContainer/VBoxContainer/Label2
@onready var sprite = $Sprite

var dialogos: Array[String] = [
	"¡Chicos! Esperen un momento. Necesito hablar con ustedes.",
	"No puedo acompañarlos. Hay algo que debo resolver aquí, y no puedo abandonar el pueblo.",
	"Pero ustedes tienen que seguir adelante. No pueden quedarse acá.",
	"Escuchen con atención: deben visitar las siete iglesias.",
	"En cada una tendrán que superar una prueba. Es la única manera de recuperar la humanidad de tu hermano.",
	"No va a ser fácil. La gente de este pueblo no los va a recibir con los brazos abiertos...",
	"Pero no dejen que eso los detenga. Manténganse juntos y cuídense el uno al otro.",
	"Prométanme que van a volver. Los dos."
]

var indice_dialogo := 0

func _ready() -> void:
	sprite.play("idle")
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_delta):
	if not jugadores_cerca.is_empty() and not dialogo_activo:
		if Input.is_action_just_pressed("interactuar"):
			$Dialogo.hide()
			iniciar_dialogo()

	elif dialogo_activo:
		if Input.is_action_just_pressed("interactuar"):
			avanzar_dialogo()

func iniciar_dialogo():
	dialogo_activo = true
	get_tree().paused = true
	indice_dialogo = 0

	panel_dialogo.show()
	mostrar_dialogo()

func mostrar_dialogo():
	if indice_dialogo < dialogos.size():
		label_dialogo.text = dialogos[indice_dialogo]
	else:
		terminar_dialogo()


func avanzar_dialogo():
	indice_dialogo += 1
	mostrar_dialogo()

func terminar_dialogo():
	dialogo_activo = false
	panel_dialogo.hide()

	# Despausar el juego
	get_tree().paused = false

	print("Misión iniciada: visitar las siete iglesias.")

func _on_area_de_interaccion_body_entered(body: Node2D) -> void:
	if body.is_in_group("hermanomayor") or body.is_in_group("lobizon"):
		if not jugadores_cerca.has(body):
			jugadores_cerca.append(body)
			print("Jugador cerca del NPC")


func _on_area_de_interaccion_body_exited(body: Node2D) -> void:
	jugadores_cerca.erase(body)
