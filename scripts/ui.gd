extends Node2D

@onready var player: CharacterBody2D = %player
@onready var dash_cover: TextureProgressBar = $dash_cover
@onready var claw_cover: TextureProgressBar = $claw_cover
@onready var pounce_cover: TextureProgressBar = $pounce_cover

@onready var paw_1: Sprite2D = $paw1
@onready var paw_2: Sprite2D = $paw2
@onready var paw_3: Sprite2D = $paw3
@onready var fader: AnimationPlayer = $fader
@onready var healthbar: AnimatedSprite2D = $healthbar

@onready var pounce_frame: Sprite2D = $pounce_frame
@onready var dash_frame: Sprite2D = $dash_frame
@onready var claw_frame: Sprite2D = $claw_frame
@onready var camera: Camera2D = %camera
@onready var appearr: AnimationPlayer = $appearr

func skill_appear(skill: String) -> void:
	appearr.play(skill)
	await wait(0.2)
	Sound.get_node('dash').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('dash').playing = true

func wait(t: float) -> void:
	if get_tree():
		await get_tree().create_timer(t).timeout

func _ready() -> void:
	global.remove_health.connect(remove_health)
	global.restore_health.connect(restore_health)
	global.skill_appear.connect(skill_appear)
	
	if !global.dash_unlocked:
		dash_frame.visible = false
	if !global.claw_unlocked:
		claw_frame.visible = false
		healthbar.visible = false
		paw_1.visible = false
		paw_2.visible = false
		paw_3.visible = false
	if !global.pounce_unlocked:
		pounce_frame.visible = false

func restore_health() -> void:
	global.player_health = 3
	fader.play('RESET')

func remove_health() -> void:
	global.player_health -= 1
	if global.player_health == 2:
		fader.play('1')
	elif global.player_health == 1:
		fader.play('2')
	elif global.player_health == 0:
		fader.play('3')

func queueSomethingFree(instance: Variant) -> void:
	instance.queue_free()

func _process(delta: float) -> void:
	if global.camera_locked: global_position = camera.global_position
	update_cooldown_covers()

func update_cooldown_covers() -> void:
	dash_cover.max_value = global.DASHCOOLDOWN
	claw_cover.max_value = global.CLAWCOOLDOWN
	pounce_cover.max_value = global.POUNCECOOLDOWN
	dash_cover.value = global.dash_cooldown_timer
	claw_cover.value = global.claw_cooldown_timer
	pounce_cover.value = global.pounce_cooldown_timer
	
	dash_cover.step = dash_cover.max_value / 20.0
	claw_cover.step = claw_cover.max_value / 20.0
	pounce_cover.step = pounce_cover.max_value / 20.0
