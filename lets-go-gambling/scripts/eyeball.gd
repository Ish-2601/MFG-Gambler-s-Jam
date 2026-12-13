extends Enemy

@export var frame_time: float = 0.1
@export var first_landed_frame: int = 4
@export var last_landed_frame: int = 11
@export var shoot_range: float = 320.0
@export var keep_away: float = 200.0
@export var bolt_scene: PackedScene

var hop_speed: float
var frame_timer: float = 0.0

func _ready() -> void:
	super()
	hop_speed = speed
	$Sprite2D.frame = randi() % $Sprite2D.hframes

func _physics_process(delta: float) -> void:
	frame_timer += delta
	if frame_timer >= frame_time:
		frame_timer -= frame_time
		$Sprite2D.frame = ($Sprite2D.frame + 1) % $Sprite2D.hframes
	var frame: int = $Sprite2D.frame
	if frame >= first_landed_frame and frame <= last_landed_frame:
		speed = 0.0
	else:
		speed = hop_speed
	super(delta)
	var screen := get_viewport_rect().size
	if global_position.x > 0.0 and global_position.y > 0.0 and global_position.x < screen.x and global_position.y < screen.y:
		global_position = global_position.clamp(Vector2(20, 20), screen - Vector2(20, 20))

func move_direction() -> Vector2:
	var distance := global_position.distance_to(hero.global_position)
	if distance < keep_away:
		return hero.global_position.direction_to(global_position)
	if distance < shoot_range * 0.8:
		return Vector2.ZERO
	return super()

func can_attack() -> bool:
	return global_position.distance_to(hero.global_position) <= shoot_range

func attack() -> void:
	var bolt := bolt_scene.instantiate()
	bolt.direction = global_position.direction_to(hero.global_position)
	bolt.damage = slash_damage
	bolt.poison = type.poison
	bolt.position = global_position
	get_parent().add_child(bolt)
	play_attack_sound()
