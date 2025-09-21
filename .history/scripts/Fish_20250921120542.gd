extends Control

@export var speed: float = 100.0
@export var fish_textures: Array[Texture2D] = []

var direction: Vector2
var jiggle_time: float = 0.0
var jiggle_speed: float = 3.0
var jiggle_amount: float = 5.0
var original_y: float

@onready var sprite = $Sprite2D

func _ready():
    # Randomly select a fish sprite
    if fish_textures.size() > 0:
        sprite.texture = fish_textures[randi() % fish_textures.size()]
    
    # Set random direction (mostly horizontal with slight vertical drift)
    direction = Vector2(randf_range(0.8, 1.2), randf_range(-0.1, 0.1))
    if randf() > 0.5:  # 50% chance to go left instead
        direction.x *= -1
        sprite.flip_h = true
    
    # Store original Y for jiggle reference
    original_y = position.y
    
    # Random size variation
    var scale_factor = randf_range(0.7, 1.3)
    sprite.scale = Vector2(scale_factor, scale_factor)

func _process(delta):
    # Move fish
    position += direction * speed * delta
    
    # Add jiggle animation
    jiggle_time += delta * jiggle_speed
    var jiggle_offset = sin(jiggle_time) * jiggle_amount
    position.y = original_y + jiggle_offset
    original_y += direction.y * speed * delta  # Update base Y position
    
    # Optional: slight rotation jiggle
    sprite.rotation = sin(jiggle_time * 1.5) * 0.1
    
    # Remove when off-screen
    var viewport_size = get_viewport().size
    if position.x < -sprite.texture.get_width() or position.x > viewport_size.x + sprite.texture.get_width():
        queue_free()