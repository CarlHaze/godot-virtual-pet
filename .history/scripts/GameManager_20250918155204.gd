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
	"""Create the initial pet (egg stage)"""
	# For now, just add a simple placeholder
	var pet_placeholder = ColorRect.new()
	pet_placeholder.size = Vector2(64, 64)
	pet_placeholder.color = Color.WHITE
	pet_placeholder.position = Vector2(CANVAS_WIDTH/2 - 32, CANVAS_HEIGHT/2 - 32)
	
	# Add a simple label
	var pet_label = Label.new()
	pet_label.text = "🥚"
	pet_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pet_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pet_label.anchor_left = 0.0
	pet_label.anchor_right = 1.0
	pet_label.anchor_top = 0.0
	pet_label.anchor_bottom = 1.0
	pet_placeholder.add_child(pet_label)
	
	game_canvas.add_child(pet_placeholder)
	current_pet = pet_placeholder
	
	print("Pet spawned: Egg stage")

# Button handlers (placeholder for now)
func _on_feed_button_pressed():
	print("Feed button pressed!")
	# TODO: Implement feeding logic

func _on_play_button_pressed():
	print("Play button pressed!")
	# TODO: Implement play logic

func _on_clean_button_pressed():
	print("Clean button pressed!")
	# TODO: Implement cleaning logic

func _process(delta):
	"""Main game loop"""
	if game_paused:
		return
	
	# TODO: Update pet stats, check for evolution, etc.
	pass