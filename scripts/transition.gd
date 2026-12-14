extends CanvasLayer

@onready var transitioner: AnimationPlayer = $transitioner
@onready var black: ColorRect = $CanvasGroup/black
@onready var circle: Sprite2D = $CanvasGroup/circle
@onready var player_death: AnimatedSprite2D = $player_death
@onready var dier: AnimationPlayer = $dier
@onready var skill_sprite: AnimatedSprite2D = $canvasskiller/skill_sprite
@onready var skillname: RichTextLabel = $canvasskiller/skillname
@onready var skilldescription: RichTextLabel = $canvasskiller/skilldescription
@onready var skiller: AnimationPlayer = $skiller

var waiting_for_action: bool = false

func nest_transition_close() -> void:
	transitioner.play('nest_close')

func nest_transition_open() -> void:
	transitioner.play('nest_open')

func nest_transition_fully_open() -> void:
	transitioner.play('nest_fully_open')

func screen_open() -> void:
	transitioner.play_backwards('screen_close')

func screen_close() -> void:
	transitioner.play('screen_close')

func transition_to_screen(screen: int, pos: Vector2, flip_player: bool) -> void:
	global.block_player_abilities
	global.set_player_freeze.emit(true)
	global.player_destination_pos = pos
	global.is_player_destination = true
	global.player_destination_flip = flip_player
	var new_screen_path: String = global.screen_to_path[screen]
	Transition.screen_close()
	await wait(1.1)
	get_tree().change_scene_to_file(new_screen_path)
	global.screen = screen

func deathscreen() -> void:
	print('a')
	circle.scale = Vector2.ZERO
	dier.play('RESET')
	print('b')
	await dier.animation_finished
	print('c')
	player_death.flip_h = global.player_flip
	dier.play('appear')
	print('d')
	await dier.animation_finished
	print('e')
	waiting_for_action = true
	while waiting_for_action:
		await wait(0.04)
	Sound.get_node('rest').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('rest').playing = true
	print('f')
	global.restore_health.emit()
	global.respawn.emit()
	dier.play('respawn')
	print('g')
	await dier.animation_finished
	print('h')
	await wait(0.4)
	dier.play('fade')
	print('i')

func acquire_skill(skill_name: String) -> void:
	if skill_name == 'claw':
		skill_sprite.play('claw')
		skillname.text = 'Claw'
		skilldescription.text = 'Press [C] to destroy anything in your path'
	elif skill_name == 'dash':
		skill_sprite.play('dash')
		skillname.text = 'Dash'
		skilldescription.text = 'Press [X] to launch yourself forward'
	elif skill_name == 'pounce':
		skill_sprite.play('pounce')
		skillname.text = 'Pounce'
		skilldescription.text = 'Press [Z] to burrow beneath thine adversaries'
	skiller.play('appear')

func remove_skiller() -> void:
	skiller.play('disappear')

func wait(t: float) -> void:
	if get_tree():
		await get_tree().create_timer(t).timeout

func _process(delta: float) -> void:
	if waiting_for_action:
		if Input.is_action_just_pressed('action'):
			waiting_for_action = false
