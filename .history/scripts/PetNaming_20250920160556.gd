extends Control

@onready var name_input = $CenterContainer/VBoxContainer/NameContainer/NameInput
@onready var random_button = $CenterContainer/VBoxContainer/ButtonContainer/RandomButton
@onready var confirm_button = $CenterContainer/VBoxContainer/ButtonContainer/ConfirmButton
@onready var pet_sprite = $CenterContainer/VBoxContainer/PetPreview/PetSprite

var pet_names = ["Bubbles", "Squish", "Inky", "Neptune", "Coral", "Splash", "Tentacle", "Ocean"]

signal pet_named(pet_name: String)

func _ready():
    random_button.pressed.connect(_on_random_pressed)
    confirm_button.pressed.connect(_on_confirm_pressed)
    name_input.text_submitted.connect(_on_name_submitted)
    
    # Set default random name
    _on_random_pressed()

func _on_random_pressed():
    var random_name = pet_names[randi() % pet_names.size()]
    name_input.text = random_name

func _on_confirm_pressed():
    var pet_name = name_input.text.strip_edges()
    if pet_name.length() > 0:
        emit_signal("pet_named", pet_name)
    else:
        # Show error or use random name
        _on_random_pressed()
        emit_signal("pet_named", name_input.text)

func _on_name_submitted(_text: String):
    _on_confirm_pressed()