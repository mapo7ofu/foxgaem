extends Node2D

@onready var mound_bottom_sample: AnimatedSprite2D = $mound_bottom_sample
@onready var mound_top_sample: AnimatedSprite2D = $mound_top_sample
@onready var player: CharacterBody2D = %player

var all_mounds: Array = []
var mound_times: Dictionary

var mound_interval: float = 0.02
var mound_timer: float = 0.0
var mounds_in_patch: int = 1
var mounds_spread: Vector2 = Vector2(16.0, 8.0)

var amount_of_holes: int = 0

var mound_spawn_time: float = 0.0

var delay_before_fade: float = 1.0
var fade_variation: float = 0.2

func _ready() -> void:
	global.another_hole.connect(another_hole)

func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func another_hole() -> void:
	amount_of_holes += 1
	if amount_of_holes > global.max_holes_at_a_time:
		amount_of_holes -= 1
		await wait(delay_before_fade)
		setup_mound_removal()

func setup_mound_removal() -> void:
	var current_mound_times: Dictionary = all_mounds[0]
	all_mounds.remove_at(0)
	for time: float in current_mound_times:
		var mound_bottom: AnimatedSprite2D = current_mound_times[time][0]
		var mound_top: AnimatedSprite2D = current_mound_times[time][1]
		var time_before_fade: float = time + randf_range(-fade_variation, fade_variation)
		get_tree().create_timer(time_before_fade).timeout.connect(fade_away_mound.bind(mound_bottom))
		get_tree().create_timer(time_before_fade).timeout.connect(fade_away_mound.bind(mound_top))

func fade_away_mound(mound_instance: AnimatedSprite2D) -> void:
	for i in range(50):
		mound_instance.modulate.a -= 0.02
		await get_tree().create_timer(0.01).timeout
	mound_instance.queue_free()

func place_mound() -> void:
	for i in range(mounds_in_patch):
		#play sound - later
		if !global.camera_shaking:
			global.camera_shake.emit(1.0, 0.1)
		var new_mound_bottom: AnimatedSprite2D = mound_bottom_sample.duplicate(0)
		var new_mound_top: AnimatedSprite2D = mound_top_sample.duplicate(0)
		add_child(new_mound_bottom)
		add_child(new_mound_top)
		new_mound_bottom.global_position = player.global_position
		new_mound_top.global_position = player.global_position
		var offset: Vector2 = Vector2(0.0, 8.0) + Vector2(randi_range(-mounds_spread.x/2, mounds_spread.x/2), randi_range(-mounds_spread.y/2, mounds_spread.y/2))
		new_mound_bottom.global_position += offset
		new_mound_top.global_position += offset
		
		var sprite_num = randi_range(1, 5)
		new_mound_bottom.play('mound' + str(sprite_num))
		new_mound_top.play('mound' + str(sprite_num))
		
		new_mound_bottom.visible = true
		new_mound_top.visible = true
		
		mound_times[mound_spawn_time] = [new_mound_bottom, new_mound_top]

func _process(delta: float) -> void:
	if global.player_underground:
		mound_spawn_time += delta
		mound_timer = max(0.0, mound_timer - delta)
		if mound_timer == 0.0:
			mound_timer = mound_interval
			place_mound()
	else:
		mound_timer = 0.0
		mound_spawn_time = 0.0
		if mound_times != {}:
			all_mounds.append(mound_times)
			mound_times = {}
