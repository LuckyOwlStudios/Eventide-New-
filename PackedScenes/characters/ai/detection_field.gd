class_name DetectionField3D
extends Area3D

@export var character: AdvancedCharacterBody3D
@export var radius: float = 8
@onready var shape: CollisionShape3D = $CollisionShape3D

func _ready() -> void:
	shape.shape.radius = radius

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		if not character:
			character = body as Player

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("Player"):
		if body == character:
			character = null
