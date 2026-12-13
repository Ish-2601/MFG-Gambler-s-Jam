extends Enemy

@export var frame_time: float = 0.15
@export var dive_range: float = 180.0
@export var dive_time: float = 0.5
@export var dive_speed_scale: float = 3.0
@export var retreat_time: float = 0.9
@export var bite_range: float = 45.0
@export var sprite_variants: Array[Texture2D] = []

var frame_timer: float = 0.0
var fly_speed: float
var dive_left: float = 0.0
var retreat_left: float = 0.0
var dive_direction := Vector2.ZERO
var has_bitten := false

func _ready() -> void:
	if not sprite_variants.is_empty():
		var look: Texture2D = sprite_variants.pick_random()
		$Sprite2D.texture = look
		$Sprite2D.hframes = look.get_width() / look.get_height()
	super()
	fly_speed = speed
	$Sprite2D.frame = randi() % $Sprite2D.hframes

func _physics_process(delta: float) -> void:
	frame_timer += delta
	if frame_timer >= frame_time:
		frame_timer -= frame_time
		$Sprite2D.frame = ($Sprite2D.frame + 1) % $Sprite2D.hframes
	dive_left -= delta
	retreat_left -= delta
	speed = fly_speed * dive_speed_scale if dive_left > 0.0 else fly_speed
	super(delta)
	if dive_left > 0.0 and not has_bitten and is_instance_valid(hero) and global_position.distance_to(hero.global_position) <= bite_range:
		has_bitten = true
		hit_hero(slash_damage)

func move_direction() -> Vector2:
	if dive_left > 0.0:
		return dive_direction
	if retreat_left > 0.0:
		return hero.global_position.direction_to(global_position).rotated(0.8)
	return super()

func can_attack() -> bool:
	return retreat_left <= 0.0 and global_position.distance_to(hero.global_position) <= dive_range

func attack() -> void:
	dive_direction = global_position.direction_to(hero.global_position)
	dive_left = dive_time
	retreat_left = dive_time + retreat_time
	has_bitten = false
