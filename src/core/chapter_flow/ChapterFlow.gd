extends Node

signal chapter_requested(chapter: ChapterData)
signal campaign_finished

# Lista de capítulos en orden de progresión.
@export var chapters: Array[ChapterData] = []

# Herramientas de testing.
@export_group("Debug")
@export var debug_mode: bool = false
@export_range(0, 6) var debug_start_index: int = 0

# Estado actual.
var current_index: int = -1
var current_chapter: ChapterData = null


# Inicia la progresión normal o desde un capítulo de testing.
func start_campaign() -> void:

	if chapters.is_empty():
		push_warning("ChapterFlow: No hay capítulos asignados.")
		return

	var start_index := 0

	if debug_mode:
		start_index = debug_start_index

	start_at(start_index)


# Inicia directamente desde un capítulo específico.
func start_at(index: int) -> void:

	if index < 0 or index >= chapters.size():
		push_warning("ChapterFlow: Índice de capítulo inválido.")
		return

	current_index = index
	current_chapter = chapters[current_index]

	if current_chapter == null:
		push_warning("ChapterFlow: El capítulo seleccionado está vacío.")
		return

	print("Iniciando capítulo: ", current_chapter.chapter_id)

	chapter_requested.emit(current_chapter)


# Avanza al siguiente capítulo.
func advance_to_next() -> void:

	if current_index < 0:
		push_warning("ChapterFlow: No hay ningún capítulo activo.")
		return

	var next_index := current_index + 1

	if next_index >= chapters.size():
		print("Campaña finalizada.")
		campaign_finished.emit()
		return

	start_at(next_index)
