extends Node2D

@onready var viner: AnimationPlayer = $misc/vine/viner

var enemies_dead: int = 0

func _ready() -> void:
	global.enemy_lob_at.connect(anotherenemy)

func anotherenemy(_pos: Vector2, _enemy_name: String) -> void:
	enemies_dead += 1
	if enemies_dead == 10:
		viner.play('disappear')
		Sound.get_node('dash').pitch_scale = randf_range(0.8, 1.2)
		Sound.get_node('dash').playing = true
