extends Node2D

@onready var treespirit_lobber: GPUParticles2D = $treespirit_lobber
@onready var ranger_lobber: GPUParticles2D = $ranger_lobber
@onready var duster: GPUParticles2D = $duster

func _ready() -> void:
	global.enemy_lob_at.connect(enemy_lob)

func enemy_lob(pos: Vector2, enemy_name: String) -> void:
	if enemy_name == 'ranger':
		var new_lobber: GPUParticles2D = ranger_lobber.duplicate(0)
		var new_duster: GPUParticles2D = duster.duplicate(0)
		add_child(new_lobber)
		add_child(new_duster)
		new_lobber.global_position = pos
		new_lobber.sub_emitter = get_path_to(new_duster)
		new_lobber.emitting = true
		new_lobber.finished.connect(queueSomethingFree.bind([new_lobber, new_duster]))
	elif enemy_name == 'treespirit':
		var new_lobber: GPUParticles2D = treespirit_lobber.duplicate(0)
		var new_duster: GPUParticles2D = duster.duplicate(0)
		add_child(new_lobber)
		add_child(new_duster)
		new_lobber.global_position = pos
		new_lobber.sub_emitter = get_path_to(new_duster)
		new_lobber.emitting = true
		new_lobber.finished.connect(queueSomethingFree.bind([new_lobber, new_duster]))

func queueSomethingFree(instances: Array) -> void:
	for instance: Variant in instances:
		instance.queue_free()
