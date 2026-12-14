extends CharacterBody2D

@export var enemy_name: String
@export var disabled: bool = false

@onready var treespirit_sprite: AnimatedSprite2D = $squash_container/treespirit_sprite
@onready var ranger_sprite: AnimatedSprite2D = $squash_container/ranger_sprite
@onready var player: CharacterBody2D = %playerstuff.get_node('player')
@onready var alert_mark: Sprite2D = $alert_mark
@onready var alerter: AnimationPlayer = $alerter
@onready var squasher: AnimationPlayer = $squasher
@onready var navigator: NavigationAgent2D = $navigator
@onready var wallcast: RayCast2D = $wallcast
@onready var testlabel: RichTextLabel = $testlabel
@onready var dustburst: GPUParticles2D = $dustburst
@onready var squash_container: Node2D = $squash_container
@onready var attack_area: Line2D = $attack_area
@onready var hitbox: Area2D = $hitbox
@onready var treespirit_hit: Sprite2D = $squash_container/treespirit_hit
@onready var sparkburst: GPUParticles2D = $sparkburst
@onready var ranger_hit: Sprite2D = $squash_container/ranger_hit
@onready var dusttrail: GPUParticles2D = $dusttrail
@onready var chargecast: RayCast2D = $chargecast
@onready var charge_hb_collider: CollisionShape2D = $charge_hurtbox/charge_hb_collider
@onready var collider: CollisionShape2D = $collider
@onready var treespirit_hb_collider: CollisionShape2D = $treespirit_hurtbox/treespirit_hb_collider

@onready var name_to_health: Dictionary = {
	'treespirit': 6,
	'ranger': 12,
	}

@onready var health: int = name_to_health[enemy_name]

var DECEL = 32.0
var remove_decel: bool = false
var charge_decel: bool = false

#values in relation to player

var vec_to_player: Vector2
var direction_to_player: Vector2
var facement_to_player: int
var distance_to_player: float

# alertmark

var alertmark_timer: float = 0.0

var player_within_guaranteed_attack_distance: bool = false
var player_within_max_closeness: bool = false
var player_in_vision: bool = false
var player_within_pursue_distance: bool = false
var player_within_attack_distance: bool = true
var pursuing: bool = false
var aware: bool = false
var object_in_the_way: bool = false
var player_receptable: bool = false
var overlapping_hurtbox: bool = false
var is_hit: bool = false
var invincible: bool = false
var in_knockback: bool = false

#timerstuff

var path_timer: float = 0.0
var path_interval: float = 0.2

var in_anim: bool = false
var dashdistance: float

#treespirit only

var hop_timer: float = 0.0
var hop_interval: float = 0.5
var hop_speed: float = 100.0
var hop_direction: Vector2
var treespirit_vision_distance: float = 80.0
var treespirit_follow_distance: float = 160.0
var treespirit_attack_distance: float = 50.0
var bash_width: float = 32.0
var bash_range: float = 36.0
var in_bash: bool = false
var bash_vel: float = 200.0
var bash_decel: float = 4.0
var alerted_again: bool = false

#ranger only

var ranger_vision_distance: float = 100.0
var ranger_follow_distance: float = 200.0
var ranger_attack_distance: float = 80.0
var ranger_charge_distance: float = 60.0
var ranger_little_charge_distance: float = 60.0
var ranger_guaranteed_attack_distance: float = 60.0
var ranger_max_closeness: float = 50.0
var ranger_walkspeed: float = 80.0

var player_within_charge_distance: bool = false
var player_within_little_charge_distance: bool = false

var stride_timer: float = 0.0
var stride_interval: float = 0.2
var stride_step: int = 1
var prep_timer: float = 0.0

var in_prep: bool = false
var in_prep_walk: bool = false
var in_charge: bool = false
var charge_speed: float = 120.0
var charge_time: float = 3.0
var charge_timer: float = 0.0
var prep_chance_timer: float = 0.0
var prep_chance_interval: float = 1.0
var prep_chance: int = 3

func burst(is_hop: bool, num: int = 1, type: String = 'dust') -> void:
	if type == 'dust':
		var new_burst: GPUParticles2D = dustburst.duplicate(0)
		add_child(new_burst)
		new_burst.global_position = squash_container.global_position + Vector2(0.0, 8.0)
		if is_hop: new_burst.global_position.x += 10.0 * vec_to_player.x / abs(vec_to_player.x) * -1
		if enemy_name == 'ranger': new_burst.global_position.x += 10.0 * -facement_to_player
		new_burst.amount = num
		new_burst.emitting = true
		new_burst.finished.connect(queue_something_free.bind(new_burst))
	elif type == 'spark':
		var new_burst: GPUParticles2D = sparkburst.duplicate(0)
		add_child(new_burst)
		new_burst.amount = num
		new_burst.emitting = true
		new_burst.finished.connect(queue_something_free.bind(new_burst))

func _ready() -> void:
	global.dashstart.connect(dashstart)
	global.die.connect(die)

func die() -> void:
	self.queue_free()

func dashstart() -> void:
	dashdistance = distance_to_player
	#testlabel.text = str(dashdistance)

func queue_something_free(instance: Variant):
	instance.queue_free()

func set_sprite_visibility() -> void:
	if enemy_name == 'treespirit':
		treespirit_sprite.visible = true
		ranger_sprite.visible = false
	elif enemy_name == 'ranger':
		ranger_sprite.visible = true
		treespirit_sprite.visible = false

func display_config() -> void:
	set_sprite_visibility()
	check_for_hit()
	update_sprite_anim()

func update_sprite_anim() -> void:
	if enemy_name == 'ranger':
		if !in_knockback && !is_hit:
			if self.velocity.length() == 0.0 && !in_prep && !in_charge:
				if ranger_sprite.animation != 'idle':
					squasher.stop(); squasher.play('bob')
				ranger_sprite.play('idle')
				dusttrail.emitting = false
			else:
				dusttrail.emitting = true
	elif enemy_name == 'treespirit':
		if pursuing:
			if treespirit_sprite.animation != 'awake':
				treespirit_sprite.play('awake')

func check_for_hit():
	if enemy_name == 'ranger':
		if is_hit: ranger_hit.visible = true; ranger_sprite.visible = false
		else: ranger_hit.visible = false; ranger_sprite.visible = true
	elif enemy_name == 'treespirit':
		if is_hit: treespirit_hit.visible = true; treespirit_sprite.visible = false
		else: treespirit_hit.visible = false; treespirit_sprite.visible = true

func update_vision() -> void:
	wallcast.target_position = vec_to_player
	if wallcast.is_colliding(): object_in_the_way = true
	else: object_in_the_way = false
	
	if !object_in_the_way && !global.player_underground && !global.player_in_snow && !global.in_dialogue && !global.in_options && !global.player_snowy:
		player_receptable = true
	else:
		player_receptable = false
	
	if enemy_name == 'treespirit':
		if distance_to_player <= treespirit_vision_distance && player_receptable:
			player_in_vision = true
		else:
			player_in_vision = false
		
		if distance_to_player <= treespirit_follow_distance && player_receptable:
			player_within_pursue_distance = true
		else:
			player_within_pursue_distance = false
		
		if distance_to_player <= treespirit_attack_distance && player_receptable:
			player_within_attack_distance = true
		else:
			player_within_attack_distance = false
	
	if enemy_name == 'ranger':
		if distance_to_player <= ranger_vision_distance && player_receptable:
			player_in_vision = true
		else:
			player_in_vision = false
		
		if distance_to_player <= ranger_follow_distance && player_receptable:
			player_within_pursue_distance = true
		else:
			player_within_pursue_distance = false
		
		if distance_to_player <= ranger_attack_distance && player_receptable:
			player_within_attack_distance = true
		else:
			player_within_attack_distance = false
		
		if distance_to_player <= ranger_guaranteed_attack_distance && player_receptable:
			player_within_guaranteed_attack_distance = true
		else:
			player_within_guaranteed_attack_distance = true
		
		if distance_to_player <= ranger_max_closeness && player_receptable:
			player_within_max_closeness = true
		else:
			player_within_max_closeness = false
		
		if distance_to_player <= ranger_charge_distance && player_receptable:
			player_within_charge_distance = true
		else:
			player_within_charge_distance = false
		
		if distance_to_player <= ranger_little_charge_distance && player_receptable:
			player_within_little_charge_distance = true
		else:
			player_within_little_charge_distance = false

func update_player_related_values() -> void:
	vec_to_player = player.global_position - self.global_position
	direction_to_player = vec_to_player.normalized()
	distance_to_player = vec_to_player.length()
	if vec_to_player.x > 0.0: facement_to_player = 1
	else: facement_to_player = -1

func position_config() -> void:
	update_player_related_values()
	update_vision()
	if player_in_vision && !aware:
		alert()
	if !player_within_pursue_distance && pursuing:
		unalert()

func show_alert_mark(time: float) -> void:
	alertmark_timer = time
	alerter.stop(); alerter.play("show")

func wait(t: float) -> void:
	if !global.player_in_death_anim:
		await get_tree().create_timer(t).timeout

func unalert() -> void:
	pursuing = false
	aware = false
	if enemy_name == 'ranger':
		pass
	elif enemy_name == 'treespirit':
		await wait(1.0)
		treespirit_sprite.play_backwards('alert')
		alerted_again = false
		await treespirit_sprite.animation_finished
		if !alerted_again:
			treespirit_sprite.play('idle')

func alert() -> void:
	aware = true
	alerted_again = true
	if enemy_name == 'ranger':
		#show_alert_mark(1.6)
		if neg_int_to_bool(-facement_to_player) != ranger_sprite.flip_h:
			set_flip(facement_to_player)
		squasher.stop(); squasher.play('bob')
		await wait(0.4)
		pursuing = true
	elif enemy_name == 'treespirit':
		#show_alert_mark(1.6)
		#await wait(1.0)
		treespirit_sprite.stop()
		treespirit_sprite.play('alert')
		await treespirit_sprite.animation_finished
		treespirit_sprite.play('awake')
		await wait(0.4)
		pursuing = true

func move_toward_player() -> void:
	if in_knockback || player_within_max_closeness: return
	var move_dir = (navigator.get_next_path_position() - self.global_position).normalized()
	velocity = move_dir * ranger_walkspeed
	set_flip(ceil(abs(move_dir.x)) * move_dir.x / abs(move_dir.x))

func prepare_charge() -> void:
	in_prep = true
	dusttrail.emitting = false
	
	if neg_int_to_bool(-facement_to_player) != ranger_sprite.flip_h:
		set_flip(facement_to_player)
		squasher.stop(); squasher.play('bob')
		await wait(0.4)
	
	await wait(randf_range(0.2, 0.4))
	
	var prep_step: int = 1
	
	in_prep_walk = true
	
	var prep_time: float =  randf_range(2.0, 2.4)
	var wait_time: float = 0.5
	prep_timer = prep_time
	while prep_timer > 0.0:
		if prep_step == 1: prep_step = 2
		elif prep_step == 2: prep_step = 1
		ranger_sprite.play('charge' + str(prep_step))
		squasher.stop(); squasher.play('bob')
		burst(false, 1, 'dust')
		await wait(wait_time)
		wait_time *= 0.8
		wait_time = max(0.1, wait_time)
	charge()

func charge() -> void:
	in_charge = true
	remove_decel = true
	in_prep = false
	in_prep_walk = false
	
	set_flip(facement_to_player)
	dusttrail.emitting = true
	charge_hb_collider.disabled = false
	
	var charge_dir: Vector2 = direction_to_player
	velocity = direction_to_player * charge_speed
	chargecast.target_position = charge_dir * 20.0
	
	charge_timer = charge_time
	while true:
		var time_charging: float = charge_time - charge_timer
		if (((charge_timer == 0.0 && !player_within_little_charge_distance) || (!player_within_charge_distance)) && time_charging > 1.0) || chargecast.is_colliding():
			break
		await wait(0.04)
	remove_decel = false
	charge_decel = true
	await wait(1.0)
	charge_decel = false
	in_charge = false
	charge_hb_collider.disabled = true
	dusttrail.emitting = false

func pursue_stuff(delta: float) -> void:
	if !pursuing: return
	if enemy_name == 'ranger':
		if !in_prep && !in_charge:
			if player_within_attack_distance:
				if prep_chance_timer > 0.0:
					prep_chance_timer = max(0.0, prep_chance_timer - delta)
					if prep_chance_timer == 0.0:
						prep_chance_timer = prep_chance_interval
						if randi_range(1, prep_chance) == prep_chance || player_within_guaranteed_attack_distance:
							prepare_charge()
						else:
							move_toward_player()
					else:
						move_toward_player()
				else:
					prep_chance_timer = prep_chance_interval
					move_toward_player()
			else:
				move_toward_player()
	#elif enemy_name == 'treespirit':
	#not necessary ^^^^

func set_flip(dir: int) -> void:
	if dir == 1:
		treespirit_sprite.flip_h = false
		ranger_sprite.flip_h = false
		dusttrail.position = Vector2(-8.0, 12.0)
	elif dir == -1:
		treespirit_sprite.flip_h = true
		ranger_sprite.flip_h = true
		dusttrail.position = Vector2(8.0, 12.0)

func hop(dir: int = 0) -> void:
	if !hop_direction || in_knockback: return
	Sound.get_node('grass').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('grass').playing = true
	squasher.stop(); squasher.play('bob')
	burst(true, 1)
	set_flip(dir)
	velocity = hop_direction * hop_speed

func movement_config(delta: float) -> void:
	pursue_stuff(delta)
	decel()

func decel() -> void:
	if remove_decel: return
	var used_decel = DECEL
	if in_bash: used_decel = bash_decel
	if charge_decel: used_decel = 1.0
	var dir: Vector2 = Vector2(velocity.x / abs(velocity.x), velocity.y / abs(velocity.y))
	if dir.x == 1:
		velocity.x = max(0.0, velocity.x - used_decel)
	elif dir.x == -1:
		velocity.x = min(0.0, velocity.x + used_decel)
	if dir.y == 1:
		velocity.y = max(0.0, velocity.y - used_decel)
	elif dir.y == -1:
		velocity.y = min(0.0, velocity.y + used_decel)

func update_alertmark_timer(delta: float) -> void:
	if alertmark_timer > 0.0:
		alert_mark.visible = true
		alertmark_timer = max(0.0, alertmark_timer - delta)
		if alertmark_timer == 0.0:
			alerter.stop(); alerter.play_backwards('show')
	elif !alerter.is_playing():
		alert_mark.visible = false

func update_hop_timer(delta: float) -> void:
	if !pursuing || enemy_name == 'ranger': return
	if hop_timer > 0.0:
		hop_timer = max(0.0, hop_timer - delta)
		if hop_timer == 0.0:
			hop_timer = hop_interval
			if !in_anim:
				var chance_to_bash: int = 3
				var random_num: int = chance_to_bash
				
				if player_within_attack_distance:
					random_num = randi_range(1, chance_to_bash)
					if random_num == chance_to_bash:
						bash_prep()
					else:
						hop(facement_to_player)
				else:
					hop(facement_to_player)
	else:
		hop_timer = hop_interval

func neg_int_to_bool(integer: int) -> bool:
	return bool((integer + 1) / 2)

func bash_prep() -> void:
	in_anim = true
	if neg_int_to_bool(-facement_to_player) != treespirit_sprite.flip_h:
		set_flip(facement_to_player)
		squasher.stop(); squasher.play('bob')
		await wait(0.6)
	squasher.stop(); squasher.play('bash_prep')
	var dir: Vector2 = direction_to_player
	var opposite_dir: Vector2 = -dir
	var perpendicular_dir_1: Vector2 = direction_to_player.orthogonal()
	var perpendicular_dir_2: Vector2 = -perpendicular_dir_1
	var length: float = 0.0
	for i in range(100):
		length += bash_range / 100.0
		var points: Array = []
		points.append(perpendicular_dir_1 * bash_width / 2.0)
		points.append(perpendicular_dir_2 * bash_width / 2.0)
		points.append(perpendicular_dir_2 * bash_width / 2.0 + dir * length)
		points.append(perpendicular_dir_1 * bash_width / 2.0 + dir * length)
		attack_area.points = points
		await wait(0.01)
	await wait(randf_range(0.2, 0.6))
	squasher.play('bash_bash')
	await wait(0.4)
	attack_area.points = []
	in_bash = true
	velocity = direction_to_player * bash_vel
	burst(true, 4)
	set_flip(facement_to_player)
	Sound.get_node('grass').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('grass').playing = true
	await wait(0.1)
	in_bash = false
	in_anim = false

func timer_config(delta: float) -> void:
	update_alertmark_timer(delta)
	update_hop_timer(delta)
	update_path_timer(delta)
	update_stride_timer(delta)
	update_prep_timer(delta)
	update_charge_timer(delta)

func update_charge_timer(delta: float) -> void:
	if charge_timer > 0.0:
		charge_timer = max(0.0, charge_timer - delta)

func update_prep_timer(delta: float) -> void:
	if prep_timer > 0.0:
		prep_timer = max(0.0, prep_timer - delta)

func update_stride_timer(delta: float) -> void:
	if stride_timer > 0.0:
		if in_charge:
			stride_timer = max(0.0, stride_timer - delta * 1.6)
		else:
			stride_timer = max(0.0, stride_timer - delta)
		if stride_timer == 0.0:
			stride_timer = stride_interval
			take_a_stride()
	else:
		stride_timer = stride_interval

func take_a_stride() -> void:
	if enemy_name == 'ranger':
		if abs(velocity.length()) > 0:
			if !in_knockback && !is_hit:
				Sound.get_node('grass').pitch_scale = randf_range(0.8, 1.2)
				Sound.get_node('grass').playing = true
				if stride_step == 1: stride_step = 2
				elif stride_step == 2: stride_step = 1
				if in_charge:
					ranger_sprite.play('charge' + str(stride_step))
				else:
					ranger_sprite.play('stride' + str(stride_step))
				squasher.stop(); squasher.play('bob')

func update_path_timer(delta: float) -> void:
	if !pursuing: return
	if path_timer > 0.0:
		path_timer = max(0.0, path_timer - delta)
		if path_timer == 0.0:
			path_timer = path_interval
			navigator.target_position = player.global_position
			hop_direction = (navigator.get_next_path_position() - self.global_position).normalized()
	else:
		path_timer = path_interval

func combat_config() -> void:
	if hitbox.get_overlapping_areas():
		overlapping_hurtbox = true
	else:
		overlapping_hurtbox = false
	#testlabel.text = str(overlapping_hurtbox)
	if overlapping_hurtbox && !invincible:
		hit()

func hit() -> void:
	health -= 1
	Sound.get_node('hit').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('hit').playing = true
	if health == 0:
		is_hit = true
		global.freeze_frame(0.04)
		global.camera_shake.emit(2.0, 0.1)
		global.enemy_lob_at.emit(self.global_position, enemy_name)
		self.queue_free()
	else:
		invincible = true
		is_hit = true
		global.freeze_frame(0.02)
		global.camera_shake.emit(2.0, 0.1)
		knockback()
		burst(false, 6, 'spark')
		in_knockback = true
		DECEL = 2.0
		await wait(0.05)
		is_hit = false
		await wait(0.2)
		in_knockback = false
		invincible = false
		DECEL = 16.0

func knockback() -> void:
	if in_charge || in_prep_walk: return
	var is_pounce: bool = false
	for area: Area2D in hitbox.get_overlapping_areas():
		if area.is_in_group('pounce'):
			is_pounce = true
	if is_pounce:
		velocity = -direction_to_player * 120.0
	elif global.player_in_dash:
		if dashdistance < 32.0:
			pass
		elif dashdistance < 48.0:
			velocity = global.dash_dir * 200.0
		else:
			velocity = global.dash_dir * 160.0
	elif global.player_in_claw: velocity = global.claw_dir * 130.0

func config(delta: float) -> void:
	position_config()
	combat_config()
	movement_config(delta)
	display_config()
	
	timer_config(delta)
	misc_config(delta)

func misc_config(delta: float) -> void:
	pass
	#testlabel.text = str(snapped(distance_to_player, 0.1))

func _physics_process(delta: float) -> void:
	if !disabled:
		collider.disabled = false
		treespirit_hb_collider.disabled = false
		config(delta)
		
		move_and_slide()
	else:
		collider.disabled = true
		treespirit_hb_collider.disabled = true
		set_sprite_visibility()
		timer_config(delta)
