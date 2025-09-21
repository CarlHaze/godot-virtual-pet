extends Node

# Main game controller - manages the pet simulation

# Canvas settings
const CANVAS_WIDTH = 480
const CANVAS_HEIGHT = 320

# Node references
@onready var game_canvas = $"../GameCanvas"
@onready var background = $"../GameCanvas/Background"
@onready var top_bar = $"../GameUI/TopBar"
@onready var bottom_bar = $"../GameUI/BottomBar"

# Game state
var current_pet = null
var game_paused = false

func _ready():
	print("Virtual Pet Game Starting...")
	setup_canvas()
	setup_ui()
	spawn_initial_pet()

func setup_canvas():
	"""Configure the game canvas size and appearance"""
	# Set canvas size
	game_canvas.custom_minimum_size = Vector2(CANVAS_WIDTH, CANVAS_HEIGHT)
	game_canvas.size = Vector2(CANVAS_WIDTH, CANVAS_HEIGHT)
	
	# Center the canvas on screen
	game_canvas.anchor_left = 0.5
	game_canvas.anchor_right = 0.5
	game_canvas.anchor_top = 0.5
	game_canvas.anchor_bottom = 0.5
	game_canvas.offset_left = -CANVAS_WIDTH / 2
	game_canvas.offset_right = CANVAS_WIDTH / 2
	game_canvas.offset_top = -CANVAS_HEIGHT / 2
	game_canvas.offset_bottom = CANVAS_HEIGHT / 2
	
	# Style the background
	background.color = Color(0.8, 0.9, 1.0, 1.0)  # Light blue
	print("Canvas setup complete: ", CANVAS_WIDTH, "x", CANVAS_HEIGHT)

func setup_ui():
	"""Configure the UI overlay"""
	# Top bar for status display
	var status_label = Label.new()
	status_label.text = "Virtual Pet - Age: 0 hours"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.anchor_left = 0.0
	status_label.anchor_right = 1.0
	status_label.anchor_top = 0.0
	status_label.anchor_bottom = 1.0
	top_bar.add_child(status_label)
	
	# Bottom bar for action buttons (we'll add these next)
	var button_container = HBoxContainer.new()
	button_container.anchor_left = 0.0
	button_container.anchor_right = 1.0
	button_container.anchor_top = 0.0
	button_container.anchor_bottom = 1.0
	button_container.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom_bar.add_child(button_container)
	
	# Add some basic buttons for now
	add_basic_buttons(button_container)
	
	print("UI setup complete")

func add_basic_buttons(container):
	"""Add basic interaction buttons"""
	var feed_button = Button.new()
	feed_button.text = "Feed"
	feed_button.pressed.connect(_on_feed_button_pressed)
	container.add_child(feed_button)
	
	var play_button = Button.new()
	play_button.text = "Play"
	play_button.pressed.connect(_on_play_button_pressed)
	container.add_child(play_button)
	
	var clean_button = Button.new()
	clean_button.text = "Clean"
	clean_button.pressed.connect(_on_clean_button_pressed)
	container.add_child(clean_button)

func spawn_initial_pet():
	"""Create the initial pet using the octopus sprite"""
	# Create a Sprite2D node for the pet
	var pet_sprite = Sprite2D.new()
	
	# Load the octopus texture
	var octopus_texture = load("res://assets/sprites/Octopus_Blue.png")
	pet_sprite.texture = octopus_texture
	
	# Position in center of canvas
	pet_sprite.position = Vector2(CANVAS_WIDTH/2, CANVAS_HEIGHT/2)
	
	# Make it clickable
	var area = Area2D.new()
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(64, 64)  # Match sprite size
	collision.shape = shape
	area.add_child(collision)
	pet_sprite.add_child(area)
	
	# Connect click signal
	area.input_event.connect(_on_pet_clicked)
	
	game_canvas.add_child(pet_sprite)
	current_pet = pet_sprite
	
	print("Pet spawned: Blue Octopus")

# Button handlers and pet interaction
func _on_pet_clicked(viewport, event, shape_idx):
	"""Handle clicking on the pet"""
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print("Pet clicked! Octopus says hello!")
		# TODO: Add pet reaction animation/sound

func _on_feed_button_pressed():
	print("Feed button pressed! Octopus is eating...")
	# TODO: Implement feeding logic
	# For now, make pet slightly bigger as feedback
	if current_pet:
		var tween = create_tween()
		tween.tween_property(current_pet, "scale", Vector2(1.2, 1.2), 0.2)
		tween.tween_property(current_pet, "scale", Vector2(1.0, 1.0), 0.2)

func _on_play_button_pressed():
	print("Play button pressed! Octopus wants to play!")
	# TODO: Implement play logic
	# For now, make pet bounce
	if current_pet:
		var tween = create_tween()
		var original_pos = current_pet.position
		tween.tween_property(current_pet, "position", original_pos + Vector2(0, -20), 0.3)
		tween.tween_property(current_pet, "position", original_pos, 0.3)

func _on_clean_button_pressed():
	print("Clean button pressed! Octopus is getting washed!")
	# TODO: Implement cleaning logic
	# For now, make pet spin
	if current_pet:
		var tween = create_tween()
		tween.tween_property(current_pet, "rotation", PI * 2, 0.5)
		current_pet.rotation = 0

func _process(delta):
	"""Main game loop"""
	if game_paused:
		return
	
	# TODO: Update pet stats, check for evolution, etc.
	pass