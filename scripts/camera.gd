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
		global_position = player.global_position
	
	if shake_timer > 0.0:
		shake_timer = max(0.0, shake_timer - delta)
		offset = Vector2(randf_range(-shake_magnitude, shake_magnitude), randf_range(-shake_magnitude, shake_magnitude))
	else:
		global.camera_shaking = false
		offset = Vector2.ZERO
