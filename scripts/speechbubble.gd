extends Node2D

@onready var label_sample: RichTextLabel = $label_sample
@onready var background_sample: ColorRect = $background_sample
@onready var frame_sample: Line2D = $frame_sample

#customisablestuff
var max_width: float = 80.0
var margin: Vector2 = Vector2(4.0, 4.0)

#all bubble configurations and nodes indexed
var bubble_frames: Dictionary = {}
var bubble_labels: Dictionary = {}
var bubble_backgrounds: Dictionary = {}
var bubble_sizes: Dictionary = {}
var bubble_poses: Dictionary = {}
var bubble_options: Dictionary = {}
var bubble_option_select: Dictionary = {}
var bubble_gone: Dictionary = {}
var bubble_tweens: Dictionary = {}

#if option isn't in option_to_callable it's (probably) in close_options
var option_to_callable: Dictionary = {
	'nest': Callable(self, 'move_to_nest'),
	'button': Callable(self, 'button'),
	'claw': Callable(self, 'claw'),
	'dash': Callable(self, 'dash'),
	}
var close_options: Array = ['close']

func claw(bubble_tag: String) -> void:
	remove_speechbubble(bubble_tag, false)
	global.acquire_claw.emit()

func dash(bubble_tag: String) -> void:
	remove_speechbubble(bubble_tag, false)
	global.acquire_dash.emit()

func button(bubble_tag: String) -> void:
	remove_speechbubble(bubble_tag, false)
	global.button.emit()

func move_to_nest(bubble_tag: String):
	remove_speechbubble(bubble_tag, false)
	if global.nest_screen < 1000:
		global.latest_respawn_screen = global.nest_screen
	global.move_to_nest.emit()

func fetch_tween(tag: String) -> Tween:
	reset_tween(tag)
	var squasher_tween: Tween = bubble_tweens[tag]
	return squasher_tween

func reset_tween(tag: String) -> void:
	var tween: Tween = bubble_tweens[tag]
	if tween: tween.kill()
	tween = get_tree().create_tween()
	bubble_tweens[tag] = tween

func appear(tag: String):
	var squasher_tween: Tween = fetch_tween(tag)
	var target_size: Vector2 = bubble_sizes[tag]
	bubble_sizes[tag] = Vector2.ZERO
	squasher_tween.tween_property(self, 'bubble_sizes:' + tag, target_size, 1.2).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.4).timeout
	global.able_to_continue = true

func _ready() -> void:
	global.speechbubble.connect(speechbubble)

var speech_bubble_callable: Callable = Callable(self, 'speechbubble')

func instance_label(text: String, pos: Vector2, tag: String) -> RichTextLabel:
	var new_label: RichTextLabel = label_sample.duplicate(0)
	add_child(new_label)
	
	bubble_labels[tag] = new_label
	
	new_label.text = text
	new_label.visible = true
	
	var total_text_vec: Vector2 = label_sample.get_theme_font('normal_font').get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, label_sample.get_theme_font_size('normal_font_size'))
	var ttmw_ratio: float = total_text_vec.x / max_width #totaltomaxwidthratio
	
	var new_width: float = max_width + max_width * (ttmw_ratio / 10)
	
	var newnewvec: Vector2 = label_sample.get_theme_font('normal_font').get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, new_width, label_sample.get_theme_font_size('normal_font_size'), -1)
	if int(newnewvec.x) % 2 == 1: newnewvec.x += 1
	
	new_label.size.x = newnewvec.x * bubble_sizes[tag].x
	new_label.size.y = newnewvec.y
	
	if bubble_options != {}:
		new_label.size.y += 12
		new_label.text += fetch_option_extension_string(tag, 0)
	
	new_label.global_position = pos
	center_label(tag)
	
	return new_label

func instance_frame(pos: Vector2, tag: String) -> Line2D:
	var new_frame: Line2D = frame_sample.duplicate(0)
	add_child(new_frame)
	
	bubble_frames[tag] = new_frame
	
	new_frame.global_position = pos
	new_frame.visible = true
	
	return new_frame

func instance_background(label_instance: RichTextLabel, tag: String) -> ColorRect:
	var new_background: ColorRect = background_sample.duplicate(0)
	add_child(new_background)
	
	bubble_backgrounds[tag] = new_background
	
	new_background.visible = true
	new_background.global_position = label_instance.global_position
	new_background.size = label_instance.size + margin * 4
	
	return new_background

func speechbubble(text: String, pos: Vector2, tag: String, options: Dictionary) -> void:
	global.able_to_continue = false
	#add to dicts1
	bubble_sizes[tag] = Vector2.ONE
	bubble_poses[tag] = pos
	bubble_options[tag] = options
	bubble_option_select[tag] = 0
	bubble_gone[tag] = false
	bubble_tweens[tag] = get_tree().create_tween()
	
	#instance label
	var new_label: RichTextLabel = instance_label(text, pos, tag)
	var new_frame: Line2D = instance_frame(pos, tag)
	var new_background: ColorRect = instance_background(new_label, tag)
	
	appear(tag)

func size_to_points(size_vector: Vector2) -> Array:
	var point_array: Array = []
	if bubble_options == {}:
		point_array.append(Vector2(-size_vector.x / 2, -size_vector.y / 2))
		point_array.append(Vector2(size_vector.x / 2, -size_vector.y / 2))
		point_array.append(Vector2(size_vector.x / 2, size_vector.y / 2))
		point_array.append(Vector2(-size_vector.x / 2, size_vector.y / 2))
	else:
		point_array.append(Vector2(-size_vector.x / 2, -size_vector.y / 2 + 6))
		point_array.append(Vector2(size_vector.x / 2, -size_vector.y / 2 + 6))
		point_array.append(Vector2(size_vector.x / 2, size_vector.y / 2 + 6))
		point_array.append(Vector2(-size_vector.x / 2, size_vector.y / 2 + 6))
	
	return point_array

func set_frame_points(tag: String):
	var label_instance: RichTextLabel = bubble_labels[tag]
	var frame_instance: Line2D = bubble_frames[tag]
	
	#fetch poitns and pass to frame
	var frame_points: Array = size_to_points(label_instance.size + margin * 2)
	#adjust to label pos
	for point: Vector2 in frame_points: point.x += label_instance.global_position.x; point.y += label_instance.global_position.y
	frame_instance.points = frame_points

func adjust_bubble_size(tag: String):
	var label_instance: RichTextLabel = bubble_labels[tag]
	var frame_instance: Line2D = bubble_frames[tag]
	var background_instance: ColorRect = bubble_backgrounds[tag]
	
	#set scale of sprites to variable
	label_instance.scale = bubble_sizes[tag]
	frame_instance.scale = bubble_sizes[tag]
	background_instance.scale = bubble_sizes[tag]
	
	#snap to prevent wobbling
	if label_instance.scale.x < 0.16: label_instance.scale.x = 0.0
	if label_instance.scale.y < 0.16: label_instance.scale.y = 0.0
	
	if background_instance.scale.x < 0.16: background_instance.scale.x = 0.0
	if background_instance.scale.y < 0.16: background_instance.scale.y = 0.0
	
	if frame_instance.scale.x < 0.16: frame_instance.scale.x = 0.0
	if frame_instance.scale.y < 0.16: frame_instance.scale.y = 0.0
	
	
	if label_instance.scale.x > 0.98 && label_instance.scale.x < 1.05: label_instance.scale.x = 1.0
	if label_instance.scale.y > 0.98 && label_instance.scale.y < 1.05: label_instance.scale.y = 1.0
	
	if background_instance.scale.x > 0.98 && background_instance.scale.x < 1.05: background_instance.scale.x = 1.0
	if background_instance.scale.y > 0.98 && background_instance.scale.y < 1.05: background_instance.scale.y = 1.0
	
	if frame_instance.scale.x > 0.98 && frame_instance.scale.x < 1.05: frame_instance.scale.x = 1.0
	if frame_instance.scale.y > 0.98 && frame_instance.scale.y < 1.05: frame_instance.scale.y = 1.0

#XD
func fetch_random_args() -> Array:
	return [str(randi_range(100000, 1000000000)) + '\n' + str(randi_range(100000, 1000000000)), Vector2(randi_range(-100, 100), randi_range(-64, 64)), str(randi_range(0, 1000000)), {'ya': 'close', 'narr': 'close'}]

#var timer: float = 0.0
#var interval: float = 0.05

func _process(delta: float) -> void:
	#timer += delta
	#if timer >= interval:
		#timer = 0.0
		#speechbubble.callv(fetch_random_args())
	
	for tag: String in bubble_labels:
		set_frame_points(tag)
		adjust_bubble_size(tag)
		center_background(tag)
		center_label(tag)
		if !bubble_gone[tag]:
			update_selection(tag)
			if global.able_to_continue:
				check_for_coninuation(tag)

func check_for_coninuation(tag: String) -> void:
	if Input.is_action_just_pressed('action'):
		continue_bubble(tag)

func fetch_chosen_option_tag(tag: String) -> String:
	return bubble_options[tag].values()[bubble_option_select[tag]]

func continue_bubble(tag) -> void:
	var chosen_option_tag: String = fetch_chosen_option_tag(tag)
	if bubble_options == {} or chosen_option_tag in close_options:
		remove_speechbubble(tag, true)
	else:
		proceed_to_option(chosen_option_tag, tag)

func proceed_to_option(option_tag: String, bubble_tag: String) -> void:
	var callable: Callable = option_to_callable[option_tag]
	callable.call(bubble_tag)

func update_option_value(tag: String) -> void:
	var amount_of_options: int = bubble_options[tag].size()
	if Input.is_action_just_pressed('right'):
		if bubble_option_select[tag] == amount_of_options - 1:
			bubble_option_select[tag] = 0
		else:
			bubble_option_select[tag] += 1
	elif Input.is_action_just_pressed('left'):
		if bubble_option_select[tag] == 0:
			bubble_option_select[tag] = amount_of_options - 1
		else:
			bubble_option_select[tag] -= 1

func fetch_option_extension_string(tag: String, selected_option: int = 0) -> String:
	if !bubble_options[tag].keys(): return ''
	if selected_option == 0:
		return '[fill]' + bubble_options[tag].keys()[0] + '< ' + bubble_options[tag].keys()[1] + '[/fill]'
	else:
		return '[fill]' + bubble_options[tag].keys()[0] + ' >' + bubble_options[tag].keys()[1] + '[/fill]'

func bob(tag: String) -> void:
	var squasher_tween: Tween = fetch_tween(tag)
	bubble_sizes[tag] = Vector2(1.2, 0.8)
	squasher_tween.tween_property(self, 'bubble_sizes:' + tag, Vector2.ONE, 1.0).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func update_option_display(tag: String) -> void:
	var option_extension_length: int = len(fetch_option_extension_string(tag))
	var label_instance: RichTextLabel = bubble_labels[tag]
	
	var text_prior: String = label_instance.text #compare and bob if there's achange
	
	label_instance.text = label_instance.text.left(-option_extension_length)
	label_instance.text += fetch_option_extension_string(tag, bubble_option_select[tag])
	
	var text_after: String = label_instance.text #compare and bob if there's achange
	
	#compare and bob if there's achange
	if text_after != text_prior: bob(tag); global.able_to_continue = true

func update_selection(tag: String) -> void:
	if bubble_options[tag]:
		update_option_value(tag)
		update_option_display(tag)

func disappear(tag: String) -> void:
	var squasher_tween: Tween = fetch_tween(tag)
	squasher_tween.tween_property(self, 'bubble_sizes:' + tag, Vector2.ZERO, 1.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func remove_speechbubble(tag: String, unfreeze_player: bool) -> void:
	bubble_gone[tag] = true
	disappear(tag)
	if unfreeze_player:
		global.set_player_freeze.emit(false)
		global.block_player_abilities = false
	await get_tree().create_timer(0.1).timeout
	global.in_dialogue = false
	global.in_options = false
	await get_tree().create_timer(1.5).timeout
	var frame_instance: Line2D = bubble_frames[tag]
	var background_instance: ColorRect = bubble_backgrounds[tag]
	var label_instance: RichTextLabel = bubble_labels[tag]
	var tween: Tween = bubble_tweens[tag]
	bubble_backgrounds.erase(tag)
	bubble_frames.erase(tag)
	bubble_labels.erase(tag)
	bubble_poses.erase(tag)
	bubble_sizes.erase(tag)
	bubble_options.erase(tag)
	bubble_option_select.erase(tag)
	bubble_gone.erase(tag)
	bubble_tweens.erase(tag)
	frame_instance.queue_free()
	background_instance.queue_free()
	label_instance.queue_free()
	tween.kill()

func center_label(tag: String) -> void:
	var label_instance: RichTextLabel = bubble_labels[tag]
	label_instance.global_position = bubble_poses[tag] - Vector2(label_instance.size.x * label_instance.scale.x / 2, label_instance.size.y * label_instance.scale.y / 2)
	if bubble_options[tag] != {}:
		label_instance.global_position.y += 6

func center_background(tag: String) -> void:
	var background_instance: ColorRect = bubble_backgrounds[tag]
	background_instance.global_position = bubble_poses[tag] - Vector2(background_instance.size.x * background_instance.scale.x / 2, background_instance.size.y * background_instance.scale.y / 2)
	if bubble_options[tag] != {}:
		background_instance.global_position.y += 6
