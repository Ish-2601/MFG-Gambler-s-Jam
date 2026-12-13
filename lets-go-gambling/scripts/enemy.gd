class_name Enemy
extends CharacterBody2D

@export var attack_range: float = 85.0
@export var slash_cooldown: float = 1.2
@export var slash_arc_degrees: float = 120.0
@export var art_faces_left: bool = false
@export var turn_delay: float = 0.5
@export var turn_threshold: float = 30.0

const DAMAGE_NUMBER := preload("res://scenes/damage_number.tscn")

var type: EnemyType
var speed: float = 70.0
var max_health: float = 20.0
var slash_damage: float = 4.0
var xp_value: int = 1
var extra_size: float = 0.0

var hero: Node2D
var health: float
var slash_timer: float = 0.0
var slash_visual_time: float = 0.0
var slash_direction := Vector2.RIGHT
var turn_timer: float = 0.0
var ring_time: float = 0.0
var ring_radius: float = 0.0
var ring_color := Color.WHITE
var facing_left := false

func setup(new_type: EnemyType) -> void:
	type = new_type
	speed = type.speed
	max_health = type.health
	slash_damage = type.damage
	xp_value = type.xp_value
	extra_size = 32.0 * (type.size - 1.0)
	attack_range += extra_size

func _ready() -> void:
	hero = get_tree().get_first_node_in_group("hero")
	health = max_health
	if type != null:
		$Sprite2D.scale *= type.size
		$Sprite2D.modulate = type.color
		$CollisionShape2D.scale *= type.size
	face(false)

func _physics_process(delta: float) -> void:
	if slash_visual_time > 0.0:
		slash_visual_time -= delta
		queue_redraw()
	if ring_time > 0.0:
		ring_time -= delta
		queue_redraw()

	if not is_instance_valid(hero):
		return
	velocity = move_direction() * speed
	move_and_slide()
	update_facing(delta)

	slash_timer -= delta
	if slash_timer <= 0.0 and can_attack():
		attack()
		slash_timer = slash_cooldown

func move_direction() -> Vector2:
	return global_position.direction_to(hero.global_position)

func can_attack() -> bool:
	return global_position.distance_to(hero.global_position) <= attack_range

func attack() -> void:
	slash()

func update_facing(delta: float) -> void:
	turn_timer -= delta
	var side := hero.global_position.x - global_position.x
	var wants_left := side < 0.0
	if absf(side) > turn_threshold and wants_left != facing_left and turn_timer <= 0.0:
		face(wants_left)
		turn_timer = turn_delay

func face(left: bool) -> void:
	facing_left = left
	$Sprite2D.flip_h = left != art_faces_left

func slash() -> void:
	slash_direction = global_position.direction_to(hero.global_position)
	hit_hero(slash_damage)
	slash_visual_time = 0.15
	queue_redraw()

func hit_hero(amount: float) -> void:
	play_attack_sound()
	hero.takeDamage(amount)
	if type != null and type.poison:
		hero.poison()

func play_attack_sound() -> void:
	$AttackSound.pitch_scale = randf_range(0.85, 1.15)
	$AttackSound.play()

func flash_ring(radius: float, color: Color) -> void:
	ring_radius = radius
	ring_color = color
	ring_time = 0.3
	queue_redraw()

func take_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health -= amount
	queue_redraw()
	show_damage_number(amount)
	create_tween().tween_property($Sprite2D, "self_modulate", Color.WHITE, 0.15).from(Color(3, 3, 3))
	if health <= 0.0:
		die()

func show_damage_number(amount: float) -> void:
	var number := DAMAGE_NUMBER.instantiate()
	number.amount = amount
	number.position = global_position + Vector2(randf_range(-12.0, 12.0), -55.0)
	get_parent().add_child(number)

func die() -> void:
	if is_instance_valid(hero):
		hero.gain_xp(xp_value)
	remove_from_group("enemies")
	$CollisionShape2D.set_deferred("disabled", true)
	set_physics_process(false)
	$DeathSound.play()
	var tween := create_tween().set_parallel()
	tween.tween_property($Sprite2D, "scale", $Sprite2D.scale * 1.4, 0.15)
	tween.tween_property(self, "modulate:a", 0.0, 0.15)
	tween.chain().tween_callback(queue_free).set_delay(0.4)

func _draw() -> void:
	if slash_visual_time > 0.0:
		var angle := slash_direction.angle()
		var half_arc := deg_to_rad(slash_arc_degrees) / 2.0
		draw_arc(Vector2.ZERO, attack_range, angle - half_arc, angle + half_arc, 24, Color.ORANGE_RED, 4.0)

	if ring_time > 0.0:
		var progress := 1.0 - ring_time / 0.3
		var color := ring_color
		color.a = 1.0 - progress
		draw_arc(Vector2.ZERO, ring_radius * (0.6 + 0.4 * progress), 0, TAU, 32, color, 4.0)

	var bar_width := 40.0 + extra_size
	var bar_y := -45.0 - extra_size
	var fill := bar_width * maxf(health, 0.0) / max_health
	draw_rect(Rect2(-bar_width / 2.0, bar_y, bar_width, 5.0), Color.DARK_RED)
	draw_rect(Rect2(-bar_width / 2.0, bar_y, fill, 5.0), Color.GREEN)
