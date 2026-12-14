extends Area2D

@export var tag: String = ''

var tag_to_callable: Dictionary = {
	'homenest': Callable(self, 'homenest_bubble'),
	'forestnest': Callable(self, 'forestnest_bubble'),
	'finalnest': Callable(self, 'finalnest'),
	'snowpile': Callable(self, 'snowpile_bubble'),
	'button': Callable(self, 'button_bubble'),
	'claw': Callable(self, 'claw_bubble'),
	'dash': Callable(self, 'dash_bubble'),
	}

func finalnest():
	global.finalnest = true
	forestnest_bubble()

func claw_bubble() -> void:
	if !global.claw_unlocked:
		global.start_dialogue(self.global_position + Vector2(0.0, -32.0), "There's an altar here.\nPray?", str(randi_range(0, 1000000000)), {'Yes': 'claw', 'No': 'close'})

func dash_bubble() -> void:
	if !global.dash_unlocked:
		global.start_dialogue(self.global_position + Vector2(0.0, -32.0), "There's an altar here.\nPray?", str(randi_range(0, 1000000000)), {'Yes': 'dash', 'No': 'close'})


func button_bubble() -> void:
	global.start_dialogue(self.global_position + Vector2(0.0, -32.0), "It's some kind of button.\nPress it?", str(randi_range(0, 1000000000)), {'Yes': 'button', 'No': 'close'})

func snowpile_bubble() -> void:
	global.nest_pos = self.global_position + Vector2(0.0, 20.0)
	global.nest_screen = 99999
	global.is_snowpile = true
	global.start_dialogue(self.global_position + Vector2(0.0, -32.0), "It's a pile of snow.\nGive in to temptation?", str(randi_range(0, 1000000000)), {'Yes': 'nest', 'No': 'close'})

func forestnest_bubble() -> void:
	global.nest_pos = self.global_position + Vector2(-1.0, -2.0)
	global.nest_screen = global.screen
	global.is_snowpile = false
	global.start_dialogue(self.global_position + Vector2(0.0, -32.0), "It's a nest made up exclusively out of dirt.\nTake a rest?", str(randi_range(0, 1000000000)), {'Yes': 'nest', 'No': 'close'})

func homenest_bubble() -> void:
	global.nest_pos = self.global_position + Vector2(-1.0, -2.0)
	global.nest_screen = 0
	global.is_snowpile = false
	global.start_dialogue(self.global_position + Vector2(0.0, -32.0), "It's a nest made up exclusively out of dirt.\nTake a rest?", str(randi_range(0, 1000000000)), {'Nah': 'close', 'Meh': 'close'})

func _on_area_entered(body: Node2D) -> void:
	var callable: Callable = tag_to_callable[tag]
	callable.call()
