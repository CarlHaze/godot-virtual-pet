extends Node2D
class_name Pet

# Pet types - easy to add new ones
enum PetType { OCTOPUS, CAT, DOG, DRAGON }
enum PetStage { EGG, BABY, CHILD, TEEN, ADULT }

# Node references
@onready var sprite = $PetSprite
@onready var click_area = $ClickArea
@onready var animation_player = $AnimationPlayer
@onready var stats = $PetStats

# Pet configuration
@export var pet_type: PetType = PetType.OCTOPUS
@export var pet_stage: PetStage = PetStage.BABY
var pet_name: String = ""

# Pet state
var current_mood: String = "neutral"
var is_sleeping: bool = false
var last_interaction_time: float = 0

# Sprite paths for different pets and stages
var pet_sprites = {
	PetType.OCTOPUS: {
		PetStage.EGG: "res://assets/sprites/pet/egg/octopus_egg.png",
		PetStage.BABY: "res://assets/sprites/Octopus_Blue.png",
		PetStage.CHILD: "res://assets/sprites/pet/child/octopus_child.png",
		PetStage.TEEN: "res://assets/sprites/pet/teen/octopus_teen.png",
		PetStage.ADULT: "res://assets/sprites/pet/adult/octopus_adult.png"
	},
	PetType.CAT: {
		PetStage.EGG: "res://assets/sprites/pet/egg/cat_egg.png",
		PetStage.BABY: "res://assets/sprites/pet/baby/cat_baby.png",
		PetStage.CHILD: "res://assets/sprites/pet/child/cat_child.png",
		PetStage.TEEN: "res://assets/sprites/pet/teen/cat_teen.png",
		PetStage.ADULT: "res://assets/sprites/pet/adult/cat_adult.png"
	}
	# Easy to add more pet types here
}

# Signals
signal pet_clicked
signal pet_fed
signal pet_played_with
signal pet_cleaned
signal pet_evolved(new_stage: PetStage)
signal needs_attention(reason: String)

func _ready():
	setup_pet()
	connect_signals()

func setup_pet():
	"""Initialize the pet with correct sprite and settings"""
	load_sprite_for_current_state()
	generate_name_if_needed()
	setup_collision_area()
	print("Pet initialized: ", pet_name, " (", PetType.keys()[pet_type], ", ", PetStage.keys()[pet_stage], ")")

func load_sprite_for_current_state():
	"""Load the appropriate sprite for current pet type and stage"""
	if pet_sprites.has(pet_type) and pet_sprites[pet_type].has(pet_stage):
		var sprite_path = pet_sprites[pet_type][pet_stage]
		if ResourceLoader.exists(sprite_path):
			sprite.texture = load(sprite_path)
		else:
			# Fallback to your current octopus sprite
			sprite.texture = load("res://assets/sprites/Octopus_Blue.png")
			print("Sprite not found: ", sprite_path, " - using fallback")
	else:
		# Default fallback
		sprite.texture = load("res://assets/sprites/Octopus_Blue.png")

func generate_name_if_needed():
	"""Generate a name for the pet if it doesn't have one"""
	if pet_name == "":
		var names = ["Bubbles", "Squish", "Inky", "Neptune", "Coral", "Splash", "Tentacle", "Ocean"]
		pet_name = names[randi() % names.size()]

func setup_collision_area():
	"""Set up the click area to match sprite size and center everything"""
	# Ensure sprite is centered
	sprite.position = Vector2.ZERO
	
	# Ensure click area is centered
	click_area.position = Vector2.ZERO
	
	# Set up collision shape
	var collision_shape = click_area.get_child(0) as CollisionShape2D
	if collision_shape and sprite.texture:
		collision_shape.position = Vector2.ZERO
		var shape = RectangleShape2D.new()
		var texture_size = sprite.texture.get_size()
		shape.size = texture_size
		collision_shape.shape = shape

func connect_signals():
	"""Connect interaction signals"""
	click_area.input_event.connect(_on_click_area_input_event)

# Input handling
func _on_click_area_input_event(viewport, event, shape_idx):
	"""Handle pet being clicked"""
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		interact_with_pet()

func interact_with_pet():
	"""Basic pet interaction (petting)"""
	print(pet_name, " has been petted!")
	emit_signal("pet_clicked")
	last_interaction_time = Time.get_time_dict_from_system()["unix"]
	play_interaction_animation("pet")

# Pet actions
func feed_pet():
	"""Feed the pet"""
	print(pet_name, " is being fed!")
	emit_signal("pet_fed")
	play_interaction_animation("feed")

func play_with_pet():
	"""Play with the pet"""
	print(pet_name, " wants to play!")
	emit_signal("pet_played_with")
	play_interaction_animation("play")

func clean_pet():
	"""Clean the pet"""
	print(pet_name, " is getting cleaned!")
	emit_signal("pet_cleaned")
	play_interaction_animation("clean")

# Animation system
func play_interaction_animation(action: String):
	"""Play appropriate animation for different actions"""
	match action:
		"pet":
			animate_pet_reaction()
		"feed":
			animate_feeding()
		"play":
			animate_playing()
		"clean":
			animate_cleaning()
		_:
			animate_idle()

func animate_pet_reaction():
	"""Simple bounce animation when petted"""
	var tween = create_tween()
	var original_scale = sprite.scale
	tween.tween_property(sprite, "scale", original_scale * 1.1, 0.15)
	tween.tween_property(sprite, "scale", original_scale, 0.15)

func animate_feeding():
	"""Scale up animation for feeding"""
	var tween = create_tween()
	var original_scale = sprite.scale
	tween.tween_property(sprite, "scale", original_scale * 1.3, 0.2)
	tween.tween_property(sprite, "scale", original_scale, 0.2)

func animate_playing():
	"""Bounce animation for playing"""
	var tween = create_tween()
	var original_pos = sprite.position
	tween.tween_property(sprite, "position", original_pos + Vector2(0, -30), 0.3)
	tween.tween_property(sprite, "position", original_pos, 0.3)

func animate_cleaning():
	"""Spin animation for cleaning"""
	var tween = create_tween()
	tween.tween_property(sprite, "rotation", PI * 2, 0.5)
	sprite.rotation = 0

func animate_idle():
	"""Subtle idle animation"""
	# TODO: Add gentle breathing or swaying animation
	pass

# Pet evolution and growth
func evolve_to_stage(new_stage: PetStage):
	"""Evolve pet to new stage"""
	if new_stage != pet_stage:
		pet_stage = new_stage
		load_sprite_for_current_state()
		setup_collision_area()
		emit_signal("pet_evolved", new_stage)
		print(pet_name, " evolved to ", PetStage.keys()[pet_stage])

func change_pet_type(new_type: PetType):
	"""Change to a different pet type (for pet selection)"""
	pet_type = new_type
	load_sprite_for_current_state()
	setup_collision_area()
	generate_name_if_needed()

# Getters for external systems
func get_pet_name() -> String:
	return pet_name

func get_pet_type() -> PetType:
	return pet_type

func get_pet_stage() -> PetStage:
	return pet_stage

func is_pet_sleeping() -> bool:
	return is_sleeping