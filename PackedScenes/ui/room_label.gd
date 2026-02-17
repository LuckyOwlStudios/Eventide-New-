class_name RoomLabel
extends Label

@export var character: AdvancedCharacterBody3D

func _ready() -> void:
	character.room_changed.connect(func(): 
		if character.current_room:
			text = character.current_room.name
		else:
			text = "Space")
