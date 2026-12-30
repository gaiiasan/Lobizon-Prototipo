extends Control

signal transition_finished

@export_group("Animation")
@export var fade_duration: float = 0.6
@export var text_duration: float = 1.5

@onready var chapter_title: Label = $CenterContainer/Content/ChapterTitle
@onready var chapter_subtitle: Label = $CenterContainer/Content/ChapterSubtitle
@onready var intro_text: Label = $CenterContainer/Content/IntroText


func _ready() -> void:
	modulate.a = 0.0
	visible = false



func play_transition(data: ChapterData) -> void:
	
	print("TRANSICIÓN INICIADA")
	print("Fondo visible: ", $Fondo.visible)
	print("Fondo tamaño: ", $Fondo.size)
	print("Modulate: ", modulate)
	
	if data == null:
		push_warning("ChapterTransition: Datos vacíos.")
		return

	chapter_title.text = data.chapter_title
	chapter_subtitle.text = data.subtitle
	intro_text.text = data.intro_text
	intro_text.visible = not data.intro_text.is_empty()

	visible = true
	modulate.a = 0.0

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, fade_duration)
	await tween.finished

	await get_tree().create_timer(text_duration).timeout

	# Avisar que la pantalla está completamente cubierta.
	transition_finished.emit()



func reveal_level() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, fade_duration)
	await tween.finished
	print("PANTALLA CUBIERTA")
	visible = false
