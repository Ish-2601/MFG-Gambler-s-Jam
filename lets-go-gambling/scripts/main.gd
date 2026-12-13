extends Node2D

const LAST_WAVE := 15
const BOSS_EVERY := 5
const SAFE_DAMAGE := 0.35
const SAFE_DAMAGE_PER_WAVE := 0.01
const MAX_SUSPICION_GAIN := 40.0
const SUSPICION_DECAY := 5.0
const ORDER_REWARD := 5.0
const ORDER_PENALTY := 15.0
const HEAL_BETWEEN_WAVES := 0.5

@onready var hero: CharacterBody2D = $Hero
@onready var spawner: Node2D = $WaveSpawner
@onready var wave_builder: PanelContainer = $UI/WaveBuilder
@onready var message_panel: PanelContainer = $UI/MessagePanel
@onready var top_bar: PanelContainer = $UI/TopBar
@onready var wave_label: Label = %WaveLabel
@onready var suspicion_bar: ProgressBar = %SuspicionBar
@onready var suspicion_value: Label = %SuspicionValue
@onready var appraisal_panel: PanelContainer = $UI/AppraisalPanel
@onready var appraisal_label: Label = %AppraisalLabel
@onready var health_bar: ProgressBar = %HealthBar
@onready var xp_bar: ProgressBar = %XPBar
@onready var attacks_label: Label = %AttacksLabel
@onready var dice_label: Label = %DiceLabel
@onready var last_roll_label: Label = %LastRollLabel
@onready var title_panel: ColorRect = $UI/TitlePanel
@onready var pause_panel: ColorRect = $UI/PausePanel
@onready var fight_panel: PanelContainer = $UI/FightPanel
@onready var fight_label: Label = %FightLabel
@onready var wave_banner: Label = %WaveBanner
@onready var speed_controls: PanelContainer = $UI/SpeedControls
@onready var boss_bar: PanelContainer = $UI/BossBar
@onready var boss_health_bar: ProgressBar = %BossHealthBar

var wave_number: int = 1
var suspicion: float = 0.0
var game_over := false
var boss_count: int = 0
var boss_waiting := false
var story_pages: Array = []
var waiting_to_start := false
var reading_help := false
var order_given := false
var order_obeyed := false
var fighting := false

static var intro_seen := false

func _ready() -> void:
	wave_builder.wave_confirmed.connect(_on_wave_confirmed)
	wave_builder.help_pressed.connect(_on_help_pressed)
	spawner.wave_finished.connect(_on_wave_finished)
	hero.died.connect(_on_hero_died)
	hero.stats_changed.connect(update_hero_panel)
	message_panel.closed.connect(_on_message_closed)
	$UI/TitlePanel/CenterContainer/PanelContainer/VBoxContainer/StartButton.pressed.connect(_on_start_pressed)
	$UI/TitlePanel/CenterContainer/PanelContainer/VBoxContainer/QuitButton.pressed.connect(get_tree().quit)
	$UI/TitlePanel/CenterContainer/PanelContainer/VBoxContainer/QuitButton.visible = not OS.has_feature("web")
	pause_panel.quit_to_title.connect(_on_quit_to_title)
	for button in find_children("*", "BaseButton", true, false):
		add_click_sound(button)
	get_tree().node_added.connect(add_click_sound)
	update_top_bar()
	update_hero_panel()
	if intro_seen:
		pause_panel.can_pause = true
		prepare_wave()
	else:
		title_panel.show()

func add_click_sound(node: Node) -> void:
	if node is BaseButton:
		node.button_down.connect($ClickSound.play)

func _process(_delta: float) -> void:
	if fighting:
		update_fight_label()
		update_boss_bar()

func _on_start_pressed() -> void:
	title_panel.hide()
	intro_seen = true
	waiting_to_start = true
	pause_panel.can_pause = true
	play_story(Story.INTRO + Story.HOW_TO_PLAY)

func _on_quit_to_title() -> void:
	intro_seen = false
	get_tree().reload_current_scene()

func _on_help_pressed() -> void:
	wave_builder.hide()
	reading_help = true
	play_story(Story.HOW_TO_PLAY)

func play_story(pages: Array) -> void:
	story_pages = pages.duplicate()
	show_next_page()

func show_next_page() -> void:
	var page: Array = story_pages.pop_front()
	var face: Texture2D = page[3] if page.size() > 3 else null
	message_panel.show_message(page[0], page[1], page[2], face)

func is_boss_wave() -> bool:
	return wave_number % BOSS_EVERY == 0 and boss_count < EnemyList.bosses().size()

func safe_damage() -> float:
	return SAFE_DAMAGE + SAFE_DAMAGE_PER_WAVE * (wave_number - 1)

func update_environment() -> void:
	$Environment/Grass.visible = wave_number <= 5
	$Environment/Cave.visible = wave_number > 5 and wave_number <= 10
	$Environment/Castle.visible = wave_number > 10

func prepare_wave() -> void:
	update_environment()
	update_top_bar()
	top_bar.show()
	appraisal_panel.show()
	if is_boss_wave():
		var boss: EnemyType = EnemyList.bosses()[boss_count]
		boss_waiting = true
		message_panel.show_message("Wave %d: %s" % [wave_number, boss.display_name], boss.intro_line + "\n\nThe Demon Lord sent him. This fight is out of your hands...", "Watch", boss.portrait)
	else:
		open_builder()

func start_boss_wave() -> void:
	var boss: EnemyType = EnemyList.bosses()[boss_count]
	var boss_wave: Array[EnemyType] = [boss]
	hero.damage_this_wave = 0.0
	hero.xp_multiplier = 1.0
	order_given = false
	start_fight("Wave %d: %s" % [wave_number, boss.display_name])
	spawner.start_wave(boss_wave, 0.0)
	hero.say(hero.get_node("Voices/BossIncoming"))
	$Music.stream_paused = true
	$BossMusic.play()
	%BossName.text = boss.display_name
	boss_health_bar.value = 100.0
	boss_bar.show()

func start_fight(banner_text: String) -> void:
	fighting = true
	update_fight_label()
	fight_panel.show()
	appraisal_panel.hide()
	speed_controls.start()
	$WaveStartSound.play()
	show_banner(banner_text)

func show_banner(text: String) -> void:
	wave_banner.text = text
	var tween := create_tween()
	tween.tween_property(wave_banner, "modulate:a", 1.0, 0.25).from(0.0)
	tween.tween_interval(0.8)
	tween.tween_property(wave_banner, "modulate:a", 0.0, 0.4)

func end_fight() -> void:
	fighting = false
	fight_panel.hide()
	boss_bar.hide()
	speed_controls.stop()
	$BossMusic.stop()
	$Music.stream_paused = false

func update_boss_bar() -> void:
	var boss: Node2D = get_tree().get_first_node_in_group("boss")
	if boss == null:
		return
	boss_health_bar.value = maxf(boss.health, 0.0) / boss.max_health * 100.0
	if boss.health <= 0.0:
		boss.remove_from_group("boss")
		boss_defeated()
	elif not boss.enraged and boss.health <= boss.max_health / 2.0:
		boss.enrage()
		boss_enraged(boss.type.display_name)

func boss_enraged(boss_name: String) -> void:
	show_banner("%s is furious!" % boss_name)
	var monsters := EnemyList.monsters()
	var minions: Array[EnemyType] = []
	for i in 2 + boss_count:
		minions.append(monsters.pick_random())
	spawner.start_wave(minions, 0.5)

func boss_defeated() -> void:
	spawner.spawn_queue.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.die()
	$Camera.shake(30.0)
	Engine.time_scale = 0.25
	await get_tree().create_timer(1.5, true, false, true).timeout
	if fighting:
		Engine.time_scale = 2.0 if speed_controls.fast else 1.0

func update_fight_label() -> void:
	if not is_instance_valid(hero):
		return
	var hurt: float = hero.damage_this_wave / hero.healthMax
	if is_boss_wave():
		fight_label.text = "Boss fight!  The hero has %d / %d health left." % [ceili(hero.currentHealth), roundi(hero.healthMax)]
		fight_label.modulate = Color.WHITE
		return
	var left: int = spawner.spawn_queue.size() + get_tree().get_nodes_in_group("enemies").size()
	fight_label.text = "Monsters left: %d      Hurt this wave: %d%%  (aim for at least %d%%)" % [left, roundi(hurt * 100), roundi(safe_damage() * 100)]
	fight_label.modulate = Color(0.6, 1, 0.6) if hurt >= safe_damage() else Color.WHITE

func open_builder() -> void:
	var min_points := 8 + 4 * (wave_number - 1)
	wave_builder.open(wave_number, min_points)

func _on_wave_confirmed(enemies: Array[EnemyType], interval: float) -> void:
	order_given = wave_builder.order_index >= 0
	order_obeyed = wave_builder.order_met()
	hero.damage_this_wave = 0.0
	hero.xp_multiplier = wave_builder.xp_multiplier()
	start_fight("Wave %d" % wave_number)
	spawner.start_wave(enemies, interval)

func _on_wave_finished() -> void:
	end_fight()
	if game_over:
		return
	hero.say(hero.get_node("Voices/Victory"))
	if is_boss_wave():
		var boss: EnemyType = EnemyList.bosses()[boss_count]
		boss_count += 1
		hero.heal(hero.healthMax * HEAL_BETWEEN_WAVES)
		var boss_page := ["Boss defeated", boss.defeat_line + "\n\nHe actually beat it... Not that you were worried or anything.", "Next", boss.portrait_spooked]
		if wave_number >= LAST_WAVE:
			game_over = true
			play_story([boss_page] + Story.ENDING)
		else:
			var hero_page := ["The hero", Story.HERO_BOSS_LINES[boss_count - 1], "Next", Story.HERO_HAPPY]
			play_story([boss_page, hero_page] + unlock_pages())
		return

	if wave_number >= LAST_WAVE:
		game_over = true
		play_story(Story.ENDING)
		return

	var damage_fraction: float = hero.damage_this_wave / hero.healthMax
	var change: float
	var reaction: String
	if damage_fraction >= safe_damage():
		change = -SUSPICION_DECAY
		reaction = "The Demon Lord nods. That looked convincing."
	else:
		change = MAX_SUSPICION_GAIN * (1.0 - damage_fraction / safe_damage())
		reaction = "The Demon Lord narrows his eyes... that was far too easy."
	if order_given and order_obeyed:
		change -= ORDER_REWARD
		reaction += "\nYou followed his order. He looks pleased. (-%d)" % ORDER_REWARD
	elif order_given:
		change += ORDER_PENALTY
		reaction += "\nYou ignored his order! (+%d)" % ORDER_PENALTY
	suspicion = clampf(suspicion + change, 0.0, 100.0)
	update_top_bar()

	if suspicion >= 100.0:
		game_over = true
		message_panel.show_message("Caught", "The Demon Lord saw through you.\nYou were never really trying to kill him, were you?", "Try again", Story.DEMON_SCARED)
		return

	hero.heal(hero.healthMax * HEAL_BETWEEN_WAVES)
	var hero_line: String = Story.HERO_HURT_LINES.pick_random()
	var face := Story.HERO
	if damage_fraction < safe_damage():
		hero_line = Story.HERO_EASY_LINES.pick_random()
		face = Story.HERO_HAPPY
	var body := "%s\n\nThe hero lost %d%% of his health.\n%s\n\nSuspicion %+d  (now %d / 100)\nHe heals half his health before the next wave." % [hero_line, roundi(damage_fraction * 100), reaction, roundi(change), roundi(suspicion)]
	play_story([["Wave %d cleared" % wave_number, body, "Next", face]] + unlock_pages())

func unlock_pages() -> Array:
	var page: Array = wave_builder.unlock_next()
	if page.is_empty():
		return []
	return [page]

func _on_hero_died() -> void:
	game_over = true
	end_fight()
	await get_tree().create_timer(1.2).timeout
	if is_boss_wave():
		var boss: EnemyType = EnemyList.bosses()[boss_count]
		message_panel.show_message("Too weak", boss.victory_line + "\n\nYou didn't make him strong enough...", "Try again", boss.portrait_happy)
	else:
		message_panel.show_message("You killed him", "The hero has fallen... by your hand.\nSo much for going easy on him.", "Try again", Story.DEMON_SCARED)

func _on_message_closed() -> void:
	if not story_pages.is_empty():
		show_next_page()
	elif game_over:
		get_tree().reload_current_scene()
	elif reading_help:
		reading_help = false
		wave_builder.show()
	elif waiting_to_start:
		waiting_to_start = false
		prepare_wave()
	elif boss_waiting:
		boss_waiting = false
		start_boss_wave()
	else:
		wave_number += 1
		prepare_wave()

func update_top_bar() -> void:
	wave_label.text = "Wave %d / %d" % [wave_number, LAST_WAVE]
	create_tween().tween_property(suspicion_bar, "value", suspicion, 0.5)
	suspicion_value.text = "%d / 100" % roundi(suspicion)

func update_hero_panel() -> void:
	appraisal_label.text = hero.stats_text()
	health_bar.max_value = hero.healthMax
	health_bar.value = hero.currentHealth
	xp_bar.max_value = hero.xp_to_next_level()
	xp_bar.value = hero.xp
	attacks_label.text = hero.attacks_text()
	dice_label.text = hero.dice_text()
	if hero.level_text == "":
		last_roll_label.text = "No level-ups yet."
	else:
		last_roll_label.text = "Last roll: " + hero.level_text
