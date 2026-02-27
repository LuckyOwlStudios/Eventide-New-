class_name InteractableObject
extends Area3D

@export var prompt_text: String = ""
@export var show_cooldown: bool = false
@export var cooldown_time: float = 0.0  # Set to 0 for no cooldown

signal interacted(subject: Node3D)
signal cooldown_started
signal cooldown_finished
signal cooldown_stopped  # New signal for when cooldown is interrupted

var can_interact: bool = true
var is_on_cooldown: bool = false
var cooldown_timer: float = 0.0

# Power/cooldown control variable
var can_do_cooldown: bool = true

# Callbacks for custom interaction checks and prompts
var can_interact_callback: Callable
var custom_prompt_callback: Callable

func _ready() -> void:
	add_to_group("Interactable")
	
	set_collision_layer_value(1, false)
	set_collision_layer_value(3, true)
	
	set_collision_mask_value(1, false)

func _process(delta: float) -> void:
	# Only process cooldown timer if we can do cooldown
	if is_on_cooldown and can_do_cooldown:
		cooldown_timer -= delta
		
		# Check if cooldown finished naturally
		if cooldown_timer <= 0:
			finish_cooldown()

func prompt(subject: Node3D) -> String:
	if is_on_cooldown:
		if can_do_cooldown and show_cooldown:
			return "Cooldown: %.1fs" % cooldown_timer
		else:
			return "No Power - Cooldown Paused"
	elif not can_do_cooldown:
		return "No Power"
	elif custom_prompt_callback:
		return custom_prompt_callback.call(subject)
	else:
		return prompt_text

func interact(subject: Node3D) -> void:
	# Check custom interaction condition if callback is set
	if can_interact_callback and not can_interact_callback.call(subject):
		return
	
	if not can_interact or is_on_cooldown:
		return
	
	# Check if we can do cooldown (have power)
	if not can_do_cooldown:
		return
		
	interacted.emit(subject)
	
	# Start cooldown if cooldown_time is set
	if cooldown_time > 0:
		start_cooldown()

func start_cooldown():
	if not can_do_cooldown:
		return
		
	is_on_cooldown = true
	can_interact = false
	cooldown_timer = cooldown_time
	cooldown_started.emit()

func resume_cooldown():
	"""Resume cooldown from where it left off"""
	if cooldown_timer <= 0:
		return
		
	is_on_cooldown = true
	can_interact = false
	cooldown_started.emit()

func stop_cooldown():
	"""Stop and reset cooldown (when power is lost)"""
	is_on_cooldown = false
	can_interact = true
	cooldown_timer = 0.0  # Reset the timer completely
	cooldown_stopped.emit()

func finish_cooldown():
	"""Finish cooldown normally"""
	is_on_cooldown = false
	can_interact = true
	cooldown_timer = 0.0
	cooldown_finished.emit()

func set_can_interact(value: bool):
	can_interact = value

# Method to set the interaction check callback
func set_can_interact_callback(callback: Callable):
	can_interact_callback = callback

# Method to set the custom prompt callback
func set_prompt_callback(callback: Callable):
	custom_prompt_callback = callback

func get_cooldown_progress() -> float:
	"""Returns cooldown progress as a value between 0 and 1"""
	if cooldown_time <= 0:
		return 1.0
	return 1.0 - (cooldown_timer / cooldown_time)

func get_remaining_cooldown() -> float:
	"""Returns remaining cooldown time"""
	return cooldown_timer
