extends Node2D
class_name Pet

# Pet types - easy to add new ones
enum PetType { OCTOPUS, CAT, DOG, DRAGON }

# Node references
@onready var sprite = $PetSprite
@onready var click_area = $ClickArea
@onready var animation_player = $AnimationPlayer
@onready var stats = $PetStats

# Pet configuration
@export var pet_type: PetType = PetType.OCTOPUS
var pet_name: String = ""

# Pet state
var current_mood: String = "neutral"
var is_sleeping: bool = false
var last_interaction_time: float = 0

# Movement variables
var target_position: Vector2
var movement_speed: float = 50.0
var movement_timer: float = 0.0
var movement_interval: float = 3.0  # Change direction every 3 seconds
var canvas_bounds: Rect2
var is_moving: bool = true

# Simple sprite paths for different pets
var pet_sprites = {
	PetType.OCTOPUS: "res://assets/sprites/Octopus_Blue.png",
	PetType.CAT: "res://assets/sprites/pet/cat.png",
	PetType.DOG: "res://assets/sprites/pet/dog.png",
	PetType.DRAGON: "res://assets/sprites/pet/dragon.png"
}

# Signals
signal pet_clicked
signal pet_fed
signal pet_played_with
signal pet_cleaned

func _ready():
	setup_pet()
	connect_signals()

func setup_pet():
	"""Initialize the pet with correct sprite and settings"""
	# Don't load sprite - it's already set up in the scene
	generate_name_if_needed()
	setup_collision_area()
	setup_movement()
	print("Pet initialized: ", pet_name, " (", PetType.keys()[pet_type], ")")

func load_sprite_for_current_state():
	"""Load the appropriate sprite for current pet type"""
	# Only load sprites if we need to change them (for different pet types)
	if pet_type != PetType.OCTOPUS:  # Only change if not using default octopus
		if pet_sprites.has(pet_type):
			var sprite_path = pet_sprites[pet_type]
			if ResourceLoader.exists(sprite_path):
				sprite.texture = load(sprite_path)
				print("Loaded sprite: ", sprite_path)
			else:
				print("Sprite not found: ", sprite_path, " - keeping current sprite")
	# If it's octopus type, keep the sprite that's already set in the scene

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

func setup_movement():
	"""Initialize movement system"""
	# Default canvas bounds - will be updated by GameManager
	canvas_bounds = Rect2(0, 0, 480, 320)
	target_position = position
	choose_new_target()

func set_canvas_bounds(bounds: Rect2):
	"""Set the movement boundaries for the pet"""
	canvas_bounds = bounds

func choose_new_target():
	"""Select a random position within the canvas bounds"""
	if sprite and sprite.texture:
		var sprite_size = sprite.texture.get_size()
		var margin = sprite_size / 2
		
		var min_x = canvas_bounds.position.x + margin.x
		var max_x = canvas_bounds.position.x + canvas_bounds.size.x - margin.x
		var min_y = canvas_bounds.position.y + margin.y
		var max_y = canvas_bounds.position.y + canvas_bounds.size.y - margin.y
		
		target_position = Vector2(
			randf_range(min_x, max_x),
			randf_range(min_y, max_y)
		)
	else:
		# Fallback if sprite not available
		target_position = Vector2(
			randf_range(50, canvas_bounds.size.x - 50),
			randf_range(50, canvas_bounds.size.y - 50)
		)

func connect_signals():
	"""Connect interaction signals"""
	click_area.input_event.connect(_on_click_area_input_event)

func _process(delta):
	"""Handle pet movement and behavior"""
	if not is_moving or is_sleeping:
		return
	
	# Update movement timer
	movement_timer += delta
	
	# Check if it's time to choose a new target
	if movement_timer >= movement_interval:
		choose_new_target()
		movement_timer = 0.0
	
	# Move towards target position
	var distance_to_target = position.distance_to(target_position)
	if distance_to_target > 5.0:  # Small threshold to avoid jittering
		var direction = (target_position - position).normalized()
		position += direction * movement_speed * delta
	else:
		# Reached target, choose a new one
		choose_new_target()
		movement_timer = 0.0

# Input handling
func _on_click_area_input_event(_viewport, _event, _shape_idx):
	"""Handle pet being clicked"""
	if _event is InputEventMouseButton and _event.pressed and _event.button_index == MOUSE_BUTTON_LEFT:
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

# Getters for external systems
func get_pet_name() -> String:
	return pet_name

func get_pet_type() -> PetType:
	return pet_type

func is_pet_sleeping() -> bool:
	return is_sleeping

func change_pet_type(new_type: PetType):
	"""Change to a different pet type (for pet selection)"""
	pet_type = new_type
	load_sprite_for_current_state()  # Only call this when actually changing types
	setup_collision_area()
	generate_name_if_needed()