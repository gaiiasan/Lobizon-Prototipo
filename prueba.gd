extends Node

var entidad = Entidad.new()

func _ready():
	add_child(entidad)

	print("Vida inicial: ", entidad.vida_actual)

	entidad.recibir_danio(30)
	print("Después del daño: ", entidad.vida_actual)

	entidad.curar(10)
	print("Después de curar: ", entidad.vida_actual)

	entidad.recibir_danio(80)
	print("Vida final: ", entidad.vida_actual)
