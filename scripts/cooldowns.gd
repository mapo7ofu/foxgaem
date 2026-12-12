extends Control
@onready var claw: RichTextLabel = $claw
@onready var dash: RichTextLabel = $dash
@onready var pounce: RichTextLabel = $pounce

func _process(delta: float) -> void:
	claw.text = str(global.claw_cooldown_timer)
	dash.text = str(global.dash_cooldown_timer)
	pounce.text = str(global.pounce_cooldown_timer)
