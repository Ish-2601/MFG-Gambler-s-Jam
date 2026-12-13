extends Enemy

@export var waddle_angle: float = 8.0
@export var waddle_speed: float = 10.0
@export var bob_height: float = 4.0
@export var frame_time: float = 0.1

var waddle_time: float = 0.0
var frame_timer: float = 0.0

func _ready() -> void:
	super()
	waddle_time = randf() * TAU

func _physics_process(delta: float) -> void:
	super(delta)
	if velocity.length() > 1.0:
		waddle_time += delta * waddle_speed
		frame_timer += delta
		if frame_timer >= frame_time:
			frame_timer -= frame_time
			$Sprite2D.frame = ($Sprite2D.frame + 1) % $Sprite2D.hframes
	$Sprite2D.rotation = deg_to_rad(waddle_angle) * sin(waddle_time)
	$Sprite2D.position.y = -absf(sin(waddle_time)) * bob_height
