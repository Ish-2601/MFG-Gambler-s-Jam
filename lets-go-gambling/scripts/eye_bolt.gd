extends Area2D

@export var speed: float = 260.0
@export var lifetime: float = 3.0
@export var radius: float = 7.0
@export var color := Color(1, 0.3, 0.4)

var direction := Vector2.RIGHT
var damage: float = 5.0
var poison := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("hero"):
		body.takeDamage(damage)
		if poison:
			body.poison()
		queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
	draw_circle(Vector2.ZERO, radius * 0.45, Color.WHITE)
