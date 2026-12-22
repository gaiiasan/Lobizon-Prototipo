extends Node2D

@onready var puerta: Area2D = $Salida
@onready var altar: Area2D = $Altar
var jugadores_en_salida: Array[Node2D] = []
var jugadores_en_altar: Array[Node2D] = []
@onready var aoao: CharacterBody2D = $"../Exterior/AoAo(BossNivel1)"

var dialogo_activo := false
var indice_dialogo := 0

@onready var panel_dialogo = $"../UI/DialogoNPC"
@onready var label_dialogo = $"../UI/DialogoNPC/HBoxContainer/VBoxContainer/Label2"

var dialogos: Array[String] = [
	"Esta iglesia está abandonada... No parece que nadie haya estado aquí en mucho tiempo.",
	"El altar está vacío. El amuleto debería estar acá...",
	"¡Alguien se lo llevó! ¿Quién pudo haber llegado antes que nosotros?"
]



func _ready() -> void:
	# Entrada y salida de la iglesia
	if not puerta.body_entered.is_connected(_on_salida_body_entered):
		puerta.body_entered.connect(_on_salida_body_entered)

	if not puerta.body_exited.is_connected(_on_salida_body_exited):
		puerta.body_exited.connect(_on_salida_body_exited)

	panel_dialogo.hide()

	# Altar
	if not altar.body_entered.is_connected(_on_altar_body_entered):
		altar.body_entered.connect(_on_altar_body_entered)

	if not altar.body_exited.is_connected(_on_altar_body_exited):
		altar.body_exited.connect(_on_altar_body_exited)
	
func _process(_delta):
	if jugadores_en_salida.size() == 2:
		salir_iglesia()

	if not dialogo_activo and jugadores_en_altar.size() > 0:
		if Input.is_action_just_pressed("interactuar"):
			iniciar_dialogo()

	elif dialogo_activo:
		if Input.is_action_just_pressed("interactuar"):
			avanzar_dialogo()

# entrar a la iglesia
func salir_iglesia():
	get_tree().paused = false
	$"../Exterior".show()
	$"../Exterior/TileMapLayer4".enabled = true
	$"../Exterior/TileMapLayer2".enabled = true
	$TileMapLayer.enabled = false
	$TileMapLayer2.enabled = false
	$".".hide()
	$Altar.monitoring = false
	$Salida.monitoring = false
	await get_tree().create_timer(1.0).timeout
	aoao.activar_encuentro()

func _on_salida_body_entered(body: Node2D) -> void:
	if body.is_in_group("hermanomayor") or body.is_in_group("lobizon"):
		if not jugadores_en_salida.has(body):
			jugadores_en_salida.append(body)

func _on_salida_body_exited(body: Node2D) -> void:
	jugadores_en_salida.erase(body)


# DIALOGOS
func _on_altar_body_entered(body: Node2D) -> void:
	if body.is_in_group("hermanomayor") or body.is_in_group("lobizon"):
		if not jugadores_en_altar.has(body):
			jugadores_en_altar.append(body)

func _on_altar_body_exited(body: Node2D) -> void:
	jugadores_en_altar.erase(body)

func iniciar_dialogo():
	dialogo_activo = true
	indice_dialogo = 0
	get_tree().paused = true
	mostrar_dialogo()

func mostrar_dialogo():
	if indice_dialogo < dialogos.size():
		panel_dialogo.show()
		label_dialogo.text = dialogos[indice_dialogo]
	else:
		terminar_dialogo()

func avanzar_dialogo():
	indice_dialogo += 1
	mostrar_dialogo()

func terminar_dialogo():
	dialogo_activo = false
	panel_dialogo.hide()
	get_tree().paused = false
