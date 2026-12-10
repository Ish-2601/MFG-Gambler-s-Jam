extends Node2D

@onready var spawner: Node2D = $WaveSpawner
@onready var wave_builder: PanelContainer = $UI/WaveBuilder

var wave_number: int = 1

func _ready() -> void:
	wave_builder.wave_confirmed.connect(_on_wave_confirmed)
	spawner.wave_finished.connect(_on_wave_finished)
	open_builder()

func open_builder() -> void:
	var min_points := 8 + 4 * (wave_number - 1)
	var max_points := int(min_points * 1.5)
	wave_builder.open(wave_number, min_points, max_points)

func _on_wave_confirmed(enemies: Array[PackedScene], interval: float) -> void:
	spawner.start_wave(enemies, interval)

func _on_wave_finished() -> void:
	wave_number += 1
	open_builder()
