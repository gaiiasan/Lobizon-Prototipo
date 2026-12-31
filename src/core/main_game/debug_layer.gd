extends CanvasLayer

@onready var chapter_flow = $"../Systems/ChapterFlow"

func _on_capitulo_0_pressed() -> void:
	seleccionar_capitulo(0)

func _on_capitulo_1_pressed() -> void:
	seleccionar_capitulo(1)

func _on_capitulo_2_pressed() -> void:
	seleccionar_capitulo(2)

func _on_capitulo_3_pressed() -> void:
	seleccionar_capitulo(3)

func _on_capitulo_4_pressed() -> void:
	seleccionar_capitulo(4)

func _on_capitulo_6_pressed() -> void:
	seleccionar_capitulo(6)

func _on_capitulo_5_pressed() -> void:
	seleccionar_capitulo(5)

func seleccionar_capitulo(indice: int):
	chapter_flow.start_at(indice)
