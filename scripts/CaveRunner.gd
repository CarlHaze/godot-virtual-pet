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
var cave_top_points = []
var cave_bottom_points = []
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
	noise.frequency = 0.02  # Higher frequency for more variation
	noise.noise_type = FastNoiseLite.TYPE_PERLIN

func generate_initial_cave():
	"""Generate the initial cave segments"""
	for i in range(40):
		var x = i * 25
		generate_tunnel_points(x)
	build_tunnel_walls()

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

func generate_tunnel_points(x_position: float):
	"""Generate tunnel top and bottom points with real obstacles"""
	# Create dramatic terrain with obstacles
	var terrain_noise = noise.get_noise_1d(x_position * 0.02)
	var obstacle_noise = noise.get_noise_1d(x_position * 0.05 + 1000)

	# Base tunnel center that moves up and down dramatically
	var center_y = CAVE_HEIGHT / 2 + terrain_noise * 100

	# Variable opening size
	var size_noise = noise.get_noise_1d(x_position * 0.03 + 2000)
	var opening_height = MIN_OPENING + (size_noise + 1.0) * 0.5 * (MAX_OPENING - MIN_OPENING)

	# Create obstacles by making the tunnel zigzag or have bumps
	if obstacle_noise > 0.5:
		# Create ceiling obstacles (stalactites)
		var obstacle_height = (obstacle_noise - 0.5) * 60
		opening_height -= obstacle_height
		center_y += obstacle_height * 0.3  # Shift tunnel down slightly
	elif obstacle_noise < -0.5:
		# Create floor obstacles (stalagmites)
		var obstacle_height = (-obstacle_noise - 0.5) * 60
		opening_height -= obstacle_height
		center_y -= obstacle_height * 0.3  # Shift tunnel up slightly

	# Ensure minimum opening and keep on screen
	opening_height = max(opening_height, 80)  # Minimum playable space
	center_y = clamp(center_y, opening_height/2 + 20, CAVE_HEIGHT - opening_height/2 - 20)

	# Calculate top and bottom points
	var top_y = center_y - opening_height / 2
	var bottom_y = center_y + opening_height / 2

	# Store points for wall building
	cave_top_points.append(Vector2(x_position, top_y))
	cave_bottom_points.append(Vector2(x_position, bottom_y))

	# Always try to spawn coins in safe spots
	if randf() < COIN_SPAWN_CHANCE:
		spawn_coin(Vector2(x_position, center_y))

	last_cave_x = x_position

func build_tunnel_walls():
	"""Build continuous tunnel walls from points"""
	# Clear existing walls
	for segment in cave_segments:
		if is_instance_valid(segment):
			segment.queue_free()
	cave_segments.clear()
	
	# Build top wall
	if cave_top_points.size() > 1:
		create_tunnel_wall(cave_top_points, true)
	
	# Build bottom wall  
	if cave_bottom_points.size() > 1:
		create_tunnel_wall(cave_bottom_points, false)

func create_tunnel_wall(points: Array, is_top: bool):
	"""Create a continuous wall from points"""
	for i in range(points.size() - 1):
		var start_point = points[i]
		var end_point = points[i + 1]
		
		# Create wall segment between points
		var wall_segment = create_wall_between_points(start_point, end_point, is_top)
		cave_container.add_child(wall_segment)
		cave_segments.append(wall_segment)

func create_wall_between_points(start: Vector2, end: Vector2, is_top: bool) -> Polygon2D:
	"""Create a wall segment between two points"""
	var wall = Polygon2D.new()
	wall.color = Color(0.3, 0.2, 0.1)  # Brown cave color
	
	var points = PackedVector2Array()
	
	if is_top:
		# Top wall extends from tunnel ceiling to screen top
		points.append(Vector2(start.x, 0))
		points.append(Vector2(end.x, 0))
		points.append(Vector2(end.x, end.y))
		points.append(Vector2(start.x, start.y))
	else:
		# Bottom wall extends from tunnel floor to screen bottom
		points.append(Vector2(start.x, start.y))
		points.append(Vector2(end.x, end.y))
		points.append(Vector2(end.x, CAVE_HEIGHT))
		points.append(Vector2(start.x, CAVE_HEIGHT))
	
	wall.polygon = points
	
	# Add collision using Area2D for detection
	var area = Area2D.new()
	var collision = CollisionShape2D.new()
	var shape = ConvexPolygonShape2D.new()
	shape.points = points
	collision.shape = shape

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
	var points_before = cave_top_points.size()

	while last_cave_x < player.position.x + CAVE_WIDTH * 2:
		generate_tunnel_points(last_cave_x + 25)

	# Rebuild walls if we added new points
	var points_after = cave_top_points.size()
	if points_after > points_before:
		build_tunnel_walls()

func cleanup_old_segments():
	"""Remove cave segments and coins that are off-screen"""
	# Clean up cave segments
	for i in range(cave_segments.size() - 1, -1, -1):
		var segment = cave_segments[i]
		if segment is Polygon2D:
			# Get the rightmost x position from the polygon points
			var rightmost_x = -999999
			for point in segment.polygon:
				rightmost_x = max(rightmost_x, segment.position.x + point.x)

			if rightmost_x < -100:
				segment.queue_free()
				cave_segments.remove_at(i)
		else:
			# Fallback for other segment types
			if segment.position.x < -100:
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
