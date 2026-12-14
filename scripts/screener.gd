extends Area2D

@export var destination_screen: int
@export var destination_pos: Vector2
@export var flip_player: bool

func _on_body_entered(_body: Node2D) -> void:
	Transition.transition_to_screen(destination_screen, destination_pos, flip_player)
