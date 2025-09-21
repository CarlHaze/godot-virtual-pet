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

# Pet Stats (0-100 scale)
var happiness: int = 100
var hunger: int = 100
var boredom: int = 0
var age_hours: int = 0
var dirt_level: int = 0  # 0 = clean, 100 = very dirty

# Stat decay timers
var stat_update_timer: float = 0.0
var stat_update_interval: float = 5.0  # Update stats every 5 seconds (for testing)
var age_timer: float = 0.0
var age_interval: float = 60.0  # Age by 1 hour every 60 seconds (for testing)

# Movement variables
var target_position: Vector2
var movement_speed: float = 50.0
var movement_timer: float = 0.0
var movement_interval: float = 3.0  # Change direction every 3 seconds
var canvas_bounds: Rect2
var is_moving: bool = true

# Animation state tracking
var is_playing_animation: bool = false
var is_feeding_animation: bool = false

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
signal stats_changed

func _ready():
	setup_pet()
	connect_signals()
	setup_dirt_shader()

func setup_pet():
	"""Initialize the pet with correct sprite and settings"""
	# Don't load sprite - it's already set up in the scene
	generate_name_if_needed()
	setup_collision_area()
	setup_movement()
	setup_animations()
	print("Pet initialized: ", pet_name, " (", PetType.keys()[pet_type], ")")

func setup_animations():
	"""Set up the animation system"""
	# Start with idle animation if it exists
	if sprite.sprite_frames and sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")
		print("Playing idle animation")
	else:
		print("No idle animation found")

func load_sprite_for_current_state():
	"""Load the appropriate sprite for current pet type"""
	# Only load sprites if we need to change them (for different pet types)
	if pet_type != PetType.OCTOPUS:  # Only change if not using default octopus
		if pet_sprites.has(pet_type):
			var sprite_path = pet_sprites[pet_type]
			if ResourceLoader.exists(sprite_path):
				# For AnimatedSprite2D, we'd need to create new SpriteFrames
				# For now, just print that we'd change it
				print("Would load sprite: ", sprite_path, " (AnimatedSprite2D needs SpriteFrames)")
			else:
				print("Sprite not found: ", sprite_path, " - keeping current animation")
	# If it's octopus type, keep the animations that are already set in the scene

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
	if collision_shape:
		collision_shape.position = Vector2.ZERO
		var shape = RectangleShape2D.new()
		
		# For AnimatedSprite2D, get texture from current frame
		var current_texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if current_texture:
			var texture_size = current_texture.get_size()
			shape.size = texture_size
		else:
			# Fallback size for 64x64 octopus
			shape.size = Vector2(64, 64)
		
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
	print("Canvas bounds set: ", bounds)

func choose_new_target():
	"""Select a random position within the canvas bounds"""
	# Get sprite size from current animation frame
	var sprite_size = Vector2(64, 64)  # Default fallback
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(sprite.animation):
		var current_texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if current_texture:
			sprite_size = current_texture.get_size()
	
	var margin = sprite_size / 2
	
	var min_x = canvas_bounds.position.x + margin.x
	var max_x = canvas_bounds.position.x + canvas_bounds.size.x - margin.x
	var min_y = canvas_bounds.position.y + margin.y
	var max_y = canvas_bounds.position.y + canvas_bounds.size.y - margin.y
	
	target_position = Vector2(
		randf_range(min_x, max_x),
		randf_range(min_y, max_y)
	)

func connect_signals():
	"""Connect interaction signals"""
	click_area.input_event.connect(_on_click_area_input_event)

func _process(delta):
	"""Handle pet movement, behavior, and stat decay"""
	# Update stats over time
	update_stats(delta)
	
	# Handle movement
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

		# Flip sprite based on movement direction
		if direction.x < 0:
			# Moving left - flip sprite
			sprite.flip_h = true
		elif direction.x > 0:
			# Moving right - don't flip sprite (face right)
			sprite.flip_h = false
	else:
		# Reached target, choose a new one
		choose_new_target()
		movement_timer = 0.0

func update_stats(delta):
	"""Update pet stats over time"""
	# Update stat timer
	stat_update_timer += delta
	
	# Update age timer
	age_timer += delta
	
	# Age the pet
	if age_timer >= age_interval:
		age_hours += 1
		age_timer = 0.0
		print(pet_name, " is now ", age_hours, " hours old")
	
	# Decay stats periodically
	if stat_update_timer >= stat_update_interval:
		# Hunger decreases over time
		hunger = max(hunger - 5, 0)

		# Boredom increases over time
		boredom = min(boredom + 3, 100)

		# Dirt accumulates slowly over time
		dirt_level = min(dirt_level + 1, 100)  # Gets dirty slowly
		update_dirt_shader()

		# Happiness decreases if pet is hungry or very bored
		if hunger < 30 or boredom > 70:
			happiness = max(happiness - 8, 0)
		elif hunger > 80 and boredom < 30:
			# Pet is well-fed and entertained, slight happiness boost
			happiness = min(happiness + 2, 100)

		stat_update_timer = 0.0
		print(pet_name, " stats - Happiness:", happiness, " Hunger:", hunger, " Boredom:", boredom, " Dirt:", dirt_level)

		# Emit signal to update UI
		emit_signal("stats_changed")

# Input handling
func _on_click_area_input_event(_viewport, event, _shape_idx):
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
	# Feeding increases hunger and happiness
	hunger = min(hunger + 25, 100)
	happiness = min(happiness + 10, 100)
	emit_signal("pet_fed")
	emit_signal("stats_changed")
	play_interaction_animation("feed")

func play_with_pet():
	"""Play with the pet"""
	print(pet_name, " wants to play!")
	# Playing decreases boredom and increases happiness
	boredom = max(boredom - 20, 0)
	happiness = min(happiness + 15, 100)
	emit_signal("pet_played_with")
	emit_signal("stats_changed")
	play_interaction_animation("play")

func clean_pet():
	"""Clean the pet"""
	print(pet_name, " is getting cleaned!")
	# Cleaning increases happiness slightly and removes dirt
	happiness = min(happiness + 5, 100)
	dirt_level = 0  # Reset dirt level to clean
	update_dirt_shader()
	emit_signal("pet_cleaned")
	emit_signal("stats_changed")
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
	# Prevent multiple feeding animations from running simultaneously
	if is_feeding_animation:
		return

	is_feeding_animation = true

	var tween = create_tween()
	var original_scale = Vector2.ONE  # Always return to normal scale
	tween.tween_property(sprite, "scale", original_scale * 1.3, 0.2)
	tween.tween_property(sprite, "scale", original_scale, 0.2)

	# Reset animation flag when done
	tween.tween_callback(func(): is_feeding_animation = false)

func animate_playing():
	"""Bounce animation for playing"""
	# Prevent multiple play animations from running simultaneously
	if is_playing_animation:
		return

	is_playing_animation = true

	# Get sprite size for bounds checking
	var sprite_size = Vector2(64, 64)  # Default fallback
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(sprite.animation):
		var current_texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if current_texture:
			sprite_size = current_texture.get_size()

	# Calculate safe jump height that won't go out of bounds
	var jump_height = 30.0
	var current_world_pos = global_position
	var top_bound = canvas_bounds.position.y + sprite_size.y / 2

	# If jumping would take pet out of bounds, reduce jump height
	if current_world_pos.y - jump_height < top_bound:
		jump_height = max(current_world_pos.y - top_bound, 5.0)  # Minimum 5 pixel jump

	var tween = create_tween()
	var original_pos = sprite.position
	tween.tween_property(sprite, "position", original_pos + Vector2(0, -jump_height), 0.3)
	tween.tween_property(sprite, "position", original_pos, 0.3)

	# Reset animation flag when done
	tween.tween_callback(func(): is_playing_animation = false)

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

func get_happiness() -> int:
	return happiness

func get_hunger() -> int:
	return hunger

func get_boredom() -> int:
	return boredom

func get_age_hours() -> int:
	return age_hours

func change_pet_type(new_type: PetType):
	"""Change to a different pet type (for pet selection)"""
	pet_type = new_type
	load_sprite_for_current_state()  # Only call this when actually changing types
	setup_collision_area()
	generate_name_if_needed()

# Dirt shader functions
func setup_dirt_shader():
	"""Set up the dirt accumulation shader on the pet sprite"""
	var dirt_shader = load("res://shaders/dirt_accumulation.gdshader")
	if dirt_shader and sprite:
		var shader_material = ShaderMaterial.new()
		shader_material.shader = dirt_shader
		shader_material.set_shader_parameter("dirt_level", dirt_level / 100.0)
		sprite.material = shader_material
		print("Dirt shader applied to ", pet_name)
	else:
		print("Failed to load dirt shader or sprite not found")

func update_dirt_shader():
	"""Update the dirt level parameter in the shader"""
	if sprite and sprite.material and sprite.material is ShaderMaterial:
		sprite.material.set_shader_parameter("dirt_level", dirt_level / 100.0)

func get_dirt_level() -> int:
	"""Get the current dirt level"""
	return dirt_level
