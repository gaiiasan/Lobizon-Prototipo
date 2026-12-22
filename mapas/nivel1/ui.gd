extends CanvasLayer

@onready var vida_jugador1: ProgressBar = $"BarrasAbajo/UI-HermanoMayor/VBoxContainer/vida-HermanoMayor"
@onready var vida_jugador2: ProgressBar = $"BarrasAbajo/UI-Lobizon/VBoxContainer/vida-Lobizon"

func _ready():
	# Buscar a los dos personajes
	var jugador1 = get_tree().get_first_node_in_group("hermanomayor")
	var jugador2 = get_tree().get_first_node_in_group("lobizon")

	# Conectar la vida del hermano mayor
	if jugador1:
		var entidad1: Entidad = jugador1.get_node("Entidad")
		vida_jugador1.max_value = entidad1.vida_maxima
		vida_jugador1.value = entidad1.vida_actual
		entidad1.vida_cambiada.connect(actualizar_vida_jugador1)

	# Conectar la vida del Lobizón
	if jugador2:
		var entidad2: Entidad = jugador2.get_node("Entidad")
		vida_jugador2.max_value = entidad2.vida_maxima
		vida_jugador2.value = entidad2.vida_actual
		entidad2.vida_cambiada.connect(actualizar_vida_jugador2)

func actualizar_vida_jugador1(vida_actual, vida_maxima):
	vida_jugador1.max_value = vida_maxima
	vida_jugador1.value = vida_actual

func actualizar_vida_jugador2(vida_actual, vida_maxima):
	vida_jugador2.max_value = vida_maxima
	vida_jugador2.value = vida_actual
