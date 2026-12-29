extends CanvasLayer

@onready var barra_vida_hermano: ProgressBar = $"Jugadores UI/BarrasAbajo/UI-HermanoMayor/VBoxContainer/vida-HermanoMayor"

@onready var barra_vida_lobizon: ProgressBar = $"Jugadores UI/BarrasAbajo/UI-Lobizon/VBoxContainer/vida-Lobizon"

@onready var barra_locura: ProgressBar = $"Jugadores UI/BarrasAbajo/UI-Lobizon/VBoxContainer/locura-Lobizon"


func actualizar_vida_hermano(vida_actual: float, vida_maxima: float):
	barra_vida_hermano.max_value = vida_maxima
	barra_vida_hermano.value = vida_actual


func actualizar_vida_lobizon(vida_actual: float, vida_maxima: float):
	barra_vida_lobizon.max_value = vida_maxima
	barra_vida_lobizon.value = vida_actual


func actualizar_locura(valor: float, maximo: float):
	barra_locura.max_value = maximo
	barra_locura.value = valor
