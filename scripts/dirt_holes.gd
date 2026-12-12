extends Node2D

@onready var hole_bottom_sample: Sprite2D = $hole_bottom_sample
@onready var hole_top_sample: Sprite2D = $hole_top_sample
@onready var hole_top_top_sample: Sprite2D = $hole_top_top_sample
@onready var player: CharacterBody2D = %player

var amount_of_holes: int = 0

var delay_before_fade: float = 1.0

var spawn_time_since_pounce: float = 0.0

var all_hole_times: Array = []
var hole_times: Dictionary = {}

func _ready() -> void:
	global.create_dirt_hole.connect(create_dirt_hole)
	global.another_hole.connect(another_hole)

func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func another_hole() -> void:
	amount_of_holes += 1
	if amount_of_holes > global.max_holes_at_a_time:
		await wait(delay_before_fade)
		setup_hole_removal()

func setup_hole_removal() -> void:
	var hole_dicts: Array = [all_hole_times[0]]
	all_hole_times.remove_at(0)
	
	for dict: Dictionary in hole_dicts:
		var i: int = 0
		for time: float in dict:
			i += 1
			if i == 2: await wait(0.0) # doesn't make it look any bettke r darint ahuna.hs
			var hole_array: Array = dict[time]
			var hole_bottom: Sprite2D = hole_array[0]
			var hole_top: Sprite2D = hole_array[1]
			var hole_top_top: Sprite2D = hole_array[2]
			get_tree().create_timer(time).timeout.connect(fade_away_hole.bind(hole_bottom))
			get_tree().create_timer(time).timeout.connect(fade_away_hole.bind(hole_top))
			get_tree().create_timer(time).timeout.connect(fade_away_hole.bind(hole_top_top))

func fade_away_hole(hole_instance: Sprite2D) -> void:
	for i in range(50):
		hole_instance.modulate.a -= 0.02
		await get_tree().create_timer(0.01).timeout
	hole_instance.queue_free()

func create_dirt_hole(with_particles: bool = false) -> void:
	var new_hole_bottom: Sprite2D = hole_bottom_sample.duplicate(0)
	var new_hole_top: Sprite2D = hole_top_sample.duplicate(0)
	var new_hole_top_top: Sprite2D = hole_top_top_sample.duplicate(0)
	add_child(new_hole_bottom)
	add_child(new_hole_top)
	add_child(new_hole_top_top)
	new_hole_bottom.global_position = player.global_position + Vector2(0.0, 6.0)
	new_hole_top.global_position = player.global_position + Vector2(0.0, 6.0)
	new_hole_top_top.global_position = player.global_position + Vector2(0.0, 6.0)
	new_hole_bottom.visible = true
	new_hole_top.visible = true
	new_hole_top_top.visible = true
	
	global.camera_shake.emit(2.0, 0.1)
	
	hole_times[spawn_time_since_pounce] = [new_hole_bottom, new_hole_top, new_hole_top_top]
	
	if with_particles:
		pass #partikeles

func _process(delta: float) -> void:
	if global.player_underground:
		spawn_time_since_pounce += delta
	else:
		spawn_time_since_pounce = 0.0
		if hole_times != {}:
			all_hole_times.append(hole_times)
			hole_times = {}
