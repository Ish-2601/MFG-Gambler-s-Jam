extends Node2D

const LAST_WAVE := 15
const BOSS_EVERY := 1
const SAFE_DAMAGE := 0.25
const MAX_SUSPICION_GAIN := 40.0
const SUSPICION_DECAY := 10.0
const HEAL_BETWEEN_WAVES := 0.5

@onready var hero: CharacterBody2D = $Hero
@onready var spawner: Node2D = $WaveSpawner
@onready var wave_builder: PanelContainer = $UI/WaveBuilder
@onready var message_panel: PanelContainer = $UI/MessagePanel
@onready var suspicion_label: Label = $UI/SuspicionLabel

var wave_number: int = 1
var suspicion: float = 0.0
var game_over := false
var boss_count: int = 0
var boss_waiting := false

func _ready() -> void:
	wave_builder.wave_confirmed.connect(_on_wave_confirmed)
	spawner.wave_finished.connect(_on_wave_finished)
	hero.died.connect(_on_hero_died)
	message_panel.closed.connect(_on_message_closed)
	update_suspicion_label()
	prepare_wave()

func is_boss_wave() -> bool:
	return wave_number % BOSS_EVERY == 0 and boss_count < EnemyList.bosses().size()

func prepare_wave() -> void:
	if is_boss_wave():
		var boss: EnemyType = EnemyList.bosses()[boss_count]
		boss_waiting = true
		message_panel.show_message("Wave %d: Boss fight" % wave_number, "The Demon Lord sends in %s.\nThis fight is out of your hands..." % boss.display_name, "Watch")
	else:
		open_builder()

func start_boss_wave() -> void:
	var boss: EnemyType = EnemyList.bosses()[boss_count]
	var boss_wave: Array[EnemyType] = [boss]
	hero.damage_this_wave = 0.0
	spawner.start_wave(boss_wave, 0.0)

func open_builder() -> void:
	var min_points := 8 + 4 * (wave_number - 1)
	var max_points := int(min_points * 1.5)
	wave_builder.open(wave_number, min_points, max_points)

func _on_wave_confirmed(enemies: Array[EnemyType], interval: float) -> void:
	hero.damage_this_wave = 0.0
	spawner.start_wave(enemies, interval)

func _on_wave_finished() -> void:
	if wave_number >= LAST_WAVE:
		game_over = true
		message_panel.show_message("He's ready", "He survived every wave you threw at him.\nIt's not like you wanted him to get stronger or anything...", "Play again")
		return

	if is_boss_wave():
		boss_count += 1
		hero.heal(hero.healthMax * HEAL_BETWEEN_WAVES)
		message_panel.show_message("Boss defeated", "He actually beat it...\nNot that you were worried or anything.", "Plan next wave")
		return

	var damage_fraction: float = hero.damage_this_wave / hero.healthMax
	var change: float
	var reaction: String
	if damage_fraction >= SAFE_DAMAGE:
		change = -SUSPICION_DECAY
		reaction = "The Demon Lord nods. That looked convincing."
	else:
		change = MAX_SUSPICION_GAIN * (1.0 - damage_fraction / SAFE_DAMAGE)
		reaction = "The Demon Lord narrows his eyes... that was far too easy."
	suspicion = clampf(suspicion + change, 0.0, 100.0)
	update_suspicion_label()

	if suspicion >= 100.0:
		game_over = true
		message_panel.show_message("Caught", "The Demon Lord saw through you.\nYou were never really trying to kill him, were you?", "Try again")
		return

	hero.heal(hero.healthMax * HEAL_BETWEEN_WAVES)
	var body := "The hero lost %d%% of his health.\n%s\nSuspicion %+d  (now %d / 100)" % [roundi(damage_fraction * 100), reaction, roundi(change), roundi(suspicion)]
	message_panel.show_message("Wave %d cleared" % wave_number, body, "Plan next wave")

func _on_hero_died() -> void:
	game_over = true
	if is_boss_wave():
		message_panel.show_message("Too weak", "The boss crushed him.\nYou didn't make him strong enough...", "Try again")
	else:
		message_panel.show_message("You killed him", "The hero has fallen... by your hand.\nSo much for going easy on him.", "Try again")

func _on_message_closed() -> void:
	if game_over:
		get_tree().reload_current_scene()
	elif boss_waiting:
		boss_waiting = false
		start_boss_wave()
	else:
		wave_number += 1
		prepare_wave()

func update_suspicion_label() -> void:
	suspicion_label.text = "Demon Lord's suspicion: %d / 100" % roundi(suspicion)
