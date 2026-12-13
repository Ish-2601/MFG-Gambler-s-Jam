extends Node2D

@export var rise: float = 40.0
@export var duration: float = 0.6

var amount: float = 0.0
var color := Color.WHITE

func _ready() -> void:
	$Label.text = str(roundi(amount))
	$Label.modulate = color
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position:y", position.y - rise, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(self, "modulate:a", 0.0, duration / 2.0).set_delay(duration / 2.0)
	tween.chain().tween_callback(queue_free)
