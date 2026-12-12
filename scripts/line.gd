extends Node2D

@onready var line: Line2D = $line
@onready var shadow: Line2D = $shadow

@export var target_pos: Vector2 = Vector2.ZERO

@export var segment_lengths: Array = [4.0, 4.0, 4.0, 4.0, 4.0, 4.0, 4.0, 4.0]
@export var random_segments: bool = true
@export var random_segment_range: Array = [1.0, 3.0]
@export var random_segment_amount: int = 64
@export var ik_iterations: int = 4

@export var wave_amplitude: float = 1.0
@export var wave_frequency: float = 1.0
@export var wave_speed: float = 1.0

@export var shadow_enabled: bool = true
@export var min_shadow_offset: Vector2 = Vector2(0.0, 4.0)
@export var max_shadow_offset: Vector2 = Vector2(0.0, 40.0)

var wave_time: float = 0.0

var base_pos: Vector2 = Vector2(0.0, 26.0)
var segment_amount: int
var total_length: float

func _ready() -> void:
	basic_config()

func basic_config():
	segment_config()
	instance_points()

func segment_config():
	if random_segments:
		segment_lengths = []
		for i in range(random_segment_amount):
			segment_lengths.append(randf_range(random_segment_range[0], random_segment_range[1]))
	segment_amount = segment_lengths.size()
	total_length = 0.0
	for i in range(segment_lengths.size()):
		total_length += segment_lengths[i]

func instance_points() -> void:
	line.clear_points()
	for i in range(segment_amount + 1):
		line.add_point(Vector2.ZERO + Vector2(i * 10.0, 0))

func _process(delta: float) -> void:
	solve_ik(global.tail_target_position)
	waveywavey(delta)
	if shadow_enabled: setshadow()

func setshadow():
	shadow.clear_points()
	for i in range(segment_amount):
		var t: float = float(i) / float(segment_amount - 1)
		var shadow_offset: Vector2 = min_shadow_offset.lerp(max_shadow_offset, t)
		var offset_pos: Vector2 = line.points[i] + shadow_offset
		shadow.add_point(offset_pos)

func waveywavey(delta: float):
	if wave_amplitude <= 0.0:
		return
	
	wave_time += delta * wave_speed
	
	var accumulated_length: float = 0.0
	for i in range(1, segment_amount):
		accumulated_length += segment_lengths[i]
		
		var t: float = accumulated_length / total_length
		
		var vec: Vector2 = line.points[i] - line.points[i - 1]
		var dir: Vector2 = vec.normalized()
		var perpendicular: Vector2 = dir.orthogonal()
		
		var wave_phase: float = wave_time + t * wave_frequency * TAU
		var wave_offset: float = sin(wave_phase) * wave_amplitude
		line.set_point_position(i, line.points[i] + perpendicular * wave_offset)

func solve_ik(target_pos: Vector2) -> void:
	for j in range(ik_iterations):
		line.set_point_position(segment_amount, target_pos)
		for i in range(segment_amount - 1, -1, -1):
			var vec: Vector2 = line.points[i] - line.points[i + 1]
			var dir: Vector2 = vec.normalized()
			line.set_point_position(i, line.points[i + 1] + dir * segment_lengths[i])
		
		line.set_point_position(0, base_pos)
		for i in range(segment_amount):
			var vec: Vector2 = line.points[i + 1] - line.points[i]
			var dir: Vector2 = vec.normalized()
			line.set_point_position(i + 1, line.points[i] + dir * segment_lengths[i])
