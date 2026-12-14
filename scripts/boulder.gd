extends StaticBody2D

func _on_hitbox_area_entered(area: Area2D) -> void:
	global.freeze_frame(0.02)
	global.camera_shake.emit(2.0, 0.1)
	Sound.get_node('break').pitch_scale = randf_range(0.8, 1.2)
	Sound.get_node('break').playing = true
	global.boulder_shatter_at.emit(self.global_position)
	queue_free()
