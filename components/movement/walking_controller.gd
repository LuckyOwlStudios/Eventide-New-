## This node controls any walking character
@abstract
class_name WalkingController
extends Node

@export var character: WalkingCharacterBody3D
## Energy consumption per second while sprinting
@export var sprint_energy_cost: float = 15.0

# Track if we're currently applying sprint consumption
var _is_sprint_consuming: bool = false

func _ready() -> void:
	if not character:
		var possible_character: Node = get_parent()
		if possible_character is WalkingCharacterBody3D:
			character = possible_character

func _physics_process(delta: float) -> void:
	if character.can_move():
		move_character(delta)
		handle_energy_consumption(delta)

func handle_energy_consumption(_delta: float) -> void:
	if character.has_stamina():
		var stamina_container: StaminaContainer = character.get_stamina()
		var should_consume = character.movement_type == character.MOVEMENT_TYPE.SPRINTING and character.movement_dir != Vector3.ZERO
		
		# Only add attribute if we should consume and we're not already consuming
		if should_consume and not _is_sprint_consuming:
			AttributeModifier.add_attribute(stamina_container, StaminaContainer.ENERGY_ATTRIBUTE_TARGET.CONSUMPTION_RATE, str(get_instance_id()), -20, AttributeModifier.OPERATION_TYPE.ADD_VALUE)
			_is_sprint_consuming = true
		# Only remove attribute if we shouldn't consume but we are currently consuming
		elif not should_consume and _is_sprint_consuming:
			AttributeModifier.remove_attribute(stamina_container, str(get_instance_id()))
			stamina_container.recalculate_attributes()
			_is_sprint_consuming = false

func move_character(delta: float):
	
	# To be removed when a movement node is made
	#if character.has_health():
		#if character.get_health().is_very_hurt():
			#set_strolling()
	
	# Target velocity based on input
	# Normalize input direction (avoiding faster diagonal movement)
	var target_velocity = Vector3.ZERO
	if character.movement_dir.length_squared() > 0.0001:
		target_velocity = character.movement_dir.normalized() * character.speed
	var gravity = character.get_gravity()
	# Lerp to smoothly transition to the target velocity
	if character.is_on_floor():
		character.velocity = character.velocity.lerp(character.velocity.project(character.up) + target_velocity, delta * 10.0)  # 10.0 controls lerp speed
	elif gravity.length(): # This allows the player to still control their movement in the air slightly if gravity is present.
		character.velocity = character.velocity.lerp(character.velocity.project(character.up) + target_velocity, delta)  # 10.0 controls lerp speed
