extends Control
class_name CaveRunner

# Game settings
const SCROLL_SPEED = 150.0
const PLAYER_SPEED = 200.0
const CAVE_WIDTH = 480
const CAVE_HEIGHT = 320
const MIN_OPENING = 120
const MAX_OPENING = 180
const COIN_SPAWN_CHANCE = 0.3

# Node references
@onready var player = $GameArea/Player
@onready var cave_container = $GameArea/CaveContainer
@onready var coins_container = $GameArea/CoinsContainer
@onready var ui = $UI
@onready var score_label = $UI/HBoxContainer/ScoreLabel
@onready var game_over_panel = $GameOverUI/GameOverPanel
@onready var restart_button = $GameOverUI/GameOverPanel/ButtonContainer/RestartButton
@onready var menu_button = $GameOverUI/GameOverPanel/ButtonContainer/MenuButton

# Game state
var score = 0
var is_game_over = false
var cave_segments = []
var coins = []
var last_cave_x = 0

# Cave generation
var cave_top_height = CAVE_HEIGHT / 2 - MIN_OPENING / 2
var cave_bottom_height = CAVE_HEIGHT / 2 + MIN_OPENING / 2
var noise: FastNoiseLite

func _ready():
	setup_game()
	setup_noise()
	generate_initial_cave()
	connect_buttons()
	
func connect_buttons():
	"""Connect button signals"""
	if restart_button:
		restart_button.pressed.connect(_on_restart_button_pressed)
		print("Restart button connected")
	
	if menu_button:
		menu_button.pressed.connect(_on_menu_button_pressed)
		print("Menu button connected")
	
func setup_game():
	"""Initialize the game"""
	score = 0
	is_game_over = false
	update_score_display()
	
	# Position player
	player.position = Vector2(100, CAVE_HEIGHT / 2)
	
	# Hide game over panel
	game_over_panel.visible = false
	
func setup_noise():
	"""Setup noise for cave generation"""
	noise = FastNoiseLite.new()
	noise.seed = randi()
	noise.frequency = 0.01
	noise.noise_type = FastNoiseLite.TYPE_PERLIN

func generate_initial_cave():
	"""Generate the initial cave segments"""
	for i in range(20):
		generate_cave_segment(i * 25)

func _process(delta):
	if is_game_over:
		return
		
	# Scroll the world
	scroll_world(delta)
	
	# Handle player input
	handle_player_movement(delta)
	
	# Check collisions
	check_collisions()
	
	# Update cave generation
	update_cave_generation()
	
	# Clean up old segments
	cleanup_old_segments()

func scroll_world(delta):
	"""Scroll all game elements to the left"""
	var scroll_distance = SCROLL_SPEED * delta
	
	# Scroll cave segments
	for segment in cave_segments:
		segment.position.x -= scroll_distance
		
	# Scroll coins
	for coin in coins:
		coin.position.x -= scroll_distance

func handle_player_movement(delta):
	"""Handle player movement with keyboard input"""
	var movement = Vector2.ZERO
	
	if Input.is_action_pressed("ui_up"):
		movement.y -= 1
	if Input.is_action_pressed("ui_down"):
		movement.y += 1
	if Input.is_action_pressed("ui_left"):
		movement.x -= 1
	if Input.is_action_pressed("ui_right"):
		movement.x += 1
		
	# Normalize diagonal movement
	if movement.length() > 0:
		movement = movement.normalized()
		
	# Apply movement
	player.position += movement * PLAYER_SPEED * delta
	
	# Keep player within bounds
	player.position.x = clamp(player.position.x, 20, CAVE_WIDTH - 20)
	player.position.y = clamp(player.position.y, 20, CAVE_HEIGHT - 20)

func generate_cave_segment(x_position: float):
	"""Generate a new cave segment at the given x position"""
	var segment_width = 30  # Smaller segments for better continuity

	# Use noise to vary cave opening
	var noise_value = noise.get_noise_1d(x_position * 0.01)  # Scale noise input
	var opening_height = MIN_OPENING + (noise_value + 1.0) * 0.5 * (MAX_OPENING - MIN_OPENING)

	# Smooth transition from previous segment
	var target_center = CAVE_HEIGHT / 2 + noise.get_noise_1d(x_position * 0.005) * 40  # Reduced multiplier

	# Ensure we don't go too far from center
	target_center = clamp(target_center, opening_height/2 + 20, CAVE_HEIGHT - opening_height/2 - 20)

	# Create top wall
	var top_wall = create_wall_segment(
		Vector2(x_position, 0),
		Vector2(segment_width, target_center - opening_height / 2)
	)
	cave_container.add_child(top_wall)
	cave_segments.append(top_wall)

	# Create bottom wall
	var bottom_wall = create_wall_segment(
		Vector2(x_position, target_center + opening_height / 2),
		Vector2(segment_width, CAVE_HEIGHT - (target_center + opening_height / 2))
	)
	cave_container.add_child(bottom_wall)
	cave_segments.append(bottom_wall)

	# Maybe spawn a coin
	if randf() < COIN_SPAWN_CHANCE:
		spawn_coin(Vector2(x_position + 15, target_center))

	last_cave_x = x_position

func create_wall_segment(pos: Vector2, size: Vector2) -> ColorRect:
	"""Create a wall segment using a ColorRect"""
	var wall = ColorRect.new()
	wall.position = pos
	wall.size = size
	wall.color = Color(0.3, 0.2, 0.1)  # Brown cave color
	
	# Add collision area
	var area = Area2D.new()
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	collision.position = size / 2  # Center the collision
	
	area.add_child(collision)
	wall.add_child(area)
	
	# Connect collision signal
	area.body_entered.connect(_on_wall_hit)
	area.area_entered.connect(_on_wall_hit_area)
	
	return wall

func spawn_coin(pos: Vector2):
	"""Spawn a coin at the given position"""
	var coin = create_coin(pos)
	coins_container.add_child(coin)
	coins.append(coin)

func create_coin(pos: Vector2) -> Control:
	"""Create a coin collectible"""
	var coin = Control.new()
	coin.position = pos
	
	# Visual representation
	var visual = ColorRect.new()
	visual.size = Vector2(16, 16)
	visual.position = Vector2(-8, -8)  # Center the visual
	visual.color = Color.YELLOW
	coin.add_child(visual)
	
	# Collision area
	var area = Area2D.new()
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 12
	collision.shape = shape
	
	area.add_child(collision)
	coin.add_child(area)
	
	# Connect collection signal with coin reference
	area.body_entered.connect(_on_coin_collected.bind(coin))
	area.area_entered.connect(_on_coin_collected_area.bind(coin))
	
	return coin

func update_cave_generation():
	"""Generate new cave segments as needed"""
	while last_cave_x < player.position.x + CAVE_WIDTH * 2:
		generate_cave_segment(last_cave_x + 25)

func cleanup_old_segments():
	"""Remove cave segments and coins that are off-screen"""
	# Clean up cave segments
	for i in range(cave_segments.size() - 1, -1, -1):
		var segment = cave_segments[i]
		if segment.position.x + segment.size.x < -100:
			segment.queue_free()
			cave_segments.remove_at(i)
	
	# Clean up coins
	for i in range(coins.size() - 1, -1, -1):
		var coin = coins[i]
		if coin.position.x < -50:
			coin.queue_free()
			coins.remove_at(i)

func check_collisions():
	"""Check for wall collisions (simple bounds checking)"""
	# Check if player is outside safe area
	if player.position.y < 10 or player.position.y > CAVE_HEIGHT - 10:
		game_over()

func _on_wall_hit(body):
	"""Handle wall collision"""
	if body == player:
		game_over()

func _on_wall_hit_area(area):
	"""Handle wall collision with area"""
	if area.get_parent() == player:
		game_over()

func _on_coin_collected(body, coin):
	"""Handle coin collection"""
	if body == player:
		collect_coin_effect(coin)

func _on_coin_collected_area(area, coin):
	"""Handle coin collection with area"""
	if area.get_parent() == player:
		collect_coin_effect(coin)

func collect_coin_effect(coin):
	"""Handle coin collection effects"""
	if not coin:
		return

	score += 10
	update_score_display()

	# Remove from coins array
	var coin_index = coins.find(coin)
	if coin_index != -1:
		coins.remove_at(coin_index)

	# Remove from scene
	coin.queue_free()
	print("Coin collected! Score: ", score)

func update_score_display():
	"""Update the score display"""
	score_label.text = "Score: " + str(score)

func game_over():
	"""Handle game over"""
	if is_game_over:
		return
		
	is_game_over = true
	game_over_panel.visible = true
	
	# Update final score
	var final_score_label = game_over_panel.get_node("VBoxContainer/FinalScoreLabel")
	if final_score_label:
		final_score_label.text = "Final Score: " + str(score)

func restart_game():
	"""Restart the game"""
	# Clear existing elements
	for segment in cave_segments:
		segment.queue_free()
	cave_segments.clear()
	
	for coin in coins:
		coin.queue_free()
	coins.clear()
	
	# Reset state
	last_cave_x = 0
	setup_game()
	generate_initial_cave()

func _on_restart_button_pressed():
	"""Handle restart button press"""
	restart_game()

func _on_menu_button_pressed():
	"""Handle menu button press - return to main game"""
	print("Menu button pressed - returning to main game")
	# Return to your main pet game scene
	get_tree().change_scene_to_file("res://scenes/main/main.tscn")