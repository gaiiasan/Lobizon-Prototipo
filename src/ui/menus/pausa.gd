extends Control

@onready var boton_continuar: Button = $Panel/VBoxContainer/CONTINUAR

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS

	boton_continuar.pressed.connect(_continuar)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if visible:
			_continuar()
		else:
			_abrir()
		
		get_viewport().set_input_as_handled()

func _abrir() -> void:
	visible = true
	get_tree().paused = true
	boton_continuar.grab_focus()

func _continuar() -> void:
	visible = false
	get_tree().paused = false
