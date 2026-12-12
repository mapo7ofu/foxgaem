extends Area2D

@export var tag: String = ''

var tag_to_callable: Dictionary = {
	'homenest': Callable(self, 'homenest_bubble'),
	'forestnest': Callable(self, 'forestnest_bubble'),
	'snowpile': Callable(self, 'snowpile_bubble'),
	}

func snowpile_bubble() -> void:
	global.nest_pos = self.global_position + Vector2(0.0, 20.0)
	global.is_snowpile = true
	global.start_dialogue(self.global_position + Vector2(0.0, -32.0), "It's a pile of snow.\nGive in to temptation?", str(randi_range(0, 1000000000)), {'Yes': 'nest', 'No': 'close'})

func forestnest_bubble() -> void:
	global.nest_pos = self.global_position + Vector2(-1.0, -2.0)
	global.is_snowpile = false
	global.start_dialogue(self.global_position + Vector2(0.0, -32.0), "It's a nest made up exclusively out of dirt.\nTake a rest?", str(randi_range(0, 1000000000)), {'Yes': 'nest', 'No': 'close'})

func homenest_bubble() -> void:
	global.nest_pos = self.global_position + Vector2(-1.0, -2.0)
	global.is_snowpile = false
	global.start_dialogue(self.global_position + Vector2(0.0, -32.0), "It's a nest made up exclusively out of dirt.\nTake a rest?", str(randi_range(0, 1000000000)), {'No': 'close', 'no': 'close'})

func _on_area_entered(body: Node2D) -> void:
	var callable: Callable = tag_to_callable[tag]
	callable.call()
