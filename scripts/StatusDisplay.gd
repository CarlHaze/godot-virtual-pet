extends Control
class_name StatusDisplay

# Current stat values (0-100 scale except age)
var current_pet_name: String = "Unknown Pet"
var current_happiness: int = 100
var current_hunger: int = 100
var current_boredom: int = 0
var current_age_hours: int = 0
var current_dirt_level: int = 0

func _ready():
	update_all_displays()

func update_all_displays():
	"""Update all status displays with current values"""
	update_pet_name(current_pet_name)
	update_happiness(current_happiness)
	update_hunger(current_hunger)
	update_boredom(current_boredom)
	update_age(current_age_hours)
	update_dirt_level(current_dirt_level)

# Individual update functions
func update_pet_name(pet_name: String):
	"""Update the pet name display"""
	current_pet_name = pet_name
	var label = get_node_or_null("HBoxContainer/PetNameLabel")
	if label:
		label.text = pet_name
		print("Updated pet name to: ", pet_name)
	else:
		print("ERROR: PetNameLabel not found!")

func update_happiness(value: int):
	"""Update happiness display (0-100)"""
	current_happiness = clamp(value, 0, 100)
	var label = get_node_or_null("HBoxContainer/HappinessContainer/HappinessValue")
	if label:
		label.text = str(current_happiness)
		# Change color based on value
		if current_happiness >= 80:
			label.modulate = Color.GREEN
		elif current_happiness >= 50:
			label.modulate = Color.YELLOW
		else:
			label.modulate = Color.RED
		print("Updated happiness to: ", current_happiness)
	else:
		print("ERROR: HappinessValue not found!")

func update_hunger(value: int):
	"""Update hunger display (0-100, where 100 = full, 0 = starving)"""
	current_hunger = clamp(value, 0, 100)
	var label = get_node_or_null("HBoxContainer/HungerContainer/HungerValue")
	if label:
		label.text = str(current_hunger)
		# Change color based on value (opposite of happiness - low hunger is bad)
		if current_hunger >= 80:
			label.modulate = Color.GREEN
		elif current_hunger >= 30:
			label.modulate = Color.YELLOW
		else:
			label.modulate = Color.RED
		print("Updated hunger to: ", current_hunger)
	else:
		print("ERROR: HungerValue not found!")

func update_boredom(value: int):
	"""Update boredom display (0-100, where 0 = entertained, 100 = very bored)"""
	current_boredom = clamp(value, 0, 100)
	var label = get_node_or_null("HBoxContainer/BoredomContainer/BoredomValue")
	if label:
		label.text = str(current_boredom)
		# Change color based on value (high boredom is bad)
		if current_boredom <= 20:
			label.modulate = Color.GREEN
		elif current_boredom <= 60:
			label.modulate = Color.YELLOW
		else:
			label.modulate = Color.RED
		print("Updated boredom to: ", current_boredom)
	else:
		print("ERROR: BoredomValue not found!")

func update_age(hours: int):
	"""Update age display"""
	current_age_hours = max(hours, 0)
	var label = get_node_or_null("HBoxContainer/AgeContainer/AgeValue")
	if label:
		if current_age_hours < 24:
			label.text = str(current_age_hours) + "h"
		else:
			var days = current_age_hours / 24
			var remaining_hours = current_age_hours % 24
			if remaining_hours > 0:
				label.text = str(days) + "d " + str(remaining_hours) + "h"
			else:
				label.text = str(days) + "d"
		label.modulate = Color.WHITE  # Age doesn't change color
		print("Updated age to: ", label.text)
	else:
		print("ERROR: AgeValue not found!")

func update_dirt_level(value: int):
	"""Update dirt level display (0-100, where 0 = clean, 100 = very dirty)"""
	current_dirt_level = clamp(value, 0, 100)
	var label = get_node_or_null("HBoxContainer/DirtContainer/DirtValue")
	if label:
		label.text = str(current_dirt_level)
		# Change color based on value (low dirt is good)
		if current_dirt_level <= 20:
			label.modulate = Color.GREEN
		elif current_dirt_level <= 60:
			label.modulate = Color.YELLOW
		else:
			label.modulate = Color.RED
		print("Updated dirt level to: ", current_dirt_level)
	else:
		print("ERROR: DirtValue not found!")

# Convenience functions for common operations
func increase_happiness(amount: int):
	"""Increase happiness by amount"""
	update_happiness(current_happiness + amount)

func decrease_happiness(amount: int):
	"""Decrease happiness by amount"""
	update_happiness(current_happiness - amount)

func increase_hunger(amount: int):
	"""Increase hunger (feed pet)"""
	update_hunger(current_hunger + amount)

func decrease_hunger(amount: int):
	"""Decrease hunger (pet gets hungry)"""
	update_hunger(current_hunger - amount)

func increase_boredom(amount: int):
	"""Increase boredom (pet gets more bored)"""
	update_boredom(current_boredom + amount)

func decrease_boredom(amount: int):
	"""Decrease boredom (pet gets entertained)"""
	update_boredom(current_boredom - amount)

func age_pet(hours: int):
	"""Age the pet by specified hours"""
	update_age(current_age_hours + hours)

# Getters for current values
func get_current_happiness() -> int:
	return current_happiness

func get_current_hunger() -> int:
	return current_hunger

func get_current_boredom() -> int:
	return current_boredom

func get_current_age_hours() -> int:
	return current_age_hours

func get_current_dirt_level() -> int:
	return current_dirt_level

# Status checking functions
func is_pet_happy() -> bool:
	return current_happiness >= 70

func is_pet_hungry() -> bool:
	return current_hunger <= 30

func is_pet_bored() -> bool:
	return current_boredom >= 70

func is_pet_dirty() -> bool:
	return current_dirt_level >= 70

func get_pet_status() -> String:
	"""Get a summary of the pet's current status"""
	var status_parts = []

	if is_pet_hungry():
		status_parts.append("Hungry")
	if is_pet_bored():
		status_parts.append("Bored")
	if is_pet_dirty():
		status_parts.append("Dirty")
	if not is_pet_happy():
		status_parts.append("Unhappy")

	if status_parts.is_empty():
		return "Content"
	else:
		return " & ".join(status_parts)