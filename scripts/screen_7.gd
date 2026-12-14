extends Node2D

@onready var button_sprite: AnimatedSprite2D = $misc/button
@onready var button_collider: CollisionShape2D = $misc/button_collision/button_collider
@onready var locker: AnimationPlayer = $locker
@onready var enemier: AnimationPlayer = $enemier
@onready var button_interaction: Area2D = $interactions/button_interaction

var enemies_killed: int = 0
var wave: int = 0

func dash() -> void:
	Sound.get_node('dash').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('dash').playing = true
	global.camera_shake.emit(2.0, 0.1)

func shakeless_dash() -> void:
	Sound.get_node('dash').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('dash').playing = true

func _ready() -> void:
	global.button.connect(button)
	global.enemy_lob_at.connect(enemy_dead)

func enemy_dead(pos: Vector2, enemy_name: String) -> void:
	enemies_killed += 1
	if wave == 1 && enemies_killed > 0: wave_2()
	elif wave == 2 && enemies_killed > 2: wave_3()
	elif wave == 3 && enemies_killed == 1: over()

func wait(t: float) -> void:
	if get_tree():
		await get_tree().create_timer(t)

func wave_2():
	enemier.play('wave_2')
	enemies_killed = 0
	wave = 2
	
func wave_3() -> void:
	enemier.play("wave_3")
	enemies_killed = 0
	wave = 3

func over() -> void:
	locker.play_backwards('disappear')

func button() -> void:
	button_interaction.monitoring = false
	button_sprite.play('pressed')
	button_sprite.z_index = 41
	button_collider.disabled = true
	Sound.get_node('button').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('button').playing = true
	if get_tree():
		await get_tree().create_timer(1.0).timeout
	locker.play('appear')
	dash()
	await wait(0.2)
	dash()
	await wait(0.4)
	global.set_player_freeze.emit(false)
	global.block_player_abilities = false
	await wait(1.0)
	enemier.play("wave1")
	enemies_killed = 0
	wave = 1
