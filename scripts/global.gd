extends Node

#signals

signal leave_print
signal set_player_freeze(state: bool)
signal create_dirt_hole
signal camera_shake(magnitude: float, duration: float)

signal another_hole
signal speechbubble(text: String, pos: Vector2, tag: String, options: Dictionary)
signal move_to_nest()
signal leave_trail

signal into_snow
signal dashstart
signal remove_health
signal restore_health
signal respawn

signal enemy_lob_at(pos: Vector2, enemy_name: String)
signal die
signal boulder_shatter_at(pos: Vector2)

signal button
signal acquire_claw
signal acquire_dash
signal acquire_pounce

signal skill_appear(skill_name: String)

#functions

func freeze_frame(time: float) -> void:
	Engine.time_scale = 0.0
	await get_tree().create_timer(time, true, false, true).timeout
	Engine.time_scale = 1.0

func start_dialogue(pos: Vector2, text: String, tag: String, options: Dictionary) -> void:
	if options != {}: in_options = true; set_player_freeze.emit(true); block_player_abilities = true
	in_dialogue = true
	speechbubble.emit(text, pos, tag, options)

#variables

var finalnest: bool = false

var screen: int = 0
var screen_to_path: Dictionary = {
	0: 'res://scenes/root.tscn',
	1: 'res://scenes/screen_1.tscn',
	2: 'res://scenes/screen_2.tscn',
	3: 'res://scenes/screen_3.tscn',
	4: 'res://scenes/screen_4.tscn',
	5: 'res://scenes/screen_5.tscn',
	6: 'res://scenes/screen_6.tscn',
	7: 'res://scenes/screen_7.tscn',
	8: 'res://scenes/screen_8.tscn',
	9: 'res://scenes/screen_9.tscn',
	10: 'res://scenes/screen_10.tscn',
}
var screen_max: Dictionary = {
	0: Vector2(340.0, -50.0),
	1: Vector2(280.0, -110.0),
	2: Vector2(60.0, -200.0),
	3: Vector2(240.0, -50.0),
	4: Vector2(200.0, -200.0),
	5: Vector2(350.0, 74.0),
	6: Vector2(460.0, -80.0),
	7: Vector2(660.0, -80.0),
	8: Vector2(460.0, -560.0),
	9: Vector2(740.0, -300.0),
	10: Vector2(100.0, -777.0),
}

var screen_min: Dictionary = {
	0: Vector2(-80.0, 50.0),
	1: Vector2(50.0, 20.0),
	2: Vector2(-60.0, -70.0),
	3: Vector2(110.0, 60.0),
	4: Vector2(40.0, -70.0),
	5: Vector2(0.0, 180.0),
	6: Vector2(120.0, 80.0),
	7: Vector2(180.0, 80.0),
	8: Vector2(20.0, -140.0),
	9: Vector2(130.0, 200.0),
	10: Vector2(-100.0, -70.0),
}

#player_properties

var is_player_destination: bool = false
var player_destination_pos: Vector2
var player_destination_flip: bool

var player_health: int = 3

var player_input: Vector2 = Vector2.ZERO
var player_dir: Vector2 = Vector2.ZERO
var player_vel: Vector2 = Vector2.ZERO
var player_facing: Vector2 = Vector2(1.0, 0.0)
var player_constant_dir: Vector2 = Vector2(1.0, 0.0)
var player_flip: bool = false

#player_statuses

var player_sprinting: bool = false
var player_in_claw: bool = false
var player_in_dash: bool = false
var player_in_pounce: bool = false
var player_underground: bool = false
var player_in_snow: bool = false
var player_in_death_anim: bool = false
var player_snowy: bool = false

#player_abilities

var block_player_abilities: bool = false
var freeze_input: bool = false
var constant_movement: bool = false
var remove_decel: bool = false
var claw_dir: Vector2
var dash_dir: Vector2
var dash_time: float = 0.0
var dash_ratio: float = 0.0

var claw_unlocked: bool = false
var dash_unlocked: bool = false
var pounce_unlocked: bool = false

#tailstuff

var tail_target_target_position: Vector2 = Vector2(-20.0, -16.0)
var tail_target_position: Vector2 = tail_target_target_position

#camerastuff

var camera_locked: bool = true
var camera_shaking: bool = false

#timersnstuff

var claw_cooldown_timer: float = 0.0
const CLAWCOOLDOWN = 0.4
var dash_cooldown_timer: float = 0.0
const DASHCOOLDOWN = 2.0
var pounce_cooldown_timer: float = 0.0
const POUNCECOOLDOWN = 8.0

#misc

var latest_respawn_screen: int = 0
var is_respawn: bool = false

var in_dialogue: bool = false
var max_holes_at_a_time: int = 1
var nest_pos: Vector2
var nest_screen: int
var is_snowpile: bool = false
var able_to_continue: bool = true
var in_options: bool = false
