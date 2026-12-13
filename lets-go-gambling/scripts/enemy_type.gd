class_name EnemyType
extends Resource

@export var display_name: String = "Enemy"
@export var scene: PackedScene
@export var cost: int = 1
@export var health: float = 20.0
@export var damage: float = 4.0
@export var speed: float = 70.0
@export var xp_value: int = 1
@export var color: Color = Color.WHITE
@export var size: float = 1.0
@export var poison: bool = false
@export var summary: String = ""
@export_multiline var description: String = ""

@export_group("Boss dialogue")
@export var portrait: Texture2D
@export var portrait_happy: Texture2D
@export var portrait_spooked: Texture2D
@export_multiline var intro_line: String = ""
@export_multiline var victory_line: String = ""
@export_multiline var defeat_line: String = ""
