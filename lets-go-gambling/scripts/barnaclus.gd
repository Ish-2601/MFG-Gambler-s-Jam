extends Enemy

@export var swing_range: float = 170.0
@export var swing_damage: float = 25.0
@export var swing_cooldown: float = 5.0
@export var swing_windup: float = 0.8
@export var swing_arc_degrees: float = 160.0
@export var swing_time: float = 0.15
@export var blade_fade_time: float = 0.2
@export var blade_pullback_degrees: float = 30.0

@export var leap_min_distance: float = 220.0
@export var leap_damage: float = 20.0
@export var leap_cooldown: float = 7.0
@export var leap_windup: float = 0.6
@export var leap_duration: float = 0.6
@export var leap_height: float = 120.0
@export var landing_radius: float = 130.0

@export var hop_rest_time: float = 0.5
@export var hop_time: float = 0.45
@export var hop_height: float = 40.0
@export var squash_amount: float = 0.25
@export var dodge_margin: float = 30.0

@export var walk_sheet: Texture2D
@export var walk_frames: int = 8
@export var attack_sheet: Texture2D
@export var attack_frames: int = 12
@export var frame_time: float = 0.1

@export var rage_speed_scale: float = 1.3
@export var rage_cooldown_scale: float = 0.85
@export var rage_color: Color = Color(1, 0.55, 0.55)

var swing_timer: float = 3.0
var windup_left: float = 0.0
var swing_clock: float = 99.0
var swing_direction := Vector2.RIGHT

var leap_timer: float = 5.0
var leap_windup_left: float = 0.0
var leap_time_left: float = 0.0
var leap_start := Vector2.ZERO
var leap_target := Vector2.ZERO
var landing_flash: float = 0.0

var hop_clock: float = 0.0
var hop_speed: float
var base_scale: Vector2
var frame_clock: float = 0.0
var enraged := false

func _ready() -> void:
	super()
	base_scale = $Sprite2D.scale
	hop_speed = speed * (hop_rest_time + hop_time) / hop_time
	$Blade.set_point_position(1, Vector2(swing_range, 0))

func _physics_process(delta: float) -> void:
	if landing_flash > 0.0:
		landing_flash -= delta
		queue_redraw()
	update_body()
	update_blade(delta)
	update_frames(delta)

	if not is_instance_valid(hero):
		return

	if leap_time_left > 0.0:
		leap_time_left -= delta
		var progress := clampf(1.0 - leap_time_left / leap_duration, 0.0, 1.0)
		global_position = leap_start.lerp(leap_target, progress)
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

	hop_clock += delta
	if hop_clock >= hop_rest_time + hop_time:
		hop_clock = 0.0
	speed = hop_speed if hop_clock >= hop_rest_time else 0.0
	super(delta)

	swing_timer -= delta
	leap_timer -= delta
	if hop_clock >= hop_rest_time:
		return
	var distance := global_position.distance_to(hero.global_position)
	if leap_timer <= 0.0 and distance >= leap_min_distance:
		leap_target = hero.global_position
		leap_windup_left = leap_windup
	elif swing_timer <= 0.0 and distance <= swing_range:
		swing_direction = global_position.direction_to(hero.global_position)
		windup_left = swing_windup

func dodge_direction(point: Vector2) -> Vector2:
	if windup_left > 0.0:
		var offset := point - global_position
		var half_arc := deg_to_rad(swing_arc_degrees) / 2.0
		if offset.length() <= swing_range + dodge_margin and absf(swing_direction.angle_to(offset)) <= half_arc + 0.3:
			return offset.normalized()
	if leap_windup_left > 0.0 or leap_time_left > 0.0:
		var from_landing := point - leap_target
		if from_landing.length() <= landing_radius + dodge_margin:
			if from_landing.length() < 1.0:
				return global_position.direction_to(point)
			return from_landing.normalized()
	return Vector2.ZERO

func update_body() -> void:
	var stretch := 0.0
	var height := 0.0
	if leap_windup_left > 0.0:
		stretch = -squash_amount * (1.0 - leap_windup_left / leap_windup)
	elif leap_time_left > 0.0:
		var progress := 1.0 - leap_time_left / leap_duration
		stretch = squash_amount * absf(cos(progress * PI))
		height = sin(progress * PI) * leap_height
	elif landing_flash > 0.0:
		stretch = -squash_amount * landing_flash / 0.3
	elif hop_clock >= hop_rest_time:
		var progress := (hop_clock - hop_rest_time) / hop_time
		stretch = squash_amount * absf(cos(progress * PI))
		height = sin(progress * PI) * hop_height
	else:
		var landing := 1.0 - hop_clock / 0.15
		var windup := 1.0 - (hop_rest_time - hop_clock) / 0.15
		stretch = -squash_amount * clampf(maxf(landing, windup), 0.0, 1.0)
	$Sprite2D.scale = base_scale * Vector2(1.0 - stretch, 1.0 + stretch)
	$Sprite2D.position.y = -height

func update_blade(delta: float) -> void:
	var half_arc := deg_to_rad(swing_arc_degrees) / 2.0
	var start_angle := swing_direction.angle() - half_arc - deg_to_rad(blade_pullback_degrees)
	var end_angle := swing_direction.angle() + half_arc
	if windup_left > 0.0:
		var pull := 1.0 - windup_left / swing_windup
		$Blade.visible = true
		$Blade.modulate.a = 1.0
		$Blade.rotation = swing_direction.angle() - half_arc - deg_to_rad(blade_pullback_degrees) * pull
	elif swing_clock < swing_time + blade_fade_time:
		swing_clock += delta
		var progress := ease(clampf(swing_clock / swing_time, 0.0, 1.0), 0.4)
		$Blade.rotation = lerpf(start_angle, end_angle, progress)
		$Blade.modulate.a = 1.0 - clampf((swing_clock - swing_time) / blade_fade_time, 0.0, 1.0)
		queue_redraw()
	else:
		$Blade.visible = false

func update_frames(delta: float) -> void:
	if walk_sheet == null:
		return
	frame_clock += delta
	var half := attack_frames / 2
	if windup_left > 0.0:
		show_frame(attack_sheet, attack_frames, mini(int((1.0 - windup_left / swing_windup) * half), half - 1))
	elif swing_clock < swing_time + blade_fade_time:
		var progress := swing_clock / (swing_time + blade_fade_time)
		show_frame(attack_sheet, attack_frames, half + mini(int(progress * half), half - 1))
	else:
		show_frame(walk_sheet, walk_frames, int(frame_clock / frame_time) % walk_frames)

func show_frame(sheet: Texture2D, frames: int, frame: int) -> void:
	$Sprite2D.texture = sheet
	$Sprite2D.hframes = frames
	$Sprite2D.frame = frame

func shake_camera(strength: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		camera.shake(strength)

func enrage() -> void:
	enraged = true
	hop_speed *= rage_speed_scale
	swing_cooldown *= rage_cooldown_scale
	leap_cooldown *= rage_cooldown_scale
	$Sprite2D.modulate = rage_color
	shake_camera(20.0)

func big_swing() -> void:
	swing_timer = swing_cooldown
	swing_clock = 0.0
	play_attack_sound()
	var offset := hero.global_position - global_position
	var half_arc := deg_to_rad(swing_arc_degrees) / 2.0
	if offset.length() <= swing_range and absf(swing_direction.angle_to(offset)) <= half_arc:
		hero.takeDamage(swing_damage)
		shake_camera(8.0)
	queue_redraw()

func land() -> void:
	global_position = leap_target
	leap_timer = leap_cooldown
	landing_flash = 0.3
	shake_camera(14.0)
	play_attack_sound()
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
	if $Blade.visible and windup_left <= 0.0:
		var trail := PackedVector2Array([Vector2.ZERO])
		var trail_start := angle - half_arc
		for i in 17:
			trail.append(Vector2.from_angle(lerpf(trail_start, maxf($Blade.rotation, trail_start), i / 16.0)) * swing_range)
		draw_colored_polygon(trail, Color(1, 1, 1, 0.25 * $Blade.modulate.a))

	if leap_windup_left > 0.0 or leap_time_left > 0.0:
		draw_circle(to_local(leap_target), landing_radius, Color(1, 0, 0, 0.3))
	if landing_flash > 0.0:
		draw_arc(Vector2.ZERO, landing_radius, 0, TAU, 48, Color.WHITE, 8.0)
