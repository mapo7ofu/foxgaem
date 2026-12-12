extends StaticBody2D

@onready var back: AnimatedSprite2D = $back
@onready var fox: Sprite2D = $fox
@onready var front: Sprite2D = $front

func _ready() -> void:
	global.into_snow.connect(into_snow)

func into_snow() -> void:
	pass
