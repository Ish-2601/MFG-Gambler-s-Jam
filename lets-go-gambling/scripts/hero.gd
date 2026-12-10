extends CharacterBody2D

@export var speed: float = 110.0
@export var attack_range: float = 80.0
@export var keep_distance: float = 60.0
@export var danger_radius: float = 180.0
@export var crowd_limit: int = 4
@export var wall_margin: float = 150.0  # CHANGED: was 100
@export var wall_strength: float = 2.0  # NEW
@export var center_pull: float = 1.5  # NEW

#Max health and current health if that wasn't entirely obvious ;-;
@export var healthMax: float = 100.0
@export var currentHealth = healthMax

func _physics_process(_delta: float) -> void:
	var enemies := get_tree().get_nodes_in_group("enemies")

	var nearest: Node2D = null
	var nearest_distance := INF
	var away := Vector2.ZERO
	var nearby_count := 0

	if Input.is_action_just_pressed("test_damage"):
		takeDamage(3)
		print(currentHealth)

	for enemy: Node2D in enemies:
		var distance := global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy
		if distance < danger_radius:
			nearby_count += 1
			var closeness := 1.0 - distance / danger_radius
			away += enemy.global_position.direction_to(global_position) * closeness

	var screen_center := get_viewport_rect().size / 2  # NEW
	var edge_amount := global_position.distance_to(screen_center) / screen_center.length()  # NEW
	away += global_position.direction_to(screen_center) * edge_amount * center_pull  # NEW

	var direction := Vector2.ZERO
	if nearby_count > crowd_limit:
		direction = away.normalized()
	elif nearest != null:
		var to_enemy := global_position.direction_to(nearest.global_position)
		if nearest_distance > attack_range:
			direction = to_enemy
		elif nearest_distance < keep_distance:
			direction = away.normalized()

	direction += wall_push() * wall_strength  # CHANGED: multiplied by wall_strength
	velocity = direction.normalized() * speed
	move_and_slide()

	global_position = global_position.clamp(Vector2.ZERO, get_viewport_rect().size)

func wall_push() -> Vector2:
	var screen := get_viewport_rect().size
	var push := Vector2.ZERO
	if global_position.x < wall_margin:
		push.x += 1.0 - global_position.x / wall_margin
	if global_position.x > screen.x - wall_margin:
		push.x -= 1.0 - (screen.x - global_position.x) / wall_margin
	if global_position.y < wall_margin:
		push.y += 1.0 - global_position.y / wall_margin
	if global_position.y > screen.y - wall_margin:
		push.y -= 1.0 - (screen.y - global_position.y) / wall_margin
	return push

func _draw() -> void:
	draw_arc(Vector2.ZERO, danger_radius, 0, TAU, 48, Color.YELLOW, 2.0)
	draw_arc(Vector2.ZERO, attack_range, 0, TAU, 48, Color.RED, 2.0)
	draw_arc(Vector2.ZERO, keep_distance, 0, TAU, 48, Color.CYAN, 2.0)

# Makes the health drop wow
func takeDamage(damage):
	if currentHealth > 0 and damage < currentHealth:
		currentHealth = currentHealth - damage
	elif damage >= currentHealth:
			currentHealth = 0
