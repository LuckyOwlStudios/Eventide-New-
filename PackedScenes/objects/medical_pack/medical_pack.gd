class_name MedicalPack
extends Node3D

@onready var interactable_object: InteractableObject = $InteractableObject
@onready var pack: Node3D = $medical_kit/pack

func _ready() -> void:
	# Connect to interaction and cooldown signals
	interactable_object.set_prompt_callback(prompt)
	interactable_object.set_can_interact_callback(can_use)
	interactable_object.interacted.connect(use)
	interactable_object.cooldown_finished.connect(cooldown_finished)

func prompt(player: Player) -> String:
	# Handle cooldown states first
	if interactable_object.is_on_cooldown:
		if interactable_object.can_do_cooldown:
			return "Cooldown: %.1fs" % interactable_object.cooldown_timer
		else:
			return "No Power - Cooldown Paused"
	
	# Handle no power
	if not interactable_object.can_do_cooldown:
		return "No Power"
	
	# Handle health states
	if player.has_health():
		if player.get_health().is_full():
			return "FULL ON HEALTH"
		else:
			return "HEAL"
	else:
		return "NULL"

func can_use(player: Player) -> bool:
	return !player.get_health().is_full()

func use(player: Player):
	# This will only be called if the player can use it
	player.get_health().set_full()
	#player.heal_overlay_component._heal_effect()
	pack.hide()

func cooldown_finished():
	pack.show()
