extends Node

@export var fish_scene: PackedScene
@export var spawn_interval_min: float = 2.0
@export var spawn_interval_max: float = 8.0
@export var fish_textures: Array[Texture2D] = []
@export var background_node: Control  # Assign your background in inspector

@onready var timer = $Timer

func _ready():
    timer.connect("timeout", _spawn_fish)
    _set_random_timer()

func _spawn_fish():
    var fish = fish_scene.instantiate()
    
    # Random spawn position
    var viewport_size = get_viewport().size
    var spawn_side = randi() % 2
    var spawn_pos: Vector2
    
    if spawn_side == 0:  # Left side
        spawn_pos = Vector2(-100, randf_range(50, viewport_size.y - 50))
    else:  # Right side
        spawn_pos = Vector2(viewport_size.x + 100, randf_range(50, viewport_size.y - 50))
    
    fish.position = spawn_pos
    fish.fish_textures = fish_textures
    
    # Add to background or main scene
    if background_node:
        background_node.add_child(fish)
    else:
        get_tree().current_scene.add_child(fish)
    
    _set_random_timer()

func _set_random_timer():
    timer.wait_time = randf_range(spawn_interval_min, spawn_interval_max)
    timer.start()