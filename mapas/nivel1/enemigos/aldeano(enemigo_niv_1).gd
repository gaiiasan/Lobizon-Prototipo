
extends CharacterBody2D

# VARIABLES DE DETECCIÓN
var target: CharacterBody2D = null

# VARIABLES PARA LOS DIÁLOGOS
@export var globo_dialogo: PanelContainer
@export var label_dialogo: Label
var tween_dialogo: Tween

var dialogos_lobizon = [
	"¡Fuera de acá, monstruo!",
	"¡Volvé al bosque, bestia!",
	"¡No te queremos en este pueblo!",
	"¡Alguien que traiga una escopeta!",
	"¡Dejá de aterrorizar a la gente!",
	"¡¿Quién dejó entrar a esa cosa?!",
	"¡Andá a asustar a otro lado!"
]

# VARIABLES DE CAMBIO DE SKIN
@export var variantes_skin: Array[SpriteFrames] = []
@onready var sprite = $Sprite

# VARIABLES DE ESTADO DEL ENEMIGO
enum EnemyState {
	IDLE,
	PREPARING_ATTACK,
	ATTACKING,
	COOLDOWN
}

@export var attack_range_min := 180.0
@export var attack_range_max := 260.0
@export var preparation_time := 0.5
@export var attack_cooldown := 2.5

var current_state := EnemyState.IDLE
var attack_timer := 0.0
var attack_direction := Vector2.ZERO

# REFERENCIAS DE VIDA Y MUERTE
@onready var entidad: Entidad = $Entidad


func _ready():
	entidad.entidad_muerta.connect(morir)

	$SpawnPoint.active = false

	if variantes_skin.size() > 0:
		sprite.sprite_frames = variantes_skin.pick_random()
		sprite.play("idle")


# DETECCIÓN Y APUNTADO
func _physics_process(_delta):
	if is_instance_valid(target):
		$SpawnPoint.active = true

		# Apuntar hacia el Lobizón
		$SpawnPoint.look_at(target.global_position)

		# Girar el sprite hacia el Lobizón
		sprite.flip_h = target.global_position.x > global_position.x

	else:
		target = null
		$SpawnPoint.active = false


# DETECTAR CUANDO ENTRA AL ÁREA
func _on_deteccion_body_entered(body: Node2D) -> void:
	if body.is_in_group("lobizon") and body is CharacterBody2D:
		target = body
		mostrar_globo()


# DETECTAR CUANDO SALE DEL ÁREA
func _on_deteccion_body_exited(body: Node2D) -> void:
	if body == target:
		target = null
		$SpawnPoint.active = false


# MOSTRAR Y ANIMAR LOS DIÁLOGOS
func mostrar_globo():
	label_dialogo.text = dialogos_lobizon.pick_random()

	globo_dialogo.visible = true
	globo_dialogo.modulate.a = 0
	globo_dialogo.position.y = 0

	if tween_dialogo and tween_dialogo.is_running():
		tween_dialogo.kill()

	# APARICIÓN
	tween_dialogo = create_tween()
	tween_dialogo.set_parallel(true)

	tween_dialogo.tween_property(
		globo_dialogo, "modulate:a", 1.0, 0.3
	)

	tween_dialogo.tween_property(
		globo_dialogo, "position:y", -35.0, 0.3
	)

	await tween_dialogo.finished

	# MANTENER VISIBLE
	await get_tree().create_timer(2.0).timeout

	# DESAPARICIÓN
	tween_dialogo = create_tween()

	tween_dialogo.tween_property(
		globo_dialogo, "modulate:a", 0.0, 0.3
	)

	await tween_dialogo.finished

	globo_dialogo.visible = false


# RECIBIR DAÑO
func recibir_danio(cantidad: float):
	entidad.recibir_danio(cantidad)


# MORIR
func morir():
	print("¡El aldeano fue derrotado!")
	queue_free()
