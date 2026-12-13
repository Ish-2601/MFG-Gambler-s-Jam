class_name MonsterRow
extends HBoxContainer

signal count_changed(amount: int)

func _ready() -> void:
	$MinusButton.pressed.connect(count_changed.emit.bind(-1))
	$PlusButton.pressed.connect(count_changed.emit.bind(1))

func setup(type: EnemyType, icon: Texture2D, description: String) -> void:
	$Icon.texture = icon
	$Icon.modulate = type.color
	$Info/NameLabel.text = "%s  -  %d pts" % [type.display_name, type.cost]
	$Info/SummaryLabel.text = type.summary
	tooltip_text = description

func show_count(count: int) -> void:
	$CountLabel.text = str(count)
