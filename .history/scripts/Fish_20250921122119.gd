extends Control

@export var speed: float = 100.0
@export var fish_textures: Array[Texture2D] = []

var direction: Vector2
var jiggle_time: float = 0.0
var jiggle_speed: float = 3.0
var jiggle_amount: float = 5.0
var original_y: float
var base_scale: Vector2
var base_position: Vector2  # Track the actual movement position

var sprite: Sprite2D

func _ready():
    # Get the sprite node by its actual name "Fish"
    sprite = get_node("Fish")
    
    # Check if sprite node exists
    if not sprite:
        print("Error: Fish sprite node not found!")
        print("Available children: ")
        for child in get_children():
            print("  - ", child.name, " (", child.get_class(), ")")
        queue_free()
        return
    
    # Check if we have textures and randomly select one
    if fish_textures.size() > 0:
        var random_texture = fish_textures[randi() % fish_textures.size()]
        if random_texture:
            sprite.texture = random_texture
            print("Fish spawned with texture: ", random_texture.resource_path)
        else:
            print("Error: Invalid texture in fish_textures array!")
            queue_free()
            return
    else:
        print("Error: No fish textures assigned!")
        queue_free()
        return
    
    # Set random direction (mostly horizontal with slight vertical drift)
    direction = Vector2(randf_range(0.8, 1.2), randf_range(-0.1, 0.1))
    if randf() > 0.5:  # 50% chance to go left instead
        direction.x *= -1
        sprite.flip_h = true
    
    # Store original positions for jiggle reference
    original_y = position.y
    base_position = position
    
    # Random size variation
    var scale_factor = randf_range(0.7, 1.3)
    base_scale = Vector2(scale_factor, scale_factor)
    sprite.scale = base_scale
    
    # Random jiggle characteristics
    jiggle_speed = randf_range(2.0, 4.0)
    jiggle_amount = randf_range(3.0, 8.0)
    
    # Random speed variation
    speed = randf_range(60.0, 140.0)
    
    print("Fish initialized at position: ", position)

func _process(delta):
    # Safety check
    if not sprite or not sprite.texture:
        return
    
    # Move the base position (this is the actual movement)
    base_position += direction * speed * delta
    
    # Enhanced jiggle animation (visual effects only)
    jiggle_time += delta * jiggle_speed
    
    # Calculate jiggle offsets
    var vertical_jiggle = sin(jiggle_time) * jiggle_amount
    var horizontal_jiggle = sin(jiggle_time * 2.0) * (jiggle_amount * 0.3)
    
    # Apply base position + jiggle offsets to actual position
    position.x = base_position.x + horizontal_jiggle
    position.y = base_position.y + vertical_jiggle
    
    # Swimming rotation (fish tilting as it swims)
    sprite.rotation = sin(jiggle_time * 1.2) * 0.15
    
    # Scale breathing effect (subtle size pulsing)
    var scale_breathing = 1.0 + sin(jiggle_time * 4.0) * 0.05
    sprite.scale = base_scale * scale_breathing
    
    # Remove when off-screen - use base_position for cleanup check (not jiggled position)
    var cleanup_bounds: Vector2
    if get_parent() and get_parent().has_method("get_size"):
        cleanup_bounds = get_parent().size
    else:
        cleanup_bounds = get_viewport().size
    
    var sprite_width = sprite.texture.get_width()
    if base_position.x < -sprite_width or base_position.x > cleanup_bounds.x + sprite_width:
        print("Fish removed - off screen at base position: ", base_position.x, " (bounds: 0 to ", cleanup_bounds.x, ")")
        queue_free()