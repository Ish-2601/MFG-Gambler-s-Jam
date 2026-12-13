extends Enemy

@export var pulse_time: float = 0.9
@export var squeeze_part: float = 0.3
@export var squeeze_amount: float = 0.25
@export var sting_radius: float = 95.0

var swim_speed: float
var base_scale: Vector2
var pulse_timer: float = 0.0

func _ready() -> void:
	super()
	swim_speed = speed
	base_scale = $Sprite2D.scale
	pulse_timer = randf() * pulse_time

func _physics_process(delta: float) -> void:
	pulse_timer = fmod(pulse_timer + delta, pulse_time)
	var progress := pulse_timer / pulse_time
	var squeezed: float
	if progress < squeeze_part:
		squeezed = progress / squeeze_part
	else:
		squeezed = 1.0 - (progress - squeeze_part) / (1.0 - squeeze_part)

	speed = swim_speed * (0.3 + 1.4 * squeezed)
	$Sprite2D.frame = 0 if squeezed > 0.5 else 1
	$Sprite2D.scale = base_scale * Vector2(1.0 - squeeze_amount * squeezed, 1.0 + squeeze_amount * squeezed)
	super(delta)

func can_attack() -> bool:
	return global_position.distance_to(hero.global_position) <= sting_radius

func attack() -> void:
	flash_ring(sting_radius, Color(0.6, 1, 1))
	hit_hero(slash_damage)
