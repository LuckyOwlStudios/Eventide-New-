extends Node

@onready var player: Player = $".."

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("debug_damage"):
		player.health_component.decrease_health(10)
