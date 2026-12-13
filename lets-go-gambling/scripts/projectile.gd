extends Area2D

@export var speed: float = 500.0
@export var lifetime: float = 3.0
@export var frame_time: float = 0.08

var direction := Vector2.RIGHT
var damage: float = 8.0
var has_hit := false
var frame_timer: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

	frame_timer += delta
	if frame_timer >= frame_time:
		frame_timer -= frame_time
		$Sprite2D.frame = ($Sprite2D.frame + 1) % $Sprite2D.hframes

func _on_body_entered(body: Node2D) -> void:
	if has_hit or not body.is_in_group("enemies"):
		return
	has_hit = true
	body.take_damage(damage)
	queue_free()
