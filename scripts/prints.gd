extends CanvasGroup

@onready var prints_sample: AnimatedSprite2D = $prints_sample
@onready var underprints_sample: AnimatedSprite2D = $underprints_sample
@onready var player: CharacterBody2D = %player

var print_duration: float = 3.0

func _ready() -> void:
	global.leave_print.connect(leave_print)

func leave_print() -> void:
	var new_print: AnimatedSprite2D = prints_sample.duplicate(0)
	var new_underprint: AnimatedSprite2D = underprints_sample.duplicate(0)
	add_child(new_underprint)
	add_child(new_print)
	move_child(new_underprint, 0)
	
	var print_pos: Vector2
	var print_scale: Vector2
	var print_anim: String
	print_pos = Vector2(player.global_position.x - 4.0 * global.player_dir.x, player.global_position.y + 6.0) + Vector2(randi_range(-4, 4), randi_range(-4, 4))
	print_scale = Vector2(randf_range(0.7, 0.9), randf_range(0.7, 0.9))
	print_anim = 'print' + str(randi_range(1, 6))
	
	new_print.global_position = print_pos
	new_underprint.global_position = print_pos
	new_print.scale = print_scale
	new_underprint.scale = print_scale
	new_print.play(print_anim)
	new_underprint.play(print_anim)
	
	new_print.visible = true
	new_underprint.visible = true
	
	if get_tree():
		await get_tree().create_timer(print_duration * randf_range(0.8, 1.2)).timeout
	for i in range(40):
		new_print.modulate.a -= 0.025
		new_underprint.modulate.a -= 0.025
		if get_tree():
			await get_tree().create_timer(0.01).timeout
	new_print.queue_free()
	new_underprint.queue_free()
