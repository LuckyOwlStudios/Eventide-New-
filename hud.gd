class_name HUD
extends Control

@onready var room_label: RichTextLabel = $RoomLabel

@export var character: AdvancedCharacterBody3D

func _ready() -> void:
	var possible_character: Node3D = get_parent()
	if possible_character is AdvancedCharacterBody3D:
		character = possible_character as AdvancedCharacterBody3D
		
		# Link Room Functionality
		character.room_changed.connect(room_changed)

func room_changed():
	var new_text: String = ""
	if character.current_room:
		var room_name: String = character.current_room.room_name
		new_text = room_name.to_upper()
	room_label.text = new_text
