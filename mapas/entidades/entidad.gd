
extends Node
class_name EntidadVIEJA

signal vida_cambiada(vida_actual, vida_maxima)
signal entidad_muerta

@export var vida_maxima := 100.0

var vida_actual: float
var esta_muerta := false


func _ready():
	vida_actual = vida_maxima


func recibir_danio(cantidad: float):
	if esta_muerta:
		return

	vida_actual = max(vida_actual - cantidad, 0)
	vida_cambiada.emit(vida_actual, vida_maxima)

	if vida_actual <= 0:
		morir()


func curar(cantidad: float):
	if esta_muerta:
		return

	vida_actual = min(vida_actual + cantidad, vida_maxima)
	vida_cambiada.emit(vida_actual, vida_maxima)


func morir():
	if esta_muerta:
		return

	esta_muerta = true
	entidad_muerta.emit()


func revivir():
	if not esta_muerta:
		return

	vida_actual = vida_maxima * 0.5
	esta_muerta = false
	vida_cambiada.emit(vida_actual, vida_maxima)
