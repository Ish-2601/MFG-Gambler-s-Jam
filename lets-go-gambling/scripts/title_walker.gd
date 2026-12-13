extends AnimatedSprite2D

@export var speed: float = 60.0
@export var left_x: float = 120.0
@export var right_x: float = 1032.0
@export var rest_time: float = 1.5
@export var art_faces_left := false

var direction := 1.0
var rest_left: float = 0.0

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if rest_left > 0.0:
		rest_left -= delta
		play("stand")
		return
	play("walk_side")
	flip_h = (direction < 0.0) != art_faces_left
	position.x += direction * speed * delta
	if position.x >= right_x or position.x <= left_x:
		position.x = clampf(position.x, left_x, right_x)
		direction = -direction
		rest_left = rest_time
