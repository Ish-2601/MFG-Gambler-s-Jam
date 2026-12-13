extends CharacterBody2D

signal died

@export var speed: float = 110.0
@export var attack_range: float = 80.0
@export var keep_distance: float = 60.0#If any enemy gets closer than this, you dip
@export var danger_radius: float = 180.0#Enemy inside this is close and our mc shits itself
@export var crowd_limit: int = 4#This many enemiees come he DIPS
@export var wall_margin: float = 150.0#How close from the wall he gets before he gets pushed away
@export var wall_strength: float = 2.0#How hard the wall pushes him
@export var center_pull: float = 1.5#How hard the center pulls him towards like the middle of the scren

@export var slash_damage: float = 10.0
@export var slash_cooldown: float = 0.8
@export var slash_arc_degrees: float = 120.0

@export var health_per_level: float = 10.0
@export var damage_per_level: float = 2.0

# Max health, current health, and damage remaining 
# (after damage resets in the gainCoins function) if that wasn't entirely obvious ;-;
@export var healthMax: float = 100.0
var currentHealth: float
var damageRemainder = 0

#Coins the actual user has
var coinCount = 0

var level: int = 1
var xp: int = 0
var damage_this_wave: float = 0.0

var slash_timer: float = 0.0
var slash_visual_time: float = 0.0
var slash_direction := Vector2.RIGHT

func _ready() -> void:
	currentHealth = healthMax#Starting health is the max health we put above


func _physics_process(delta: float) -> void:
	var enemies := get_tree().get_nodes_in_group("enemies") #list every enemy in the game

	var nearest: Node2D = null#Closest enemy 
	var nearest_distance := INF#How far the closest enemy is (starts at infinity(haha gojo)
	var away := Vector2.ZERO#Arrow pointing away from nearby enemies
	var nearby_count := 0#How many enemies are inside the yellow circle

	if Input.is_action_just_pressed("test_damage"):
		takeDamage(3)
		print(currentHealth)
		print(coinCount)

# Finds enemy based on distance
	for enemy: Node2D in enemies:#Looks at every enemy
		var distance := global_position.distance_to(enemy.global_position)#Is this the closest enemy so far? Remember it
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy#Is it inside the yellow circle? Count it and add a "get away from it" arrow
		if distance < danger_radius:#1 = right next to him and 0 = edge of circle
			nearby_count += 1
			var closeness := 1.0 - distance / danger_radius
			away += enemy.global_position.direction_to(global_position) * closeness#Make running away lean toward the middle of the screen (stronger near corners)

	var screen_center := get_viewport_rect().size / 2
	var edge_amount := global_position.distance_to(screen_center) / screen_center.length()
	away += global_position.direction_to(screen_center) * edge_amount * center_pull

	var direction := Vector2.ZERO#Decide which way to move
	if nearby_count > crowd_limit:#Too crowded: run away
		direction = away.normalized()
	elif nearest != null:
		var to_enemy := global_position.direction_to(nearest.global_position)
		if nearest_distance > attack_range:#Closest enemy is too far than walk toward it
			direction = to_enemy
		elif nearest_distance < keep_distance:#Closest enemy is too close than step back
			direction = away.normalized()#Otherwise, enemy is in the sweet spot, stand still

	direction += wall_push() * wall_strength
	velocity = direction.normalized() * speed
	move_and_slide()

	global_position = global_position.clamp(Vector2.ZERO, get_viewport_rect().size)

	slash_timer -= delta
	if slash_timer <= 0.0 and nearest != null and nearest_distance <= attack_range:
		slash(nearest, enemies)
		slash_timer = slash_cooldown

	if slash_visual_time > 0.0:
		slash_visual_time -= delta
		queue_redraw()

# Tells the direction of where to swing by using the global psotion of the target
# Swings at closest
func slash(target: Node2D, enemies: Array[Node]) -> void:
	slash_direction = global_position.direction_to(target.global_position)
	var half_arc := deg_to_rad(slash_arc_degrees) / 2.0
	for enemy: Node2D in enemies:
		var offset := enemy.global_position - global_position
		if offset.length() <= attack_range and absf(slash_direction.angle_to(offset)) <= half_arc:
			enemy.take_damage(slash_damage)
	slash_visual_time = 0.15
	queue_redraw()


func xp_to_next_level() -> int:
	return 5 + level * 5


func gain_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_next_level():
		xp -= xp_to_next_level()
		level_up()
	queue_redraw()

func level_up() -> void:
	level += 1
	healthMax += health_per_level
	currentHealth += health_per_level
	slash_damage += damage_per_level
	print("Level up! Now level ", level)

func heal(amount: float) -> void:
	currentHealth = minf(currentHealth + amount, healthMax)
	queue_redraw()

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

	if slash_visual_time > 0.0:
		var angle := slash_direction.angle()
		var half_arc := deg_to_rad(slash_arc_degrees) / 2.0
		draw_arc(Vector2.ZERO, attack_range, angle - half_arc, angle + half_arc, 24, Color.WHITE, 6.0)

	var bar_width := 50.0
	var fill := bar_width * currentHealth / healthMax
	draw_rect(Rect2(-bar_width / 2.0, -45.0, bar_width, 6.0), Color.DARK_RED)
	draw_rect(Rect2(-bar_width / 2.0, -45.0, fill, 6.0), Color.GREEN)

	var xp_fill := bar_width * float(xp) / xp_to_next_level()
	draw_rect(Rect2(-bar_width / 2.0, -38.0, bar_width, 3.0), Color.DIM_GRAY)
	draw_rect(Rect2(-bar_width / 2.0, -38.0, xp_fill, 3.0), Color.DODGER_BLUE)

	draw_string(ThemeDB.fallback_font, Vector2(-bar_width / 2.0, -50.0), "Lv " + str(level), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)

# Makes the health drop wow
func takeDamage(damage: float) -> void:
	if currentHealth <= 0.0:
		return
	var before := currentHealth
	currentHealth = maxf(currentHealth - damage, 0.0)
	gainCoins(int(damage))
	damage_this_wave += before - currentHealth
	queue_redraw()

	if currentHealth == 0.0:
		print("The hero died")
		died.emit()
		queue_free()

# Gain coins 
# The parameter is connected to the takeDamage function by the damage parameter
func gainCoins(damageTaken) -> void:
	damageRemainder += damageTaken
	if damageRemainder >= 10:
		coinCount += int(damageRemainder) / 10
		damageRemainder = int(damageRemainder) % 10
