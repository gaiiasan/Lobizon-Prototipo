extends Resource
class_name ChapterData

# Identificador interno del capítulo.
@export var chapter_id: StringName

# Información que se muestra al jugador.
@export var chapter_title: String
@export var subtitle: String
@export_multiline var intro_text: String

# Escena que se cargará al iniciar este capítulo.
@export var chapter_scene: PackedScene

# Tipo de contenido.
@export_enum("Combate", "Cinemática")
var content_type: String = "Combate"

# Indica si es el tutorial inicial.
@export var is_tutorial: bool = false
