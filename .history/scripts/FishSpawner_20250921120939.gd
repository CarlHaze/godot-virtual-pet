extends Node

@export var fish_scene: PackedScene
@export var spawn_interval_min: float = 2.0
@export var spawn_interval_max: float = 8.0
@export var fish_textures: Array[Texture2D] = []
@export var background_node: Control  # Assign your background in inspector
@export var max_fish: int = 5  # Maximum number of fish on screen

@onready var timer = $Timer
var current_fish_count: int = 0

func _ready():
    timer.connect("timeout", _spawn_fish)
    _set_random_timer()

func _spawn_fish():
    # Don't spawn if we have too many fish
    if current_fish_count >= max_fish:
        _set_random_timer()
        return
    
    var fish = fish_scene.instantiate()
    
    # Random spawn position
    var viewport_size = get_viewport().size
    var spawn_side = randi() % 2
    var spawn_pos: Vector2
    
    if spawn_side == 0:  # Left side
        spawn_pos = Vector2(-100, randf_range(100, viewport_size.y - 100))
    else:  # Right side
        spawn_pos = Vector2(viewport_size.x + 100, randf_range(100, viewport_size.y - 100))
    
    fish.position = spawn_pos
    fish.fish_textures = fish_textures
    
    # Connect to fish's tree_exited signal to track count
    fish.connect("tree_exited", _on_fish_removed)
    
    # Add to background or main scene
    if background_node:
        background_node.add_child(fish)
    else:
        get_tree().current_scene.add_child(fish)
    
    current_fish_count += 1
    _set_random_timer()

func _on_fish_removed():
    current_fish_count -= 1

func _set_random_timer():
    timer.wait_time = randf_range(spawn_interval_min, spawn_interval_max)
    timer.start()

# Optional: Manual spawn function for testing
func spawn_fish_now():
    _spawn_fish()