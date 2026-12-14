extends Node2D

@onready var button_sprite: AnimatedSprite2D = $misc/button
@onready var button_collider: CollisionShape2D = $misc/button_collision/button_collider
@onready var viner: AnimationPlayer = $misc/viner
@onready var boulderer: AnimationPlayer = $misc/boulderer

func _ready() -> void:
	global.button.connect(button)

func button() -> void:
	button_sprite.play('pressed')
	button_sprite.z_index = 41
	button_collider.disabled = true
	Sound.get_node('button').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('button').playing = true
	if get_tree():
		await get_tree().create_timer(1.0).timeout
	viner.play("remove_vine")
	global.camera_shake.emit(2.0, 0.1)
	Sound.get_node('dash').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('dash').playing = true
	await viner.animation_finished
	if get_tree():
		await get_tree().create_timer(0.2).timeout
	boulderer.play('fall')
	await boulderer.animation_finished
	global.set_player_freeze.emit(false)
	global.block_player_abilities = false

func camera_shake() -> void:
	global.camera_shake.emit(2.0, 0.1)
	Sound.get_node('hurt').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('hurt').playing = true
