extends Enemy

@export var swing_range: float = 170.0
@export var swing_damage: float = 25.0
@export var swing_cooldown: float = 5.0
@export var swing_windup: float = 0.8
@export var swing_arc_degrees: float = 160.0

@export var leap_min_distance: float = 220.0
@export var leap_damage: float = 20.0
@export var leap_cooldown: float = 7.0
@export var leap_windup: float = 0.6
@export var leap_duration: float = 0.6
@export var leap_height: float = 120.0
@export var landing_radius: float = 130.0

var swing_timer: float = 3.0
var windup_left: float = 0.0
var swing_flash: float = 0.0
var swing_direction := Vector2.RIGHT

var leap_timer: float = 5.0
var leap_windup_left: float = 0.0
var leap_time_left: float = 0.0
var leap_start := Vector2.ZERO
var leap_target := Vector2.ZERO
var landing_flash: float = 0.0

func _physics_process(delta: float) -> void:
	if swing_flash > 0.0:
		swing_flash -= delta
		queue_redraw()
	if landing_flash > 0.0:
		landing_flash -= delta
		queue_redraw()

	if not is_instance_valid(hero):
		return

	if leap_time_left > 0.0:
		leap_time_left -= delta
		var progress := clampf(1.0 - leap_time_left / leap_duration, 0.0, 1.0)
		global_position = leap_start.lerp(leap_target, progress)
		$Sprite2D.position.y = -sin(progress * PI) * leap_height
		queue_redraw()
		if leap_time_left <= 0.0:
			land()
		return

	if leap_windup_left > 0.0:
		leap_windup_left -= delta
		queue_redraw()
		if leap_windup_left <= 0.0:
			leap_start = global_position
			leap_time_left = leap_duration
		return

	if windup_left > 0.0:
		windup_left -= delta
		queue_redraw()
		if windup_left <= 0.0:
			big_swing()
		return

	super(delta)

	swing_timer -= delta
	leap_timer -= delta
	var distance := global_position.distance_to(hero.global_position)
	if leap_timer <= 0.0 and distance >= leap_min_distance:
		leap_target = hero.global_position
		leap_windup_left = leap_windup
	elif swing_timer <= 0.0 and distance <= swing_range:
		swing_direction = global_position.direction_to(hero.global_position)
		windup_left = swing_windup

func big_swing() -> void:
	swing_timer = swing_cooldown
	swing_flash = 0.25
	var offset := hero.global_position - global_position
	var half_arc := deg_to_rad(swing_arc_degrees) / 2.0
	if offset.length() <= swing_range and absf(swing_direction.angle_to(offset)) <= half_arc:
		hero.takeDamage(swing_damage)
	queue_redraw()

func land() -> void:
	global_position = leap_target
	$Sprite2D.position.y = 0.0
	leap_timer = leap_cooldown
	landing_flash = 0.3
	if global_position.distance_to(hero.global_position) <= landing_radius:
		hero.takeDamage(leap_damage)
		var push_direction := global_position.direction_to(hero.global_position)
		if push_direction == Vector2.ZERO:
			push_direction = Vector2.RIGHT.rotated(randf() * TAU)
		hero.global_position = global_position + push_direction * landing_radius
	queue_redraw()

func _draw() -> void:
	super()
	var angle := swing_direction.angle()
	var half_arc := deg_to_rad(swing_arc_degrees) / 2.0
	if windup_left > 0.0:
		var cone := PackedVector2Array([Vector2.ZERO])
		for i in 17:
			cone.append(Vector2.from_angle(angle - half_arc + 2.0 * half_arc * i / 16.0) * swing_range)
		draw_colored_polygon(cone, Color(1, 0, 0, 0.3))
	if swing_flash > 0.0:
		draw_arc(Vector2.ZERO, swing_range, angle - half_arc, angle + half_arc, 32, Color.WHITE, 10.0)

	if leap_windup_left > 0.0 or leap_time_left > 0.0:
		draw_circle(to_local(leap_target), landing_radius, Color(1, 0, 0, 0.3))
	if landing_flash > 0.0:
		draw_arc(Vector2.ZERO, landing_radius, 0, TAU, 48, Color.WHITE, 8.0)
