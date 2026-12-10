extends CharacterBody2D

@export var speed: float = 70.0

var hero: Node2D

func _ready() -> void:
	hero = get_tree().get_first_node_in_group("hero")

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(hero):
		return
	velocity = global_position.direction_to(hero.global_position) * speed
	move_and_slide()


func _on_area_2d_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
