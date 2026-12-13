extends PanelContainer

signal closed

@onready var title_label: Label = $VBoxContainer/MessageTitle
@onready var body_label: Label = $VBoxContainer/MessageBody
@onready var button: Button = $VBoxContainer/MessageButton

func _ready() -> void:
	button.pressed.connect(_on_button_pressed)
	hide()

func show_message(title: String, body: String, button_text: String) -> void:
	title_label.text = title
	body_label.text = body
	button.text = button_text
	show()

func _on_button_pressed() -> void:
	hide()
	closed.emit()
