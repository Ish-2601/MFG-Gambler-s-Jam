extends PanelContainer

signal wave_confirmed(enemies: Array[EnemyType], interval: float)
signal help_pressed

enum Malfunction { NONE, REINFORCEMENTS, JAMMED, BUDGET_CUT }

const MODIFIER_COST := 4
const MALFUNCTION_CHANCE := 0.4
const REINFORCEMENTS := 3
const MONSTER_ROW := preload("res://scenes/monster_row.tscn")
const MODIFIER_INFO := [
	["Strength", "Every monster in the wave hits 50% harder."],
	["Speed", "Every monster in the wave moves 40% faster."],
	["Poison", "Every monster's hit poisons the hero for 3 seconds, just like the Jellyfish."],
]

var enemy_types: Array[EnemyType] = []
var icons: Array[Texture2D] = []

@onready var title_label: Label = %TitleLabel
@onready var points_label: Label = %PointsLabel
@onready var enemy_rows: VBoxContainer = %EnemyRows
@onready var order_label: Label = %OrderLabel
@onready var malfunction_label: Label = %MalfunctionLabel
@onready var modifiers_label: Label = %ModifiersLabel
@onready var speed_label: Label = %SpeedLabel
@onready var speed_slider: HSlider = %SpeedSlider
@onready var status_label: Label = %StatusLabel
@onready var start_button: Button = %StartButton
@onready var strength_check: CheckBox = %StrengthCheck
@onready var speed_check: CheckBox = %SpeedCheck
@onready var poison_check: CheckBox = %PoisonCheck
@onready var modifier_checks: Array[CheckBox] = [strength_check, speed_check, poison_check]

var counts: Array[int] = []
var rows: Array[MonsterRow] = []
var min_points: int = 0
var max_points: int = 0
var malfunction := Malfunction.NONE
var banned_index: int = -1
var speed_before_jam: float = 0.5
var unlocked_monsters: int = 1
var unlocked_modifiers: int = 0
var order_index: int = -1
var order_count: int = 0

func _ready() -> void:
	enemy_types = EnemyList.monsters()
	for i in enemy_types.size():
		counts.append(0)
		icons.append(EnemyList.icon(enemy_types[i]))
		add_row(i)
	speed_slider.value_changed.connect(_on_speed_changed)
	start_button.pressed.connect(_on_start_pressed)
	%HelpButton.pressed.connect(help_pressed.emit)
	for check in modifier_checks:
		check.toggled.connect(_on_modifier_toggled)
	_on_speed_changed(speed_slider.value)
	hide()

func open(wave_number: int, new_min: int, new_max: int) -> void:
	min_points = new_min
	max_points = new_max
	title_label.text = "Plan wave %d" % wave_number
	for i in counts.size():
		counts[i] = 0
		rows[i].visible = i < unlocked_monsters
	for i in modifier_checks.size():
		modifier_checks[i].button_pressed = false
		modifier_checks[i].visible = i < unlocked_modifiers
	modifiers_label.visible = unlocked_modifiers > 0
	roll_malfunction(wave_number)
	roll_order(wave_number)
	refresh()
	show()

func roll_malfunction(wave_number: int) -> void:
	malfunction = Malfunction.NONE
	banned_index = -1
	if wave_number > 1 and randf() < MALFUNCTION_CHANCE:
		malfunction = [Malfunction.REINFORCEMENTS, Malfunction.JAMMED, Malfunction.BUDGET_CUT].pick_random()

	var was_jammed := not speed_slider.editable
	speed_slider.editable = malfunction != Malfunction.JAMMED
	if malfunction == Malfunction.JAMMED and not was_jammed:
		speed_before_jam = speed_slider.value
		speed_slider.value = 0.0
	elif malfunction != Malfunction.JAMMED and was_jammed:
		speed_slider.value = speed_before_jam
	if malfunction == Malfunction.BUDGET_CUT:
		banned_index = randi() % unlocked_monsters
	for i in rows.size():
		rows[i].modulate.a = 0.3 if i == banned_index else 1.0

	match malfunction:
		Malfunction.REINFORCEMENTS:
			malfunction_label.text = "MALFUNCTION: Reinforcements!\nThe Demon Lord adds %d random monsters to your wave." % REINFORCEMENTS
		Malfunction.JAMMED:
			malfunction_label.text = "MALFUNCTION: Jammed spawner!\nEverything comes out at once."
		Malfunction.BUDGET_CUT:
			malfunction_label.text = "MALFUNCTION: Budget cut!\nNo %s this wave." % enemy_types[banned_index].display_name
	malfunction_label.visible = malfunction != Malfunction.NONE

func roll_order(wave_number: int) -> void:
	order_index = -1
	if wave_number > 1:
		var choices: Array[int] = []
		for i in unlocked_monsters:
			if i != banned_index:
				choices.append(i)
		order_index = choices.pick_random()
		order_count = mini(randi_range(2, 4), max_points / enemy_types[order_index].cost)
	order_label.visible = order_index >= 0

func order_met() -> bool:
	return order_index >= 0 and counts[order_index] >= order_count

func add_row(index: int) -> void:
	var row: MonsterRow = MONSTER_ROW.instantiate()
	enemy_rows.add_child(row)
	row.setup(enemy_types[index], icons[index], describe(enemy_types[index]))
	row.count_changed.connect(func(amount: int) -> void: change_count(index, amount))
	rows.append(row)

func describe(type: EnemyType) -> String:
	var stats := "Cost: %d pts    Health: %d    Damage: %d\nSpeed: %d    XP he gets for killing it: %d" % [type.cost, type.health, type.damage, type.speed, type.xp_value]
	return type.description + "\n\n" + stats

func unlock_next() -> Array:
	if unlocked_monsters < enemy_types.size():
		var type := enemy_types[unlocked_monsters]
		unlocked_monsters += 1
		return ["New monster: " + type.display_name, describe(type), "Got it", icons[unlocked_monsters - 1]]
	if unlocked_modifiers < MODIFIER_INFO.size():
		var info: Array = MODIFIER_INFO[unlocked_modifiers]
		unlocked_modifiers += 1
		return ["New modifier: " + info[0], info[1] + "\n\nTick it in the wave builder to use it. It costs %d points and works on the whole wave." % MODIFIER_COST, "Got it", Story.DEMON_SMILE]
	return []

func change_count(index: int, amount: int) -> void:
	if index == banned_index:
		return
	counts[index] = maxi(counts[index] + amount, 0)
	refresh()

func total_points() -> int:
	var total := 0
	for i in counts.size():
		total += counts[i] * enemy_types[i].cost
	for check in modifier_checks:
		if check.button_pressed:
			total += MODIFIER_COST
	return total

func refresh() -> void:
	for i in counts.size():
		rows[i].show_count(counts[i])
	var total := total_points()
	points_label.text = "Points spent: %d      Budget: %d to %d points" % [total, min_points, max_points]
	if total < min_points:
		status_label.text = "Spend at least %d more points to send the wave." % (min_points - total)
	elif total > max_points:
		status_label.text = "Over budget! Remove %d points." % (total - max_points)
	else:
		status_label.text = "Ready to send!"
	start_button.disabled = total < min_points or total > max_points

	if order_index >= 0:
		var type := enemy_types[order_index]
		var done := "   (done!)" if order_met() else ""
		order_label.text = "THE DEMON LORD'S ORDER:\nSend at least %d x %s%s\nObey: suspicion -5.  Ignore: +15." % [order_count, type.display_name, done]

func _on_modifier_toggled(_pressed: bool) -> void:
	refresh()

func xp_multiplier() -> float:
	return 0.5 + speed_slider.value

func _on_speed_changed(value: float) -> void:
	if value <= 0.0:
		speed_label.text = "Spawn speed: all at once"
	else:
		speed_label.text = "Spawn speed: one every %.2f s" % value
	speed_label.text += "\nHero XP this wave: x%.2f  (slower = more XP)" % xp_multiplier()

func _on_start_pressed() -> void:
	var types: Array[EnemyType] = []
	for type in enemy_types:
		var modded: EnemyType = type.duplicate()
		if strength_check.button_pressed:
			modded.damage *= 1.5
		if speed_check.button_pressed:
			modded.speed *= 1.4
		modded.poison = type.poison or poison_check.button_pressed
		types.append(modded)

	var wave: Array[EnemyType] = []
	for i in counts.size():
		for n in counts[i]:
			wave.append(types[i])
	if malfunction == Malfunction.REINFORCEMENTS:
		for n in REINFORCEMENTS:
			wave.append(types.slice(0, unlocked_monsters).pick_random())
	hide()
	wave_confirmed.emit(wave, speed_slider.value)
