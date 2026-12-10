extends CharacterBody2D

@export var speed: float = 70.0
@export var max_health: float = 20.0
@export var attack_range: float = 70.0
@export var slash_damage: float = 4.0
@export var slash_cooldown: float = 1.2
@export var slash_arc_degrees: float = 120.0
@export var xp_value: int = 1

var hero: Node2D
var health: float
var slash_timer: float = 0.0
var slash_visual_time: float = 0.0
var slash_direction := Vector2.RIGHT

func _ready() -> void:
	hero = get_tree().get_first_node_in_group("hero")
	health = max_health

func _physics_process(delta: float) -> void:
	if slash_visual_time > 0.0:
		slash_visual_time -= delta
		queue_redraw()

	if not is_instance_valid(hero):
		return
	velocity = global_position.direction_to(hero.global_position) * speed
	move_and_slide()

	slash_timer -= delta
	if slash_timer <= 0.0 and global_position.distance_to(hero.global_position) <= attack_range:
		slash()
		slash_timer = slash_cooldown

func slash() -> void:
	slash_direction = global_position.direction_to(hero.global_position)
	hero.takeDamage(slash_damage)
	slash_visual_time = 0.15
	queue_redraw()

func take_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health -= amount
	queue_redraw()
	if health <= 0.0:
		if is_instance_valid(hero):
			hero.gain_xp(xp_value)
		queue_free()

func _draw() -> void:
	if slash_visual_time > 0.0:
		var angle := slash_direction.angle()
		var half_arc := deg_to_rad(slash_arc_degrees) / 2.0
		draw_arc(Vector2.ZERO, attack_range, angle - half_arc, angle + half_arc, 24, Color.ORANGE_RED, 4.0)

	var bar_width := 40.0
	var fill := bar_width * health / max_health
	draw_rect(Rect2(-bar_width / 2.0, -45.0, bar_width, 5.0), Color.DARK_RED)
	draw_rect(Rect2(-bar_width / 2.0, -45.0, fill, 5.0), Color.GREEN)
