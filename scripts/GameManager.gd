extends Node

# Main game controller - manages the pet simulation

# Canvas settings
const CANVAS_WIDTH = 480
const CANVAS_HEIGHT = 320

# Node references
@onready var game_canvas = $"../GameCanvas"
@onready var background = $"../GameCanvas/Background"
@onready var game_ui = $"../GameUI"
@onready var bottom_bar = $"../GameUI/BottomBar"

# Game state
var current_pet = null
var game_paused = false
var pet_name_override = ""

func _ready():
	print("Virtual Pet Game Starting...")
	if should_show_naming_screen():
		show_pet_naming_screen()
	else:
		start_main_game()

func should_show_naming_screen():
	"""Check if we should show the naming screen"""
	return true  # Show naming screen first

func show_pet_naming_screen():
	"""Show pet naming screen"""
	# Hide the main game UI initially
	game_canvas.visible = false
	game_ui.visible = false
	
	var naming_scene = load("res://scenes/screens/PetNaming.tscn")
	var naming_instance = naming_scene.instantiate()
	naming_instance.pet_named.connect(_on_pet_named)
	
	# Add naming screen to main scene
	get_parent().add_child.call_deferred(naming_instance)
	
	print("Pet naming screen shown")

func _on_pet_named(pet_name: String):
	"""Handle pet being named"""
	print("Pet named: ", pet_name)
	pet_name_override = pet_name
	
	# Remove the naming screen
	var naming_screen = get_parent().get_node("PetNaming")
	if naming_screen:
		naming_screen.queue_free()
	
	# Show main game UI
	game_canvas.visible = true
	game_ui.visible = true
	
	# Start the main game with the chosen name
	start_main_game_with_name(pet_name)

func start_main_game():
	"""Start the main game without custom name"""
	setup_canvas()
	setup_ui()
	spawn_initial_pet()

func start_main_game_with_name(pet_name: String):
	"""Start the main game with custom pet name"""
	pet_name_override = pet_name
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
	game_canvas.offset_left = -CANVAS_WIDTH / 2.0
	game_canvas.offset_right = CANVAS_WIDTH / 2.0
	game_canvas.offset_top = -CANVAS_HEIGHT / 2.0
	game_canvas.offset_bottom = CANVAS_HEIGHT / 2.0
	
	# Style the background
	background.color = Color("#006b94")  # Light blue
	print("Canvas setup complete: ", CANVAS_WIDTH, "x", CANVAS_HEIGHT)

func setup_ui():
	"""Configure the UI overlay"""
	# Connect to manually created buttons in the scene
	var feed_button = bottom_bar.get_node_or_null("ButtonContainer/FeedButton")
	var play_button = bottom_bar.get_node_or_null("ButtonContainer/PlayButton") 
	var clean_button = bottom_bar.get_node_or_null("ButtonContainer/CleanButton")
	
	if feed_button:
		feed_button.pressed.connect(_on_feed_button_pressed)
		print("Connected Feed button")
	else:
		print("ERROR: FeedButton not found at ButtonContainer/FeedButton")
		
	if play_button:
		play_button.pressed.connect(_on_play_button_pressed)
		print("Connected Play button")
	else:
		print("ERROR: PlayButton not found at ButtonContainer/PlayButton")
		
	if clean_button:
		clean_button.pressed.connect(_on_clean_button_pressed)
		print("Connected Clean button")
	else:
		print("ERROR: CleanButton not found at ButtonContainer/CleanButton")
	
	print("UI setup complete - connected to manual buttons")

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
	"""Create the initial pet using the Pet scene"""
	# Load and instantiate the Pet scene
	var pet_scene = load("res://scenes/pet/Pet.tscn")
	var pet_instance = pet_scene.instantiate()
	
	# Position in center of canvas (sprite should be set to "centered" in Pet scene)
	pet_instance.position = Vector2(CANVAS_WIDTH / 2.0, CANVAS_HEIGHT / 2.0)
	
	# Connect pet signals (only if Pet script is attached)
	if pet_instance.has_signal("pet_clicked"):
		pet_instance.pet_clicked.connect(_on_pet_clicked)
		pet_instance.pet_fed.connect(_on_pet_fed)
		pet_instance.pet_played_with.connect(_on_pet_played_with) 
		pet_instance.pet_cleaned.connect(_on_pet_cleaned)
		pet_instance.stats_changed.connect(_on_pet_stats_changed)
		print("Pet signals connected")
	else:
		print("Pet script not attached - signals not available")
	
	# Add to canvas
	game_canvas.add_child(pet_instance)
	current_pet = pet_instance
	
	# Set custom name if provided
	if pet_name_override != "":
		current_pet.pet_name = pet_name_override
	
	# Set canvas bounds for movement
	var canvas_rect = Rect2(0, 0, CANVAS_WIDTH, CANVAS_HEIGHT)
	current_pet.set_canvas_bounds(canvas_rect)
	
	print("Pet spawned")
	
	# Force update status display immediately after pet is fully initialized
	await get_tree().process_frame  # Wait one frame for everything to initialize
	if current_pet:
		print("Pet name after initialization: ", current_pet.get_pet_name())
	update_status_display()

# Pet interaction handlers
func _on_pet_clicked():
	"""Handle pet being clicked directly"""
	print("Pet says hello!")

func _on_pet_fed():
	"""Handle pet being fed"""
	print("Pet fed - updating status display")
	update_status_display()

func _on_pet_played_with():
	"""Handle playing with pet"""
	print("Pet played with - updating status display")
	update_status_display()

func _on_pet_cleaned():
	"""Handle pet being cleaned"""
	print("Pet cleaned - updating status display")
	update_status_display()

func _on_pet_stats_changed():
	"""Handle pet stats changing over time"""
	update_status_display()

func update_status_display():
	"""Update the top status bar"""
	var status_display = game_ui.get_node("StatusDisplay") as StatusDisplay
	if current_pet and status_display:
		# Get all pet values
		var pet_name = current_pet.get_pet_name()
		var pet_happiness = current_pet.get_happiness()
		var pet_hunger = current_pet.get_hunger()
		var pet_boredom = current_pet.get_boredom()
		var pet_age = current_pet.get_age_hours()
		var pet_dirt = current_pet.get_dirt_level()

		print("Updating status - Name: '", pet_name, "', Happiness: ", pet_happiness, ", Hunger: ", pet_hunger, ", Boredom: ", pet_boredom, ", Age: ", pet_age, ", Dirt: ", pet_dirt)

		# Update all values
		status_display.update_pet_name(pet_name)
		status_display.update_happiness(pet_happiness)
		status_display.update_hunger(pet_hunger)
		status_display.update_boredom(pet_boredom)
		status_display.update_age(pet_age)
		status_display.update_dirt_level(pet_dirt)

		print("Status display updated successfully!")

# Button handlers - now delegate to Pet scene
func _on_feed_button_pressed():
	print("Feed button pressed!")
	if current_pet:
		current_pet.feed_pet()

func _on_play_button_pressed():
	print("Play button pressed!")
	if current_pet:
		current_pet.play_with_pet()

func _on_clean_button_pressed():
	print("Clean button pressed!")
	if current_pet:
		current_pet.clean_pet()

func _process(_delta):
	"""Main game loop"""
	if game_paused:
		return
	
	# TODO: Update pet stats, check for evolution, etc.
	pass