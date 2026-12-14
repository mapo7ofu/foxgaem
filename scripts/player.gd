extends CharacterBody2D

@onready var squasher: AnimationPlayer = $squasher
@onready var tailor: AnimationPlayer = $tailor
@onready var body: AnimatedSprite2D = $shake_container/squash_container/body
@onready var tail: SubViewportContainer = $shake_container/squash_container/tail
@onready var walk_trail: GPUParticles2D = $particles/walk_trail
@onready var sprint_trail: GPUParticles2D = $particles/sprint_trail
@onready var sneezer: GPUParticles2D = $particles/sneezer
@onready var dash_dust: GPUParticles2D = $particles/dash_dust
@onready var boomer: Sprite2D = %boomer
@onready var dascher: AnimationPlayer = %dascher
@onready var dash_burst: GPUParticles2D = %dash_burst
@onready var pouncer: AnimationPlayer = $pouncer
@onready var dirt_burst: GPUParticles2D = $particles/dirt_burst
@onready var dirt_trail: GPUParticles2D = $particles/dirt_trail
@onready var digcast: RayCast2D = $raycasts/digcast
@onready var collider: CollisionShape2D = $collider
@onready var dig_limiter: Timer = $dig_limiter
@onready var dig_area: Area2D = $dig_area
@onready var dig_collider: CollisionShape2D = $dig_collider
@onready var interactor_collider: CollisionShape2D = $interactor/interactor_collider
@onready var interactor_timer: Timer = $interactor_timer
@onready var claw_slash: AnimatedSprite2D = $claw_slash
@onready var snow_burst: GPUParticles2D = $particles/snow_burst
@onready var shake_container: Node2D = $shake_container
@onready var claw_hurtbox: Area2D = $claw_hurtbox
@onready var hurtbox_collider: CollisionShape2D = $claw_hurtbox/hurtbox_collider
@onready var dash_hurtbox_collider: CollisionShape2D = $dash_hurtbox/dash_hurtbox_collider
@onready var pounce_hurtbox_collider: CollisionShape2D = $pounce_hurtbox/pounce_hurtbox_collider
@onready var hitbox: Area2D = $hitbox
@onready var hitbox_collider: CollisionShape2D = $hitbox/hitbox_collider
@onready var testlabel: RichTextLabel = $testlabel
@onready var hit_sprite: Sprite2D = $shake_container/squash_container/hit_sprite
@onready var sparkburst: GPUParticles2D = $particles/sparkburst
@onready var boulder_shatter: GPUParticles2D = $particles/boulder_shatter
@onready var charger: AnimationPlayer = $charger

@export var tail_y_offset: float = 0.0

const WALKSPEED = 70.0
const SPRINTSPEED = 100.0
const UNDERGROUNDSPEED = 120.0
var ACCEL = 1000.0
var DECEL = 1000.0

var stride_frame: int = 1
var stride_timer: float = 0.0
var stride_interval: float = 1.0
var stride_to_speed_ratio = 12.0

var sneeze_timer: float = 0.0
var sneeze_interval: float = 4.0
var sneeze_chance: int = 4

var movement_input_present: bool = false
var bob_overstep: bool = false

var moved_after_dash: bool = true
var after_dash_period: bool = false

var pounce_in_dash: bool = false

var diagonal_input_coyote_timer: float = 0.0
var diagonal_input_coyote_time: float = 0.04

var max_dig_time: float = 1.6
var dig_overtime: bool = false

var interactor_offset_vector: Vector2 = Vector2(24.0, 24.0)

var interactor_duration: float = 0.04

var waiting_for_action: bool = false

var shake_timer: float = 0.0
var shake_magnitude: float = 0.0

var snowpile_exit_chance: int = 3

var action_including_left_and_right: bool = false

var pounce_hurtbox_timer: float = 0.0

var invincible: bool = false
var override_invincibility: bool = false
var is_hit: bool = false

var charge_timer: float = 0.0

func acquire_claw() -> void:
	charge('claw')

func acquire_dash() -> void:
	charge('dash')

func charge(skill: String) -> void:
	var charge_time: float = 3.4
	charge_timer = charge_time
	var charge_speed: float = 0.6
	while charge_timer > 0.0:
		charger.play('charge', -1, charge_speed)
		Sound.get_node('dash').pitch_scale = randf_range(min(0.8 * charge_speed * 0.8, 2.0), min(1.2 * charge_speed * 0.8, 2.4))
		Sound.get_node('dash').playing = true
		await charger.animation_finished
		charge_speed *= 1.2
	charger.play('big_charge')
	Sound.get_node('bells').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('bells').playing = true
	Transition.acquire_skill(skill)
	waiting_for_action = true
	while waiting_for_action:
		await wait(0.04)
	Transition.remove_skiller()
	await wait(2.0)
	if skill == 'claw': global.claw_unlocked = true
	elif skill == 'dash': global.dash_unlocked = true
	elif skill == 'pounce': global.pounce_unlocked = true
	global.skill_appear.emit(skill)
	set_player_freeze(false)
	global.block_player_abilities = false

func _ready() -> void:
	global.set_player_freeze.connect(set_player_freeze)
	global.move_to_nest.connect(move_to_nest)
	global.respawn.connect(respawn)
	global.boulder_shatter_at.connect(boulder_shatter_at)
	global.acquire_claw.connect(acquire_claw)
	global.acquire_dash.connect(acquire_dash)
	basic_config()
	
	if global.is_player_destination:
		global.is_player_destination = false
		global_position = global.player_destination_pos
		body.flip_h = global.player_destination_flip
		if body.flip_h:
			tail.position.x = -153.0
			global.tail_target_target_position = Vector2(20, 8)
		else:
			tail.position.x = -167.0
			global.tail_target_target_position = Vector2(-20, 8)
		Transition.screen_open()
		set_player_freeze(false)
		global.block_player_abilities = false
	else:
		if global.is_respawn:
			global.player_in_death_anim = false
			tail.position.x = -167.0
			global.tail_target_target_position = Vector2(-20, 8)
			body.play('rest')
			tail.visible = false
			await wait(2.4)
			global.is_respawn = true
			set_player_freeze(true)
			global.block_player_abilities = true
			Sound.get_node('birds').playing = true
			nest_endstuff(true, true, false)
		else: 
			global.is_respawn = true
			set_player_freeze(true)
			global.block_player_abilities = true
			nest_endstuff(true, false, true)

func boulder_shatter_at(pos: Vector2):
	var new_shatterer: GPUParticles2D = boulder_shatter.duplicate(0)
	add_child(new_shatterer)
	new_shatterer.global_position = pos
	new_shatterer.emitting = true
	new_shatterer.finished.connect(queueSomethingFree.bind(new_shatterer))

func respawn() -> void:
	get_tree().change_scene_to_file(global.screen_to_path[global.latest_respawn_screen])
	global.screen = global.latest_respawn_screen

func nest_stuff() -> void:
	await move_to(global.nest_pos, 'none')
	await wait(0.8)
	Transition.nest_transition_close()
	await wait(1.4)
	if global.finalnest:
		nest_endstuff(false, false, false, true)
	else:
		nest_endstuff(false, false, false, false)

func nest_endstuff(skip_wait: bool = false, already_open: bool = false, skip_sound: bool = false, is_final_nest: bool = false) -> void:
	var flipper: bool = body.flip_h
	if !already_open:
		bob()
		body.flip_h = false
		body.play('rest')
		if !skip_sound:
			Sound.get_node('rest').pitch_scale = randf_range(0.8, 1.2)
			Sound.get_node('rest').playing = true
		tail.visible = false
		if is_final_nest: return
		#until anim finished
		if skip_wait: await wait(1.0)
		if !skip_wait:
			await wait(1.6)
		global.restore_health.emit()
		if !skip_wait:
			await wait(2.0)
		Transition.nest_transition_open()
		await wait(1.4)
	waiting_for_action = true
	while waiting_for_action:
		await wait(0.01)
	body.flip_h = flipper
	bob()
	body.play('loaf')
	Sound.get_node('rest').playing = true
	tail.visible = true
	await wait(1.0)
	Transition.nest_transition_fully_open()
	global.block_player_abilities = false
	set_player_freeze(false)

func move_to(pos: Vector2, specific_flip: Variant = 'none') -> void:
	var original_offset: Vector2 = pos - self.global_position
	var offset_vec: float 
	var offset_dir: float
	#for x
	offset_vec = pos.x - self.global_position.x 	
	while true:
		offset_vec = pos.x - self.global_position.x
		offset_dir = offset_vec / abs(offset_vec)
		if original_offset.x * offset_vec < 0.0: break
		global.player_dir = Vector2(1.0 * offset_dir, 0.0)
		await wait(0.01)
	
	if specific_flip is bool:
		if specific_flip == false:
			body.flip_h = false
			tail.position.x = -167.0
			walk_trail.position = Vector2(-8.0, 8.0)
			sprint_trail.position = Vector2(-8.0, 8.0)
			sneezer.position = Vector2(8.0, 4.0)
			global.tail_target_target_position = Vector2(-20, 8)
		elif specific_flip == true:
			body.flip_h = true
			tail.position.x = -153.0
			walk_trail.position = Vector2(8.0, 8.0)
			sprint_trail.position = Vector2(8.0, 8.0)
			sneezer.position = Vector2(-8.0, 4.0)
			global.tail_target_target_position = Vector2(20, 8)
	global_position.x = pos.x
	#for y
	offset_vec = pos.y - self.global_position.y
	while true:
		offset_vec = pos.y - self.global_position.y
		offset_dir = offset_vec / abs(offset_vec)
		if original_offset.y * offset_vec < 0.0: break
		global.player_dir = Vector2(0.0, 1.0 * offset_dir)
		await wait(0.01)
	global_position.y = pos.y
	global.player_dir = Vector2.ZERO

func snowburst() -> void:
	var new_snow_burst: GPUParticles2D = snow_burst.duplicate(0)
	add_child(new_snow_burst)
	new_snow_burst.emitting = true
	new_snow_burst.finished.connect(queueSomethingFree.bind(new_snow_burst))

func snowpile_stuff() -> void:
	global.player_snowy = true
	await move_to(global.nest_pos, false)
	await wait(0.8)
	pouncer.play('snow_pounce')
	await pouncer.animation_finished
	global.player_in_snow = true
	global.into_snow.emit()
	snowburst()
	Sound.get_node('snow').playing = true
	if global.pounce_unlocked:
		snowpile_endstuff()
	else:
		await wait(1.6)
		Sound.get_node('bells').pitch_scale = randf_range(0.8, 1.2)
		Sound.get_node('bells').playing = true
		Transition.acquire_skill('pounce')
		waiting_for_action = true
		while waiting_for_action:
			await wait(0.04)
		Transition.remove_skiller()
		await wait(2.0)
		global.pounce_unlocked = true
		global.skill_appear.emit('pounce')
		global.acquire_pounce.emit()
		await wait(1.0)
		snowpile_endstuff()

func snowpile_endstuff() -> void:
	var iteration: int = 0
	while true:
		await wait(0.2)
		iteration += 1
		waiting_for_action = true
		action_including_left_and_right = true
		while waiting_for_action:
			await wait(0.01)
		var random_num: int = randi_range(0, snowpile_exit_chance)
		if random_num == snowpile_exit_chance && iteration > 2: break
		else:
			shake(2.0, 0.04)
	pouncer.play("unsnow_pounce")
	Sound.get_node('snow').playing = true
	global.player_in_snow = false
	snowburst()
	await pouncer.animation_finished
	global.player_snowy = false
	set_player_freeze(false)
	global.block_player_abilities = false

func shake(mag: float, t: float) -> void:
	shake_timer = t
	shake_magnitude = mag

func move_to_nest():
	if global.is_snowpile:
		snowpile_stuff()
	else:
		nest_stuff()

func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func set_player_freeze(state: bool) -> void:
	if !state && global.player_in_death_anim: return
	global.freeze_input = state
	if state:
		global.player_dir = Vector2.ZERO
		global.player_sprinting = false
	else:
		pass

func basic_config() -> void:
	tailor.play('hover')

func direction_config() -> void:
	global.player_input = Vector2(Input.get_axis('left', 'right'), Input.get_axis('up', 'down'))
	if global.constant_movement or global.player_underground: global.player_dir = global.player_constant_dir
	elif !global.freeze_input: global.player_dir = global.player_input
	if Input.is_action_pressed('sprint') && !global.freeze_input: global.player_sprinting = true
	else: global.player_sprinting = false
	
	interactor_collider.position = interactor_offset_vector * global.player_constant_dir.normalized()

func apply_velocity(delta: float) -> void:
	var speed: int
	if global.player_underground: speed = UNDERGROUNDSPEED
	elif global.player_sprinting: speed = SPRINTSPEED
	else: speed = WALKSPEED
	var vec: Vector2 = global.player_dir * speed - velocity
	if global.player_dir.x == 0:
		if !global.constant_movement && !global.remove_decel:
			if velocity.x > 0:
				velocity.x = max(0.0, velocity.x - DECEL * delta)
			elif velocity.x < 0:
				velocity.x = min(0.0, velocity.x + DECEL * delta)
	elif global.player_dir.x == 1:
		velocity.x = min(speed, velocity.x + ACCEL * delta)
	else:
		velocity.x = max(-speed, velocity.x - ACCEL * delta)
	if global.player_dir.y == 0:
		if !global.constant_movement && !global.remove_decel:
			if velocity.y > 0:
				velocity.y = max(0.0, velocity.y - DECEL * delta)
			elif velocity.y < 0:
				velocity.y = min(0.0, velocity.y + DECEL * delta)
	elif global.player_dir.y == 1:
		velocity.y = min(speed, velocity.y + ACCEL * delta)
	else:
		velocity.y = max(-speed, velocity.y - ACCEL * delta)

func take_a_stride(overstep: bool = false) -> void:
	if global.player_in_dash or global.player_in_pounce or global.player_in_claw or squasher.current_animation == 'stretchieryetstretchier': return
	global.leave_print.emit()
	if squasher.current_animation != 'dash': squasher.stop(); squasher.play('bob')
	if !overstep:
		if stride_frame == 1: stride_frame = 2
		elif stride_frame == 2: stride_frame = 1
		body.play('stride' + str(stride_frame))
	else:
		body.play('loaf')
	Sound.get_node('grass').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('grass').playing = true

func cooldown_timers(delta: float) -> void:
	if !global.player_in_claw: global.claw_cooldown_timer = max(0.0, global.claw_cooldown_timer - delta)
	if !global.player_in_dash: global.dash_cooldown_timer = max(0.0, global.dash_cooldown_timer - delta)
	if !global.player_in_pounce && !global.player_underground: global.pounce_cooldown_timer = max(0.0, global.pounce_cooldown_timer - delta)

func timers(delta: float) -> void:
	if !global.player_underground:
		stride_timer += delta
		if stride_timer >= stride_interval && (global.player_vel.length() > 0 or bob_overstep) && !(after_dash_period && global.player_dir.length() == 0):
			stride_timer = 0.0
			if (bob_overstep && global.player_input.length() == 0 && !global.freeze_input):
				take_a_stride(true)
			else:
				take_a_stride(false)
			bob_overstep = false
	
	if global.player_vel.length() == 0:
		sneeze_timer += delta
		if sneeze_timer >= sneeze_interval:
			sneeze_timer = 0
			if sneeze_chance == randi_range(1, sneeze_chance):
				bob()
				sneezer.restart()
	else:
		sneeze_timer = 0
	
	cooldown_timers(delta)
	
	if pounce_hurtbox_timer > 0.0:
		pounce_hurtbox_timer = max(0.0, pounce_hurtbox_timer - delta)
		if pounce_hurtbox_timer == 0.0:
			pounce_hurtbox_collider.disabled = true
	
	if global.dash_time > 0.0:
		global.dash_time = max(0.0, global.dash_time - delta)
	global.dash_ratio = (0.17 - global.dash_time) / 0.17

func animations() -> void:
	if global.player_in_dash: body.play('dash')
	if global.player_dir.x > 0:
		body.flip_h = false
		hit_sprite.flip_h = false
		tail.position.x = -167.0
		walk_trail.position = Vector2(-8.0, 8.0)
		sprint_trail.position = Vector2(-8.0, 8.0)
		sneezer.position = Vector2(8.0, 4.0)
		global.tail_target_target_position = Vector2(-20, 8)
	elif global.player_dir.x < 0:
		body.flip_h = true
		hit_sprite.flip_h = true
		tail.position.x = -153.0
		walk_trail.position = Vector2(8.0, 8.0)
		sprint_trail.position = Vector2(8.0, 8.0)
		sneezer.position = Vector2(-8.0, 4.0)
		global.tail_target_target_position = Vector2(20, 8)
	global.tail_target_target_position.y = 8.0 + tail_y_offset
	global.tail_target_position = global.tail_target_position.lerp(global.tail_target_target_position, 0.3)
	if global.player_in_snow: sneezer.global_position.y = body.global_position.y + 8.0

func misc_config(delta: float):
	global.player_vel = velocity
	if global.player_dir.length() > 0:
		if global.player_sprinting: sprint_trail.emitting = true; walk_trail.emitting = false
		else: sprint_trail.emitting = false; walk_trail.emitting = true
		if global.player_sprinting: stride_interval = stride_to_speed_ratio / SPRINTSPEED
		else: stride_interval = stride_to_speed_ratio / WALKSPEED
		bob_overstep = true
	else:
		walk_trail.emitting = false
		sprint_trail.emitting = false
	
	if global.player_underground: walk_trail.emitting = false; sprint_trail.emitting = false
	
	if global.player_dir.length() == 0:
		global.player_facing = Vector2(-(int(body.flip_h) * 2 - 1), 0)
	else:
		global.player_facing = global.player_dir
	
	if global.player_input != Vector2.ZERO:
		if global.player_constant_dir.length() > 1.0:
			if global.player_input.length() <= 1.0:
				if diagonal_input_coyote_timer == 0.0:
					diagonal_input_coyote_timer = diagonal_input_coyote_time
				else:
					diagonal_input_coyote_timer = max(0.0, diagonal_input_coyote_timer - delta)
				if diagonal_input_coyote_timer == 0.0:
					global.player_constant_dir = global.player_input
			else:
				diagonal_input_coyote_timer = 0.0
				global.player_constant_dir = global.player_input
		else:
			global.player_constant_dir = global.player_input
	
	if Input.is_action_pressed('up') or Input.is_action_pressed('down') or Input.is_action_pressed('left') or Input.is_action_pressed('right') or Input.is_action_pressed('X') or Input.is_action_pressed('pounce') or Input.is_action_pressed('C') or Input.is_action_pressed('action'): moved_after_dash = true
	
	if global.player_underground: dirt_trail.emitting = true
	else: dirt_trail.emitting = false
	
	if global.player_underground:
		digcast.target_position = global.player_vel.normalized() * 16.0
		if digcast.is_colliding():
			unpounce()
	else:
		digcast.target_position = Vector2.ZERO
	if dig_overtime: unpounce()
	
	if Input.is_action_just_pressed('action') && !global.player_underground && !global.player_in_pounce && !global.freeze_input && !global.in_dialogue:
		interactor_collider.disabled = false
		if !interactor_timer.is_stopped(): interactor_timer.stop()
		interactor_timer.start(interactor_duration)
	
	if (Input.is_action_just_pressed('action') && !action_including_left_and_right) || ((Input.is_action_just_pressed('action') || Input.is_action_just_pressed('left') || Input.is_action_just_pressed('right')) && action_including_left_and_right):
		waiting_for_action = false
		action_including_left_and_right = false
	
	if shake_timer > 0.0:
		shake_timer = max(0.0, shake_timer - delta)
		shake_container.position.x = randi_range(-shake_magnitude, shake_magnitude)
	else:
		shake_container.position.x = 0.0
	
	if global.player_underground || global.player_in_dash || global.player_in_pounce:
		invincible = true
	else:
		invincible = false
	if invincible || override_invincibility || global.player_snowy: hitbox_collider.disabled = true
	else: hitbox_collider.disabled = false
	
	if is_hit: hit_sprite.visible = true; body.visible = false
	else:
		hit_sprite.visible = false
		if !global.player_underground:
			body.visible = true
	global.player_flip = body.flip_h
	
	if charge_timer > 0.0:
		charge_timer = max(charge_timer - delta, 0.0)

func check_for_input() -> void:
	var clawing: bool = false
	var dashing: bool = false
	var pouncing: bool = false
	if Input.is_action_just_pressed('X'):
		dashing = true
	if Input.is_action_just_pressed('C'):
		clawing = true
	if Input.is_action_just_pressed('pounce'):
		pouncing = true
	
	if pouncing:
		if global.player_underground: unpounce()
		else: pounce()
	elif dashing: dash()
	elif clawing: claw()

func daschboom() -> void:
	boomer.global_position = global_position
	boomer.flip_h = body.flip_h
	dascher.stop(); dascher.play("daschboom")

func slash_config(dir: Vector2, pos: Vector2) -> void:
	claw_slash.global_position = pos
	
	var vec_to_degrees: Dictionary = {
		Vector2(0.0, 0.0): 0.0,
		Vector2(1.0, 0.0): 0.0,
		Vector2(1.0, 1.0): 45.0,
		Vector2(0.0, 1.0): 90.0,
		Vector2(0.0, -1.0): -90.0,
		Vector2(-1.0, 0.0): 0.0,
		Vector2(-1.0, -1.0): 45.0,
		Vector2(1.0, -1.0): -45.0,
		Vector2(-1.0, 1.0): -45.0,
		}
	claw_slash.global_rotation_degrees = vec_to_degrees[dir]
	claw_slash.flip_h = body.flip_h
	if dir.x == 0: claw_slash.flip_h = false
	claw_slash.play('claw')
	claw_hurtbox.position = dir.normalized() * Vector2(28.0, 28.0) / 2
	claw_hurtbox.global_rotation_degrees = claw_slash.global_rotation_degrees

func fetch_slash_pos(dir: Vector2) -> Vector2:
	var offset_vec: Vector2 = Vector2(36.0, 32.0)
	
	if dir.y != 0:
		if dir.x == 0:
			if dir.y == 1:
				offset_vec.y += 3.0
			else:
				offset_vec.y += 6.0
	
	var offset_factor: float = 1.0
	if dir.length() > 1.0: offset_factor = 1.14
	var slash_pos: Vector2 = global_position + offset_vec * dir.normalized() * offset_factor
	if dir.y == 0: slash_pos.y -= 4.0
	return slash_pos

func claw() -> void:
	var dir: Vector2 = global.player_constant_dir
	if global.player_in_pounce || global.player_underground || global.player_in_dash || global.player_in_claw || global.claw_cooldown_timer > 0.0 || global.in_options || global.block_player_abilities || !global.claw_unlocked: return
	
	global.claw_dir = dir
	global.leave_trail.emit()
	
	hurtbox_collider.disabled = false
	
	Sound.get_node('dash').pitch_scale = randf_range(1.0, 1.2)
	Sound.get_node('dash').playing = true
	
	var slash_pos: Vector2 = fetch_slash_pos(dir)
	slash_config(dir, slash_pos)
	
	global.claw_cooldown_timer = global.CLAWCOOLDOWN
	
	global.player_in_claw = true
	set_player_freeze(true)
	
	squasher.stop(); squasher.play('stretchieryetstretchier')
	dash_dust.emitting = true
	
	var vel: Vector2 = global.player_constant_dir.normalized()
	if (vel.x != 0.0 && vel.x != 1.0 && vel.x != -1.0) or (vel.y != 0.0 && vel.y != 1.0 && vel.y != -1.0): vel *= 1.16
	if dir == Vector2.ZERO:
		velocity = vel * 260.0
		for i in range(4):
			await wait(0.01)
			velocity *= 0.84
	else:
		velocity = vel * 340.0
		for i in range(4):
			await wait(0.01)
	
			velocity *= 0.88
	hurtbox_collider.disabled = true
	
	set_player_freeze(false)
	global.player_in_claw = false
	dash_dust.emitting = false
	
	after_dash_period = true
	await wait(0.16)
	after_dash_period = false

func dash() -> void:
	if global.player_in_dash or global.player_in_pounce or global.player_underground or global.player_in_claw || global.dash_cooldown_timer > 0.0 || global.in_options || global.block_player_abilities || !global.dash_unlocked: return
	
	global.dash_dir = global.player_constant_dir
	global.dash_cooldown_timer = global.DASHCOOLDOWN
	global.dashstart.emit()
	
	dash_hurtbox_collider.disabled = false
	
	set_player_freeze(true)
	global.player_in_dash = true
	var vel: Vector2 = global.player_constant_dir.normalized()
	if (vel.x != 0.0 && vel.x != 1.0 && vel.x != -1.0) or (vel.y != 0.0 && vel.y != 1.0 && vel.y != -1.0): vel *= 1.16
	velocity = vel * 600.0
	body.play('dash')
	squasher.stop(); squasher.play('dash')
	Sound.get_node('dash').pitch_scale = randf_range(0.8, 1.0)
	Sound.get_node('dash').playing = true
	
	var new_burst: GPUParticles2D = dash_burst.duplicate(0)
	add_child(new_burst)
	new_burst.emitting = true
	new_burst.finished.connect(queueSomethingFree.bind(new_burst))
	
	daschboom()
	dash_dust.emitting = true
	
	global.dash_time = 0.17
	global.dash_ratio = 0.0
	
	for i in range(8):
		await wait(0.01)
		velocity *= 0.9
	
	pounce_in_dash = false
	await wait(0.08)
	
	dash_hurtbox_collider.disabled = true
	if pounce_in_dash: return
	
	set_player_freeze(false)
	global.player_in_dash = false
	moved_after_dash = false
	get_tree().create_timer(0.2).timeout.connect(backToLoaf)
	
	dash_dust.emitting = false
	
	after_dash_period = true
	await wait(0.14)
	after_dash_period = false

func queueSomethingFree(something: Variant):
	something.queue_free()

func backToLoaf() -> void:
	if global.player_in_pounce: return
	if !moved_after_dash:
		body.play('loaf')
		squasher.play('bob')

func pounce() -> void:
	var dir: Vector2 = global.player_constant_dir
	var input_dir: Vector2 = global.player_input
	if global.player_in_pounce or global.player_underground or global.player_in_claw || global.pounce_cooldown_timer > 0 || global.in_options || global.block_player_abilities || !global.pounce_unlocked: return
	
	global.pounce_cooldown_timer = global.POUNCECOOLDOWN
	
	pounce_in_dash = true
	global.player_in_dash = false
	dash_dust.emitting = false
	
	global.another_hole.emit()
	set_player_freeze(true)
	global.player_in_pounce = true
	pouncer.play("pounce")
	await wait(0.11)
	
	Sound.get_node('rest').pitch_scale = randf_range(1.2, 1.6)
	Sound.get_node('rest').playing = true
	
	var new_burst: GPUParticles2D = dash_burst.duplicate(0)
	add_child(new_burst)
	new_burst.emitting = true
	new_burst.finished.connect(queueSomethingFree.bind(new_burst))
	
	velocity = input_dir * 40.0
	global.remove_decel = true
	await pouncer.animation_finished
	
	dash_hurtbox_collider.disabled = false
	pounce_hurtbox_collider.disabled = false
	pounce_hurtbox_timer = 0.1
	
	Sound.get_node('hurt').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('hurt').playing = true
	Sound.get_node('dig').playing = true
	
	var new_dirt_burst: GPUParticles2D = dirt_burst.duplicate(0)
	add_child(new_dirt_burst)
	new_dirt_burst.emitting = true
	new_dirt_burst.finished.connect(queueSomethingFree.bind(new_dirt_burst))
	global.player_in_pounce = false
	global.player_underground = true
	global.remove_decel = false
	ACCEL = 300.0
	DECEL = 80.0
	global.create_dirt_hole.emit(true)
	collider.disabled = true
	dig_collider.disabled = false
	set_collision_layer_value(7, false)
	set_collision_mask_value(1, false)
	set_collision_mask_value(2, true)
	
	var vel: Vector2 = global.player_constant_dir.normalized()
	if (vel.x != 0.0 && vel.x != 1.0 && vel.x != -1.0) or (vel.y != 0.0 && vel.y != 1.0 && vel.y != -1.0): vel *= 1.16
	velocity = vel * UNDERGROUNDSPEED
	
	dig_limiter.start(max_dig_time)

func bob() -> void:
	if !squasher.current_animation == 'stretchieryetstretchier' && !global.player_in_snow:
		squasher.stop(); squasher.play('bob')

func unpounce() -> void:
	if dig_area.get_overlapping_bodies(): return
	dig_overtime = false
	if !dig_limiter.is_stopped(): dig_limiter.stop()
	var dir: Vector2 = global.player_input
	global.player_underground = false
	set_player_freeze(true)
	
	dash_hurtbox_collider.disabled = true
	pounce_hurtbox_collider.disabled = false
	pounce_hurtbox_timer = 0.1
	
	Sound.get_node('hurt').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('hurt').playing = true
	Sound.get_node('dig').playing = false
	
	pouncer.play('unpounce')
	global.player_in_pounce = true
	velocity = dir * 40.0
	global.remove_decel = true
	collider.disabled = false
	dig_collider.disabled = true
	set_collision_layer_value(7, true)
	set_collision_mask_value(1, true)
	set_collision_mask_value(2, false)
	
	global.create_dirt_hole.emit(true)
	var new_dirt_burst: GPUParticles2D = dirt_burst.duplicate(0)
	add_child(new_dirt_burst)
	new_dirt_burst.emitting = true
	new_dirt_burst.finished.connect(queueSomethingFree.bind(new_dirt_burst))
	
	await pouncer.animation_finished
	
	Sound.get_node('rest').pitch_scale = randf_range(1.2, 1.6)
	Sound.get_node('rest').playing = true
	
	global.player_in_pounce = false
	global.remove_decel = false
	ACCEL = 1000.0
	DECEL = 1000.0
	
	var new_burst: GPUParticles2D = dash_burst.duplicate(0)
	add_child(new_burst)
	new_burst.emitting = true
	new_burst.finished.connect(queueSomethingFree.bind(new_burst))
	
	set_player_freeze(false)

func _physics_process(delta: float) -> void:
	check_for_input()
	direction_config()
	apply_velocity(delta)
	timers(delta)
	animations()
	
	misc_config(delta)
	move_and_slide()
	
	#testlabel.text = str(invincible)

func _on_dig_limiter_timeout() -> void:
	if dig_area.get_overlapping_bodies():
		dig_overtime = true
	unpounce()

func _on_interactor_timer_timeout() -> void:
	interactor_collider.disabled = true

func hit(area: Area2D) -> void:
	var offset_to_hurtbox: Vector2 = area.global_position - self.global_position
	var direction_to_hurtbox: Vector2 = offset_to_hurtbox.normalized()
	
	var new_burst: GPUParticles2D = sparkburst.duplicate(0)
	add_child(new_burst)
	new_burst.emitting = true
	new_burst.finished.connect(queueSomethingFree.bind(new_burst))
	
	is_hit = true
	override_invincibility = true
	global.freeze_frame(0.02)
	global.camera_shake.emit(2.0, 0.1)
	set_player_freeze(true)
	if global.player_health > 1:
		Sound.get_node('hurt').pitch_scale = randf_range(0.8, 1.2)
		Sound.get_node('hurt').playing = true
		global.remove_health.emit()
		self.velocity = -direction_to_hurtbox * 300.0
		await wait(0.05)
		is_hit = false
		await wait(0.1)
		set_player_freeze(false)
		override_invincibility = false
	else:
		Sound.get_node('hit').pitch_scale = randf_range(0.8, 1.2)
		Sound.get_node('hit').playing = true
		Sound.get_node('birds').playing = false
		global.player_in_death_anim = true
		global.block_player_abilities = true
		global.remove_health.emit()
		tail.visible = false
		die()

func die() -> void:
	global.die.emit()
	Transition.deathscreen()

func _on_hitbox_area_entered(area: Area2D) -> void:
	hit(area)
