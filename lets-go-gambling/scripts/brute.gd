extends "res://scripts/walking_enemy.gd"

@export var pound_range: float = 110.0
@export var pound_radius: float = 130.0
@export var pound_windup: float = 0.8

var windup_left: float = 0.0

func _physics_process(delta: float) -> void:
	if windup_left > 0.0:
		windup_left -= delta
		queue_redraw()
		if windup_left <= 0.0:
			pound()
		return
	super(delta)

func can_attack() -> bool:
	return global_position.distance_to(hero.global_position) <= pound_range

func attack() -> void:
	windup_left = pound_windup

func pound() -> void:
	flash_ring(pound_radius, Color.WHITE)
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		camera.shake(5.0)
	if is_instance_valid(hero) and global_position.distance_to(hero.global_position) <= pound_radius:
		hit_hero(slash_damage)

func dodge_direction(point: Vector2) -> Vector2:
	if windup_left > 0.0 and point.distance_to(global_position) <= pound_radius + 20.0:
		return global_position.direction_to(point)
	return Vector2.ZERO

func _draw() -> void:
	super()
	if windup_left > 0.0:
		var progress := 1.0 - windup_left / pound_windup
		draw_circle(Vector2.ZERO, pound_radius, Color(1, 0, 0, 0.15))
		draw_circle(Vector2.ZERO, pound_radius * progress, Color(1, 0, 0, 0.2))
