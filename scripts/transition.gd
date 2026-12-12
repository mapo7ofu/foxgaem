extends CanvasLayer

@onready var transitioner: AnimationPlayer = $transitioner

func nest_transition_close() -> void:
	transitioner.play('nest_close')

func nest_transition_open() -> void:
	transitioner.play('nest_open')

func nest_transition_fully_open() -> void:
	transitioner.play('nest_fully_open')
