extends Camera2D

@export var shake_fade: float = 40.0

var shake_strength: float = 0.0

func shake(strength: float) -> void:
	shake_strength = maxf(shake_strength, strength)

func _process(delta: float) -> void:
	shake_strength = move_toward(shake_strength, 0.0, shake_fade * delta)
	offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake_strength
