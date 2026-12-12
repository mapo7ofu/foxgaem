extends PointLight2D

@export var patch_type: String

var big_texture_1: Texture = load("res://assets/visuals/big_light_patch.png")
var big_texture_2: Texture = load("res://assets/visuals/big_light_patch_2.png")
var big_texture_3: Texture = load("res://assets/visuals/big_light_patch_3.png")
var big_texture_4: Texture = load("res://assets/visuals/big_light_patch_4.png")
var big_texture_5: Texture = load("res://assets/visuals/big_light_patch_5.png")

var small_texture_1: Texture = load("res://assets/visuals/small_light_patch.png")
var small_texture_2: Texture = load("res://assets/visuals/small_light_patch_2.png")
var small_texture_3: Texture = load("res://assets/visuals/small_light_patch_3.png")
var small_texture_4: Texture = load("res://assets/visuals/small_light_patch_4.png")
var small_texture_5: Texture = load("res://assets/visuals/small_light_patch_5.png")

var big_textures: Array = [big_texture_1, big_texture_2, big_texture_3, big_texture_4, big_texture_5]
var small_textures: Array = [small_texture_1, small_texture_2, small_texture_3, small_texture_4, small_texture_5]

func _ready() -> void:
	new_texture()

func new_texture() -> void:
	if patch_type == 'big':
		texture = big_textures.pick_random()
	elif patch_type == 'small':
		texture = small_textures.pick_random()
