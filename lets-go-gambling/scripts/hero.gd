extends CharacterBody2D

signal died
signal stats_changed

@export var speed: float = 110.0
@export var attack_range: float = 80.0
@export var keep_distance: float = 60.0#If any enemy gets closer than this, you dip
@export var danger_radius: float = 180.0#Enemy inside this is close and our mc shits itself
@export var crowd_limit: int = 4#This many enemiees come he DIPS
@export var wall_margin: float = 150.0#How close from the wall he gets before he gets pushed away
@export var wall_strength: float = 2.0#How hard the wall pushes him
@export var center_pull: float = 1.5#How hard the center pulls him towards like the middle of the scren

@export var strafe_switch_time: float = 2.0
@export var dodge_reaction: float = 0.25
@export var voice_chance: float = 0.3

@export var turn_delay: float = 0.3
@export var turn_threshold: float = 20.0
@export var idle_delay: float = 0.2
@export var art_faces_left := true

@export var slash_damage: float = 10.0
@export var slash_cooldown: float = 0.8
@export var slash_arc_degrees: float = 120.0

@export var projectile_scene: PackedScene
@export var projectile_unlock_level: int = 3
@export var projectile_damage: float = 8.0
@export var projectile_cooldown: float = 1.5

@export var spin_unlock_level: int = 6
@export var spin_radius: float = 110.0
@export var spin_damage: float = 12.0
@export var spin_cooldown: float = 4.0

@export var poison_damage_per_second: float = 3.0
@export var poison_duration: float = 3.0

@export var health_per_level: float = 10.0
@export var damage_per_level: float = 2.0

#Max health and current health if that wasn't entirely obvious ;-;
@export var healthMax: float = 100.0
var currentHealth: float

var level: int = 1
var xp: float = 0.0
var xp_multiplier: float = 1.0
var damage_this_wave: float = 0.0
var level_text: String = ""
var level_text_time: float = 0.0
var upgrade_counts: Array[int] = [0, 0, 0, 0, 0]
var jackpots: int = 0

var slash_timer: float = 0.0
var slash_visual_time: float = 0.0
var slash_direction := Vector2.RIGHT
var projectile_timer: float = 0.0
var spin_timer: float = 0.0
var spin_visual_time: float = 0.0
var poison_time_left: float = 0.0
var turn_timer: float = 0.0
var still_time: float = 0.0
var strafe_side: float = 1.0
var strafe_timer: float = 0.0
var danger_time: float = 0.0

const DAMAGE_NUMBER := preload("res://scenes/damage_number.tscn")

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	currentHealth = healthMax#Starting health is the max health we put above

func _physics_process(delta: float) -> void:
	var enemies := get_tree().get_nodes_in_group("enemies") #list every enemy in the game

	var nearest: Node2D = null#Closest enemy 
	var nearest_distance := INF#How far the closest enemy is (starts at infinity(haha gojo)
	var away := Vector2.ZERO#Arrow pointing away from nearby enemies
	var nearby_count := 0#How many enemies are inside the yellow circle
	var dodge := Vector2.ZERO

	for enemy: Node2D in enemies:#Looks at every enemy
		var distance := global_position.distance_to(enemy.global_position)#Is this the closest enemy so far? Remember it
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy#Is it inside the yellow circle? Count it and add a "get away from it" arrow
		if distance < danger_radius:#1 = right next to him and 0 = edge of circle
			nearby_count += 1
			var closeness := 1.0 - distance / danger_radius
			away += enemy.global_position.direction_to(global_position) * closeness#Make running away lean toward the middle of the screen (stronger near corners)
		if enemy.has_method("dodge_direction"):
			dodge += enemy.dodge_direction(global_position)

	var screen_center := get_viewport_rect().size / 2
	var edge_amount := global_position.distance_to(screen_center) / screen_center.length()
	away += global_position.direction_to(screen_center) * edge_amount * center_pull

	if dodge == Vector2.ZERO:
		danger_time = 0.0
	else:
		danger_time += delta

	strafe_timer -= delta
	if strafe_timer <= 0.0:
		strafe_side = -strafe_side
		strafe_timer = strafe_switch_time

	var direction := Vector2.ZERO#Decide which way to move
	if danger_time >= dodge_reaction:
		direction = dodge.normalized()
	elif nearby_count > crowd_limit:#Too crowded: run away
		direction = away.normalized()
	elif nearest != null:
		var to_enemy := global_position.direction_to(nearest.global_position)
		if nearest_distance > attack_range:#Closest enemy is too far than walk toward it
			direction = to_enemy
		elif nearest_distance < keep_distance:#Closest enemy is too close than step back
			direction = away.normalized()#Otherwise, enemy is in the sweet spot, circle around it
		else:
			direction = to_enemy.orthogonal() * strafe_side

	direction += wall_push() * wall_strength
	velocity = direction.normalized() * speed
	move_and_slide()
	update_animation(nearest, delta)

	global_position = global_position.clamp(Vector2.ZERO, get_viewport_rect().size)

	slash_timer -= delta
	if slash_timer <= 0.0 and nearest != null and nearest_distance <= attack_range:
		slash(nearest, enemies)
		slash_timer = slash_cooldown

	projectile_timer -= delta
	if level >= projectile_unlock_level and projectile_timer <= 0.0 and nearest != null:
		shoot_projectile(nearest)
		projectile_timer = projectile_cooldown

	spin_timer -= delta
	if level >= spin_unlock_level and spin_timer <= 0.0 and nearest_distance <= spin_radius:
		spin(enemies)
		spin_timer = spin_cooldown

	if spin_visual_time > 0.0:
		spin_visual_time -= delta
		queue_redraw()

	if slash_visual_time > 0.0:
		slash_visual_time -= delta
		queue_redraw()

	if level_text_time > 0.0:
		level_text_time -= delta
		queue_redraw()

	if poison_time_left > 0.0:
		poison_time_left -= delta
		takeDamage(poison_damage_per_second * delta)
		if poison_time_left <= 0.0:
			sprite.modulate = Color.WHITE


func slash(target: Node2D, enemies: Array[Node]) -> void:
	slash_direction = global_position.direction_to(target.global_position)
	var half_arc := deg_to_rad(slash_arc_degrees) / 2.0
	for enemy: Node2D in enemies:
		var offset := enemy.global_position - global_position
		if offset.length() <= attack_range and absf(slash_direction.angle_to(offset)) <= half_arc:
			enemy.take_damage(slash_damage)
	slash_visual_time = 0.15
	queue_redraw()
	play_attack_sound()
	if randf() < voice_chance:
		say($Voices/Slash)
	sprite.stop()
	sprite.play("attack")

func spin(enemies: Array[Node]) -> void:
	for enemy: Node2D in enemies:
		if global_position.distance_to(enemy.global_position) <= spin_radius:
			enemy.take_damage(spin_damage)
	spin_visual_time = 0.25
	queue_redraw()
	$SpinSound.play()
	if randf() < voice_chance:
		say($Voices/Spin)

func play_attack_sound() -> void:
	$AttackSound.pitch_scale = randf_range(0.9, 1.1)
	$AttackSound.play()

func say(voice: AudioStreamPlayer2D) -> void:
	for other: AudioStreamPlayer2D in $Voices.get_children():
		if other.playing:
			return
	voice.play()

func shoot_projectile(target: Node2D) -> void:
	var projectile = projectile_scene.instantiate()
	projectile.direction = global_position.direction_to(target.global_position)
	projectile.damage = projectile_damage
	projectile.position = global_position
	get_parent().add_child(projectile)
	$FireballSound.pitch_scale = randf_range(0.9, 1.1)
	$FireballSound.play()
	if randf() < voice_chance:
		say($Voices/Fireball)

func xp_to_next_level() -> int:
	return 5 + level * 5


func gain_xp(amount: float) -> void:
	xp += amount * xp_multiplier
	while xp >= xp_to_next_level():
		xp -= xp_to_next_level()
		level_up()
	queue_redraw()
	stats_changed.emit()

func level_up() -> void:
	level += 1
	healthMax += health_per_level
	currentHealth += health_per_level
	slash_damage += damage_per_level
	var roll := randi_range(1, 6)
	var text := ""
	if roll == 6:
		$JackpotSound.play()
		jackpots += 1
		text = "JACKPOT! " + apply_upgrade(randi_range(1, 5)) + " & " + apply_upgrade(randi_range(1, 5))
	else:
		$DiceSound.play()
		text = apply_upgrade(roll)
	level_text = "Rolled %d: %s" % [roll, text]
	if level == projectile_unlock_level:
		level_text = "New attack: fireball! " + level_text
	elif level == spin_unlock_level:
		level_text = "New attack: spin! " + level_text
	level_text_time = 2.0
	queue_redraw()
	stats_changed.emit()

func apply_upgrade(roll: int) -> String:
	upgrade_counts[roll - 1] += 1
	match roll:
		1:
			healthMax += 20.0
			currentHealth += 20.0
			return "+20 health"
		2:
			slash_damage += 4.0
			return "+4 damage"
		3:
			slash_cooldown = maxf(slash_cooldown * 0.85, 0.3)
			return "faster slash"
		4:
			speed += 15.0
			return "+15 speed"
		_:
			slash_arc_degrees = minf(slash_arc_degrees + 20.0, 300.0)
			return "wider slash"

func update_animation(nearest: Node2D, delta: float) -> void:
	turn_timer -= delta
	var face_x := 0.0
	if sprite.animation == "attack" and sprite.is_playing():
		if nearest != null:
			face_x = nearest.global_position.x - global_position.x
	elif velocity.length() > 1.0:
		still_time = 0.0
		if absf(velocity.x) > absf(velocity.y):
			sprite.play("walk_side")
		else:
			sprite.play("walk_down")
		face_x = velocity.x
	else:
		still_time += delta
		if still_time >= idle_delay:
			sprite.play("stand")
		if nearest != null:
			face_x = nearest.global_position.x - global_position.x

	var flip := (face_x < 0.0) != art_faces_left
	if absf(face_x) > turn_threshold and flip != sprite.flip_h and turn_timer <= 0.0:
		sprite.flip_h = flip
		turn_timer = turn_delay

func stats_text() -> String:
	var text := "Level %d      XP %d / %d\n" % [level, floori(xp), xp_to_next_level()]
	text += "Health %d / %d      Speed %d" % [ceili(currentHealth), roundi(healthMax), roundi(speed)]
	return text

func attacks_text() -> String:
	var text := "Slash: %d dmg, every %.2f s, %d° wide\n" % [roundi(slash_damage), slash_cooldown, roundi(slash_arc_degrees)]
	if level >= projectile_unlock_level:
		text += "Fireball: %d dmg, every %.1f s\n" % [roundi(projectile_damage), projectile_cooldown]
	else:
		text += "Fireball: LOCKED until level %d\n" % projectile_unlock_level
	if level >= spin_unlock_level:
		text += "Spin: %d dmg around him, every %.1f s" % [roundi(spin_damage), spin_cooldown]
	else:
		text += "Spin: LOCKED until level %d" % spin_unlock_level
	return text

func dice_text() -> String:
	var names := ["+20 max health", "+4 slash damage", "faster slash", "+15 move speed", "wider slash"]
	var text := ""
	for i in names.size():
		text += "%d  %s   x%d\n" % [i + 1, names[i], upgrade_counts[i]]
	text += "6  JACKPOT: two bonuses   x%d" % jackpots
	return text

func poison() -> void:
	poison_time_left = poison_duration
	sprite.modulate = Color(0.55, 1, 0.55)

func heal(amount: float) -> void:
	currentHealth = minf(currentHealth + amount, healthMax)
	queue_redraw()
	stats_changed.emit()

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
	if slash_visual_time > 0.0:
		var angle := slash_direction.angle()
		var half_arc := deg_to_rad(slash_arc_degrees) / 2.0
		draw_arc(Vector2.ZERO, attack_range, angle - half_arc, angle + half_arc, 24, Color.WHITE, 6.0)

	if spin_visual_time > 0.0:
		draw_arc(Vector2.ZERO, spin_radius, 0, TAU, 48, Color.WHITE, 8.0)

	var bar_width := 50.0
	var fill := bar_width * currentHealth / healthMax
	draw_rect(Rect2(-bar_width / 2.0, -68.0, bar_width, 6.0), Color.DARK_RED)
	draw_rect(Rect2(-bar_width / 2.0, -68.0, fill, 6.0), Color.GREEN)

	var xp_fill := bar_width * float(xp) / xp_to_next_level()
	draw_rect(Rect2(-bar_width / 2.0, -61.0, bar_width, 3.0), Color.DIM_GRAY)
	draw_rect(Rect2(-bar_width / 2.0, -61.0, xp_fill, 3.0), Color.DODGER_BLUE)

	draw_string(ThemeDB.fallback_font, Vector2(-bar_width / 2.0, -73.0), "Lv " + str(level), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)

	if level_text_time > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(-150.0, -88.0), level_text, HORIZONTAL_ALIGNMENT_CENTER, 300.0, 16, Color.GOLD)


# Makes the health drop wow
func takeDamage(damage: float) -> void:
	if currentHealth <= 0.0:
		return
	var before := currentHealth
	currentHealth = maxf(currentHealth - damage, 0.0)
	damage_this_wave += before - currentHealth
	queue_redraw()
	stats_changed.emit()
	if damage >= 1.0:
		create_tween().tween_property(sprite, "self_modulate", Color.WHITE, 0.25).from(Color.RED)
		show_damage_number(damage)
		say($Voices/Hurt)
	if currentHealth == 0.0:
		died.emit()
		die()

func show_damage_number(amount: float) -> void:
	var number := DAMAGE_NUMBER.instantiate()
	number.amount = amount
	number.color = Color(1, 0.4, 0.4)
	number.position = global_position + Vector2(randf_range(-12.0, 12.0), -95.0)
	get_parent().add_child(number)

func die() -> void:
	set_physics_process(false)
	remove_from_group("hero")
	for voice: AudioStreamPlayer2D in $Voices.get_children():
		voice.stop()
	$Voices/Death.play()
	var tween := create_tween().set_parallel()
	tween.tween_property(sprite, "rotation", PI / 2.0, 0.5)
	tween.tween_property(self, "modulate:a", 0.0, 0.6).set_delay(0.6)
	tween.chain().tween_callback(queue_free)
