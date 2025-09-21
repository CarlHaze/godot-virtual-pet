extends Control

@onready var name_input = $CenterContainer/VBoxContainer/NameContainer/NameInput
@onready var random_button = $CenterContainer/VBoxContainer/ButtonContainer/RandomButton
@onready var confirm_button = $CenterContainer/VBoxContainer/ButtonContainer/ConfirmButton

var pet_names = ["Bubbles", "Squish", "Inky", "Neptune", "Coral", "Splash", "Tentacle", "Ocean", "Kraken", "Aqua"]

signal pet_named(pet_name: String)

func _ready():
	# Connect button signals
	random_button.pressed.connect(_on_random_pressed)
	confirm_button.pressed.connect(_on_confirm_pressed)
	name_input.text_submitted.connect(_on_name_submitted)
	
	# Set default random name
	_on_random_pressed()
	
	# Focus the name input
	name_input.grab_focus()
	
	print("Pet naming screen ready")

func _on_random_pressed():
	"""Generate a random pet name"""
	var random_name = pet_names[randi() % pet_names.size()]
	name_input.text = random_name
	print("Generated random name: ", random_name)

func _on_confirm_pressed():
	"""Confirm the pet name and start the main game"""
	var pet_name = name_input.text.strip_edges()
	
	# Validate name
	if pet_name.length() == 0:
		print("Empty name, generating random name")
		_on_random_pressed()
		pet_name = name_input.text.strip_edges()
	elif pet_name.length() > 15:
		print("Name too long, trimming to 15 characters")
		pet_name = pet_name.substr(0, 15)
		name_input.text = pet_name
	
	print("Confirming pet name: ", pet_name)
	emit_signal("pet_named", pet_name)

func _on_name_submitted(_text: String):
	"""Handle enter key being pressed in the name input"""
	_on_confirm_pressed()

func _input(event):
	"""Handle keyboard shortcuts"""
	if event.is_action_pressed("ui_accept"):
		_on_confirm_pressed()
	elif event.is_action_pressed("ui_cancel"):
		_on_random_pressed()