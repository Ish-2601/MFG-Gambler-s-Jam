extends PanelContainer

@export var appraisal_panel: Control
@export var pause_menu: Control

var fast := false

func _ready() -> void:
	%PauseButton.pressed.connect(toggle_pause)
	%FastButton.pressed.connect(toggle_fast)
	Engine.time_scale = 1.0
	hide()

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_SPACE:
		toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_F:
		toggle_fast()
		get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	if not visible:
		return
	var paused := get_tree().paused
	%PauseButton.text = "Resume  [Space]" if paused else "Pause  [Space]"
	%PausedLabel.visible = paused and not pause_menu.visible
	appraisal_panel.visible = paused

func toggle_pause() -> void:
	if pause_menu.visible:
		return
	get_tree().paused = not get_tree().paused

func toggle_fast() -> void:
	fast = not fast
	Engine.time_scale = 2.0 if fast else 1.0
	%FastButton.text = "Speed: 2x  [F]" if fast else "Speed: 1x  [F]"

func start() -> void:
	Engine.time_scale = 2.0 if fast else 1.0
	show()

func stop() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	%PausedLabel.hide()
	appraisal_panel.show()
	hide()
