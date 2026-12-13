extends PanelContainer

signal closed

@onready var portrait: TextureRect = $HBoxContainer/Portrait
@onready var title_label: Label = $HBoxContainer/VBoxContainer/MessageTitle
@onready var body_label: Label = $HBoxContainer/VBoxContainer/MessageBody
@onready var button: Button = $HBoxContainer/VBoxContainer/MessageButton
@onready var text_sound: AudioStreamPlayer = $TextSound

@export var letters_per_second: float = 60.0
@export var letters_per_sound: int = 5

var typing: Tween
var next_sound: int = 0

func _ready() -> void:
	button.pressed.connect(_on_button_pressed)
	hide()

func show_message(title: String, body: String, button_text: String, face: Texture2D = null) -> void:
	title_label.text = title
	body_label.text = body
	button.text = button_text
	portrait.texture = face
	portrait.visible = face != null
	body_label.visible_characters = 0
	next_sound = 0
	var letters := body_label.get_total_character_count()
	typing = create_tween()
	typing.tween_method(type_letters, 0, letters, maxf(letters / letters_per_second, 0.01))
	show()
	button.grab_focus()
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15).from(0.0)

func type_letters(count: int) -> void:
	body_label.visible_characters = count
	if count >= next_sound:
		next_sound = count + letters_per_sound
		text_sound.play()

func _on_button_pressed() -> void:
	if typing != null and typing.is_running():
		typing.kill()
		body_label.visible_characters = -1
		return
	hide()
	closed.emit()
