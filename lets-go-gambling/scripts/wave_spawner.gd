extends Node2D

signal wave_finished

@export var enemy_scene: PackedScene
@export var end_delay: float = 0.8

var spawn_queue: Array[EnemyType] = []
var spawn_interval: float = 0.5
var spawn_timer: float = 0.0
var wave_running := false

func start_wave(enemies: Array[EnemyType], interval: float) -> void:
	spawn_queue.assign(enemies)
	spawn_queue.shuffle()
	spawn_interval = interval
	spawn_timer = 0.0
	wave_running = true

func _process(delta: float) -> void:
	if not wave_running:
		return

	spawn_timer -= delta
	while not spawn_queue.is_empty() and spawn_timer <= 0.0:
		spawn_enemy(spawn_queue.pop_back())
		spawn_timer += spawn_interval

	if spawn_queue.is_empty() and get_tree().get_nodes_in_group("enemies").is_empty():
		wave_running = false
		await get_tree().create_timer(end_delay).timeout
		wave_finished.emit()

func spawn_enemy(type: EnemyType) -> void:
	var scene := enemy_scene
	if type.scene != null:
		scene = type.scene
	var enemy := scene.instantiate() as Node2D
	enemy.setup(type)
	get_parent().add_child(enemy)
	enemy.global_position = random_edge_position()

func random_edge_position() -> Vector2:
	var screen := get_viewport_rect().size
	var margin := 40.0
	match randi_range(0, 3):
		0:
			return Vector2(randf() * screen.x, -margin)
		1:
			return Vector2(randf() * screen.x, screen.y + margin)
		2:
			return Vector2(-margin, randf() * screen.y)
		_:
			return Vector2(screen.x + margin, randf() * screen.y)
