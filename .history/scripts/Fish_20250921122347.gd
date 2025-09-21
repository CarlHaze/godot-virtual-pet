extends Control

@export var speed: float = 100.0
@export var fish_textures: Array[Texture2D] = []

var direction: Vector2
var jiggle_time: float = 0.0
var jiggle_speed: float = 3.0
var jiggle_amount: float = 5.0
var original_y: float
var base_scale: Vector2
var base_position: Vector2
var has_entered_screen: bool = false  # Track if fish has entered visible area

var sprite: Sprite2D

func _ready():
    sprite = get_node("Fish")
    
    if not sprite:
        print("Error: Fish sprite node not found!")
        queue_free()
        return
    
    if fish_textures.size() > 0:
        var random_texture = fish_textures[randi() % fish_textures.size()]
        if random_texture:
            sprite.texture = random_texture
            print("Fish spawned with texture: ", random_texture.resource_path)
        else:
            queue_free()
            return
    else:
        print("Error: No fish textures assigned!")
        queue_free()
        return
    
    # Set random direction
    direction = Vector2(randf_range(0.8, 1.2), randf_range(-0.1, 0.1))
    if randf() > 0.5:
        direction.x *= -1
        sprite.flip_h = true
    
    original_y = position.y
    base_position = position
    
    var scale_factor = randf_range(0.7, 1.3)
    base_scale = Vector2(scale_factor, scale_factor)
    sprite.scale = base_scale
    
    jiggle_speed = randf_range(2.0, 4.0)
    jiggle_amount = randf_range(3.0, 8.0)
    speed = randf_range(60.0, 140.0)
    
    print("Fish initialized at position: ", position, " with direction: ", direction)

func _process(delta):
    if not sprite or not sprite.texture:
        return
    
    # Move the base position
    base_position += direction * speed * delta
    
    # Jiggle animation
    jiggle_time += delta * jiggle_speed
    var vertical_jiggle = sin(jiggle_time) * jiggle_amount
    var horizontal_jiggle = sin(jiggle_time * 2.0) * (jiggle_amount * 0.3)
    
    position.x = base_position.x + horizontal_jiggle
    position.y = base_position.y + vertical_jiggle
    
    sprite.rotation = sin(jiggle_time * 1.2) * 0.15
    var scale_breathing = 1.0 + sin(jiggle_time * 4.0) * 0.05
    sprite.scale = base_scale * scale_breathing
    
    # Check if fish has entered the visible screen area
    var cleanup_bounds: Vector2
    if get_parent() and get_parent().has_method("get_size"):
        cleanup_bounds = get_parent().size
    else:
        cleanup_bounds = get_viewport().size
    
    # Fish has entered screen if it's within the visible bounds
    if not has_entered_screen:
        if base_position.x > 0 and base_position.x < cleanup_bounds.x:
            has_entered_screen = true
            print("Fish entered screen at position: ", base_position.x)
    
    # Only remove fish after it has entered the screen AND then left it
    var sprite_width = sprite.texture.get_width()
    if has_entered_screen and (base_position.x < -sprite_width or base_position.x > cleanup_bounds.x + sprite_width):
        print("Fish removed - off screen at base position: ", base_position.x, " (bounds: 0 to ", cleanup_bounds.x, ")")
        queue_free()