extends PanelContainer

signal wave_confirmed(enemies: Array[PackedScene], interval: float)

@export var enemy_types: Array[EnemyType] = []

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var points_label: Label = $VBoxContainer/PointsLabel
@onready var enemy_rows: VBoxContainer = $VBoxContainer/EnemyRows
@onready var speed_label: Label = $VBoxContainer/SpeedLabel
@onready var speed_slider: HSlider = $VBoxContainer/SpeedSlider
@onready var start_button: Button = $VBoxContainer/StartButton

var counts: Array[int] = []
var count_labels: Array[Label] = []
var min_points: int = 0
var max_points: int = 0

func _ready() -> void:
	for i in enemy_types.size():
		counts.append(0)
		add_row(i)
	speed_slider.value_changed.connect(_on_speed_changed)
	start_button.pressed.connect(_on_start_pressed)
	_on_speed_changed(speed_slider.value)

func open(wave_number: int, new_min: int, new_max: int) -> void:
	min_points = new_min
	max_points = new_max
	title_label.text = "Wave " + str(wave_number)
	for i in counts.size():
		counts[i] = 0
	refresh()
	show()

func add_row(index: int) -> void:
	var type := enemy_types[index]
	var row := HBoxContainer.new()

	var name_label := Label.new()
	name_label.text = type.display_name + " (" + str(type.cost) + " pts)"
	name_label.custom_minimum_size.x = 160

	var minus := Button.new()
	minus.text = "-"
	minus.pressed.connect(change_count.bind(index, -1))

	var count_label := Label.new()
	count_label.custom_minimum_size.x = 40
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var plus := Button.new()
	plus.text = "+"
	plus.pressed.connect(change_count.bind(index, 1))

	row.add_child(name_label)
	row.add_child(minus)
	row.add_child(count_label)
	row.add_child(plus)
	enemy_rows.add_child(row)
	count_labels.append(count_label)

func change_count(index: int, amount: int) -> void:
	counts[index] = maxi(counts[index] + amount, 0)
	refresh()

func total_points() -> int:
	var total := 0
	for i in counts.size():
		total += counts[i] * enemy_types[i].cost
	return total

func refresh() -> void:
	for i in counts.size():
		count_labels[i].text = str(counts[i])
	var total := total_points()
	points_label.text = "Points: %d   (Demon Lord expects %d, max %d)" % [total, min_points, max_points]
	start_button.disabled = total < min_points or total > max_points

func _on_speed_changed(value: float) -> void:
	if value <= 0.0:
		speed_label.text = "Spawn speed: all at once"
	else:
		speed_label.text = "Spawn speed: one every %.2f s" % value

func _on_start_pressed() -> void:
	var wave: Array[PackedScene] = []
	for i in counts.size():
		for n in counts[i]:
			wave.append(enemy_types[i].scene)
	hide()
	wave_confirmed.emit(wave, speed_slider.value)
