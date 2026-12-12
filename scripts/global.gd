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

#functions

func start_dialogue(pos: Vector2, text: String, tag: String, options: Dictionary) -> void:
	if options != {}: in_options = true; set_player_freeze.emit(true); block_player_abilities = true
	in_dialogue = true
	speechbubble.emit(text, pos, tag, options)

#variables


#player_properties

var player_input: Vector2 = Vector2.ZERO
var player_dir: Vector2 = Vector2.ZERO
var player_vel: Vector2 = Vector2.ZERO
var player_facing: Vector2 = Vector2(1.0, 0.0)
var player_constant_dir: Vector2 = Vector2(1.0, 0.0)

#player_statuses

var player_sprinting: bool = false
var player_in_claw: bool = false
var player_in_dash: bool = false
var player_in_pounce: bool = false
var player_underground: bool = false
var player_in_snow: bool = false

#player_abilities

var block_player_abilities: bool = false
var freeze_input: bool = false
var constant_movement: bool = false
var remove_decel: bool = false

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

var in_dialogue: bool = false
var max_holes_at_a_time: int = 1
var nest_pos: Vector2
var is_snowpile: bool = false
var able_to_continue: bool = true
var in_options: bool = false
