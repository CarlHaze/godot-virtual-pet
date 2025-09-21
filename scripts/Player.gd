extends RigidBody2D

# Visual representation
@onready var sprite = $AnimatedSprite2D
@onready var collision = $CollisionShape2D

# Player properties
var is_swimming = true

func _ready():
	setup_player()
	
func setup_player():
	"""Initialize the player"""
	# Set up physics
	gravity_scale = 0  # We'll handle movement manually
	freeze = true  # Prevent physics simulation
	
	# Start swimming animation
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")
		print("Playing octopus idle/swimming animation")
	
	# Set up collision shape to match octopus size
	if collision and collision.shape:
		var shape = collision.shape as RectangleShape2D
		if shape:
			shape.size = Vector2(48, 48)  # Slightly smaller than 64x64 sprite for better gameplay

func _process(delta):
	"""Handle visual effects"""
	# Keep the swimming animation playing
	if sprite and not sprite.is_playing():
		sprite.play("idle")
	
	# Optional: Slight rotation based on movement for more dynamic feel
	# You can add this back if you want the octopus to tilt when moving

func collect_coin():
	"""Visual effect when collecting a coin"""
	# Quick scale up effect - works great with the octopus sprite
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.2, 1.2), 0.1)
	tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.1)

func hit_wall():
	"""Visual effect when hitting a wall"""
	# Flash effect - tint the octopus red briefly
	var original_color = sprite.modulate
	sprite.modulate = Color(1.5, 0.5, 0.5, 1.0)  # Reddish tint
	
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", original_color, 0.3)
