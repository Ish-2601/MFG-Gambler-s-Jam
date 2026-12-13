extends Enemy

@export var split_count: int = 2
@export var split_size: float = 0.6
@export var split_health: float = 10.0

@export var rest_time: float = 0.6
@export var hop_time: float = 0.5
@export var hop_height: float = 30.0
@export var squash_time: float = 0.2
@export var squash_amount: float = 0.3
@export var slam_radius: float = 110.0
@export var frame_time: float = 0.083
@export var frame_count: int = 14

var hop_speed: float
var hop_timer: float = 0.0
var base_scale: Vector2
var ground_y: float
var frame_clock: float = 0.0

func _ready() -> void:
	super()
	hop_speed = speed
	base_scale = $Sprite2D.scale
	$Sprite2D.position.y *= type.size
	ground_y = $Sprite2D.position.y
	hop_timer = randf() * (rest_time + hop_time)

func _physics_process(delta: float) -> void:
	frame_clock += delta
	$Sprite2D.frame = int(frame_clock / frame_time) % frame_count
	hop_timer += delta
	if hop_timer >= rest_time + hop_time:
		hop_timer = 0.0
		land()

	var stretch := 0.0
	var height := 0.0
	if hop_timer < rest_time:
		speed = 0.0
		var landing := 1.0 - hop_timer / squash_time
		var windup := 1.0 - (rest_time - hop_timer) / squash_time
		stretch = -squash_amount * clampf(maxf(landing, windup), 0.0, 1.0)
	else:
		speed = hop_speed
		var progress := (hop_timer - rest_time) / hop_time
		stretch = squash_amount * absf(cos(progress * PI))
		height = sin(progress * PI) * hop_height

	$Sprite2D.scale = base_scale * Vector2(1.0 - stretch, 1.0 + stretch)
	$Sprite2D.position.y = ground_y - height
	super(delta)

func can_attack() -> bool:
	return false

func land() -> void:
	if not is_instance_valid(hero):
		return
	var radius := slam_radius * type.size
	flash_ring(radius, Color(0.6, 0.8, 1))
	if global_position.distance_to(hero.global_position) <= radius:
		hit_hero(slash_damage)

func take_damage(amount: float) -> void:
	var was_alive := health > 0.0
	super(amount)
	if was_alive and health <= 0.0 and type.size > split_size:
		split()

func split() -> void:
	var small: EnemyType = type.duplicate()
	small.size = split_size
	small.health = split_health
	small.xp_value = 1
	for i in split_count:
		var child := load(scene_file_path).instantiate() as Node2D
		child.setup(small)
		child.position = global_position + Vector2.RIGHT.rotated(TAU * i / split_count) * 20.0
		get_parent().add_child.call_deferred(child)
