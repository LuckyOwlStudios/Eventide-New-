class_name InteractableObject extends Area3D

@export var prompt_text: String = "" 
@export var cooldown_time: float = 0.0  # Set to 0 for no cooldown

signal interacted(player: Player)
signal cooldown_started
signal cooldown_finished
signal cooldown_stopped  # New signal for when cooldown is interrupted

var can_interact: bool = true
var is_on_cooldown: bool = false
var cooldown_timer: float = 0.0

# Power/cooldown control variable
var can_do_cooldown: bool = true:
	set(value):
		var old_value = can_do_cooldown
		can_do_cooldown = value
		
		# If we lost the ability to cooldown while on cooldown, stop it
		if old_value and not value and is_on_cooldown:
			stop_cooldown()
		
		# If we regained the ability to cooldown and we were interrupted, restart
		elif not old_value and value and cooldown_timer > 0 and not is_on_cooldown:
			resume_cooldown()

# Callbacks for custom interaction checks and prompts
var can_interact_callback: Callable
var custom_prompt_callback: Callable

# Internal timer reference for cleanup
var _cooldown_tween: Tween

func _ready() -> void:
	add_to_group("Interactable")

func _process(delta: float) -> void:
	# Only process cooldown timer if we can do cooldown
	if is_on_cooldown and can_do_cooldown:
		cooldown_timer -= delta
		
		# Check if cooldown finished naturally
		if cooldown_timer <= 0:
			finish_cooldown()

func prompt(player: Player) -> String:
	if is_on_cooldown:
		if can_do_cooldown:
			return "Cooldown: %.1fs" % cooldown_timer
		else:
			return "No Power - Cooldown Paused"
	elif not can_do_cooldown:
		return "No Power"
	elif custom_prompt_callback:
		return custom_prompt_callback.call(player)
	else:
		return prompt_text

func interact(player: Player) -> void:
	if not can_interact or is_on_cooldown:
		return
	
	# Check if we can do cooldown (have power)
	if not can_do_cooldown:
		return
	
	# Check custom interaction condition if callback is set
	if can_interact_callback and not can_interact_callback.call(player):
		return
		
	interacted.emit(player)
	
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
	
	# Clean up any existing tween
	if _cooldown_tween:
		_cooldown_tween.kill()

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

# Utility methods for power management
func set_power_state(has_power: bool):
	"""Convenience method to set power state"""
	can_do_cooldown = has_power

func get_cooldown_progress() -> float:
	"""Returns cooldown progress as a value between 0 and 1"""
	if cooldown_time <= 0:
		return 1.0
	return 1.0 - (cooldown_timer / cooldown_time)

func get_remaining_cooldown() -> float:
	"""Returns remaining cooldown time"""
	return cooldown_timer
