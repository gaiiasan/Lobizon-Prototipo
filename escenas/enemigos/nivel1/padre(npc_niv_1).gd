extends CharacterBody2D

var dialogo_activo := false

@onready var panel_dialogo = $CanvasLayer/DialogoNPC
@onready var label_dialogo = $CanvasLayer/DialogoNPC/HBoxContainer/VBoxContainer/Label2
@onready var sprite = $Sprite

var dialogos: Array[String] = [
	"¡Ustedes dos! ¡Vengan acá!",
	"¿Cuántas veces tengo que repetirles que no pueden seguir viviendo bajo este techo?",
	"¡Miren lo que le pasó a su hermano! ¿Creen que la gente de este pueblo va a quedarse de brazos cruzados?",
	"Los vecinos tienen miedo. Ya no podemos salir tranquilos a la calle por culpa de esto.",
	"¡No me importa cómo haya pasado! ¡No voy a arriesgar a esta familia por una criatura como esa!",
	"¡Se van! Los dos. No quiero volver a verlos en este pueblo.",
	"Y ni se les ocurra volver a esta casa."
]

var indice_dialogo := 0

func _ready() -> void:
	sprite.play("idle")
	process_mode = Node.PROCESS_MODE_ALWAYS

	panel_dialogo.hide()

	await get_tree().process_frame
	iniciar_dialogo()

func _process(_delta):
	if dialogo_activo:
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

	print("Misión iniciada: Salir del pueblo")
