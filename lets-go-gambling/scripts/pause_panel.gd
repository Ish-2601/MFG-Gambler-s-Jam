extends ColorRect

signal quit_to_title

var can_pause := false

func _ready() -> void:
	$CenterContainer/PanelContainer/VBoxContainer/ResumeButton.pressed.connect(resume)
	$CenterContainer/PanelContainer/VBoxContainer/QuitToTitleButton.pressed.connect(_on_quit_pressed)
	hide()

func _unhandled_input(event: InputEvent) -> void:
	if can_pause and event.is_action_pressed("ui_cancel"):
		if visible:
			resume()
		else:
			show()
			get_tree().paused = true
		get_viewport().set_input_as_handled()

func resume() -> void:
	hide()
	get_tree().paused = false

func _on_quit_pressed() -> void:
	resume()
	quit_to_title.emit()
