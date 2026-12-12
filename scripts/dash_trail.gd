extends CanvasGroup

@onready var trail_sample: Sprite2D = $trail_sample
@onready var player: CharacterBody2D = %player

var trail_timer: float = 0.0
var trail_interval: float = 0.1
var trail_duration: float = 0.3

var first_trail: bool = true

func _ready() -> void:
	global.leave_trail.connect(leave_trail)

func _process(delta: float) -> void:
	trail_timer += delta
	if trail_timer > trail_interval or (global.player_in_dash && first_trail):
		first_trail = false
		trail_timer = 0.0
		if global.player_in_dash:
			leave_trail()
	if !global.player_in_dash:
		first_trail = true

func leave_trail() -> void:
	var new_trail: Sprite2D = trail_sample.duplicate(0)
	add_child(new_trail)
	new_trail.global_position = player.get_node('shake_container').get_node('squash_container').global_position
	new_trail.scale = player.get_node('shake_container').get_node('squash_container').scale
	new_trail.flip_h = player.get_node('shake_container').get_node('squash_container').get_node('body').flip_h
	new_trail.visible = true
	
	await get_tree().create_timer(trail_duration).timeout
	for i in range(25):
		new_trail.modulate.a -= 0.04
		await get_tree().create_timer(0.01).timeout
	new_trail.queue_free()
