extends Node

@export var fish_scene: PackedScene
@export var spawn_interval_min: float = 2.0
@export var spawn_interval_max: float = 8.0
@export var fish_textures: Array[Texture2D] = []
@export var background_node: Control
@export var max_concurrent_fish: int = 8
@export var spawn_enabled: bool = true

@onready var timer = $Timer
var current_fish_count: int = 0

func _ready():
    timer.connect("timeout", _spawn_fish)
    _set_random_timer()
    
    if not background_node:
        print("ERROR: Background node not assigned to FishSpawner!")

func _spawn_fish():
    # Only spawn if enabled and under the concurrent limit
    if not spawn_enabled or current_fish_count >= max_concurrent_fish or not background_node:
        _set_random_timer()
        return
    
    var fish = fish_scene.instantiate()
    
    var game_area_size = background_node.size
    var spawn_side = randi() % 2
    var spawn_pos: Vector2
    var spawn_y = randf_range(50, game_area_size.y - 50)
    
    if spawn_side == 0:
        spawn_pos = Vector2(-100, spawn_y)
    else:
        spawn_pos = Vector2(game_area_size.x + 100, spawn_y)
    
    fish.position = spawn_pos
    fish.fish_textures = fish_textures
    fish.connect("tree_exited", _on_fish_removed)
    
    background_node.add_child(fish)
    print("Fish spawned at: ", spawn_pos, " (Total: ", current_fish_count + 1, ")")
    
    current_fish_count += 1
    _set_random_timer()

func _on_fish_removed():
    current_fish_count -= 1
    print("Fish removed. Current count: ", current_fish_count)

func _set_random_timer():
    if spawn_enabled:
        timer.wait_time = randf_range(spawn_interval_min, spawn_interval_max)
        timer.start()

# Functions to control spawning
func enable_spawning():
    spawn_enabled = true
    _set_random_timer()
    print("Fish spawning enabled")

func disable_spawning():
    spawn_enabled = false
    timer.stop()
    print("Fish spawning disabled")

func toggle_spawning():
    if spawn_enabled:
        disable_spawning()
    else:
        enable_spawning()

# Remove all current fish
func clear_all_fish():
    for child in background_node.get_children():
        if child.has_method("queue_free"):
            child.queue_free()
    current_fish_count = 0
    print("All fish cleared")

# Debug function to check actual fish count
func debug_fish_count():
    var actual_count = background_node.get_child_count()
    print("Tracked fish: ", current_fish_count, " | Actual children: ", actual_count)
    return actual_count