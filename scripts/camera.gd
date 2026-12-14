extends Camera2D

@onready var player: CharacterBody2D = %player

var shake_timer: float = 0.0
var shake_magnitude: float = 0.0

func _ready() -> void:
	global.camera_shake.connect(camera_shake)

func camera_shake(magnitude: float, duration: float):
	global.camera_shaking = true
	shake_timer = duration
	shake_magnitude = magnitude

func _physics_process(delta: float) -> void:
	if global.camera_locked && player:
		var max: Vector2 = global.screen_max[global.screen]
		var min: Vector2 = global.screen_min[global.screen]
		
		if player.global_position.x > max.x: global_position.x = max.x
		elif player.global_position.x < min.x: global_position.x = min.x
		else: global_position.x = player.global_position.x
		if player.global_position.y < max.y: global_position.y = max.y
		elif player.global_position.y > min.y: global_position.y = min.y
		else: global_position.y = player.global_position.y
		
	if shake_timer > 0.0:
		shake_timer = max(0.0, shake_timer - delta)
		offset = Vector2(randf_range(-shake_magnitude, shake_magnitude), randf_range(-shake_magnitude, shake_magnitude))
	else:
		global.camera_shaking = false
		offset = Vector2.ZERO
