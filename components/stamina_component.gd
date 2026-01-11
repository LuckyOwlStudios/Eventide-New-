## A component that handles object stamina, consumption, and exhaustion behavior.
class_name StaminaComponent extends AttributableComponent

## Emitted when stamina reaches 0!
signal exhausted
## Emitted when stamina starts regenerating after being exhausted
signal recovery_started
## Emitted when stamina changes (useful for UI updates)
signal stamina_changed(current_stamina: float, max_stamina: float)

## The max stamina of this object
@export var base_max_stamina: float = 100.0
var max_stamina: float = base_max_stamina
## Whether this object has infinite stamina
@export var infinite_stamina: bool = false

@export_category("Regeneration")
## Optional: If provided, it will check if health is suitable to regain
var health_component: HealthComponent
## Whether stamina should regenerate passively when not consuming
@export var passive_regen: bool = true
## How long after consuming stamina does regen begin (in seconds)
@export var max_time_before_stamina_regen: float = 2.0
## Stamina regeneration as percentage of max stamina per second (0.2 = 20% per second)
@export var base_stamina_regen_rate: float = 0.2  # 20% per second = 5 seconds to full
var stamina_regen_rate: float = base_stamina_regen_rate

@export_category("Consumption")
## Default stamina consumption rate per second for basic activities
@export var base_consumption_rate: float = 10.0

var stamina: float = max_stamina
var consumption_time: float = 0.0  # Time since last stamina consumption
var is_exhausted: bool = false
var is_consuming: bool = false
var current_consumption_rate: float = 0.0

enum ATTRIBUTE_TARGET {
	MAX_STAMINA,
	REGENERATION
}

func _ready() -> void:
	max_stamina = base_max_stamina
	stamina = max_stamina
	stamina_regen_rate = base_stamina_regen_rate
	
	var parent: Node = get_parent()
	var possible_health_component: HealthComponent = parent.find_child("HealthComponent")
	if possible_health_component:
		health_component = possible_health_component

func _physics_process(delta: float) -> void:
	if debug:
		print("Consuming: ", is_consuming, " Rate: ", current_consumption_rate, " Time: ", consumption_time)
	
	# Handle continuous stamina consumption
	if is_consuming and current_consumption_rate > 0:
		decrease_stamina(current_consumption_rate * delta)
		return  # Don't regen while consuming
	
	# Countdown consumption delay timer
	if consumption_time > 0.0:
		consumption_time = max(consumption_time - delta, 0.0)
		return  # Don't regen if recently consumed stamina
	
	# Smooth passive regen logic (percentage-based)
	if passive_regen and not is_consuming and stamina < max_stamina:
		
		if health_component and health_component.health <= health_component.max_health / 4:
			return
		
		# Calculate regeneration amount as percentage of max stamina
		var regen_amount = max_stamina * stamina_regen_rate * delta
		increase_stamina(regen_amount)
		
		# Check if we recovered from exhaustion
		if is_exhausted and stamina > 0:
			is_exhausted = false
			recovery_started.emit()

## Increase stamina by the given amount
func increase_stamina(amount: float) -> void:
	if infinite_stamina: return
	
	var old_stamina = stamina
	stamina += amount
	stamina = min(stamina, max_stamina)
	
	if stamina != old_stamina:
		stamina_changed.emit(stamina, max_stamina)

## Decrease stamina by the given amount
func decrease_stamina(amount: float) -> void:
	if infinite_stamina: return
	
	var old_stamina = stamina
	stamina -= amount
	stamina = max(stamina, 0.0)
	
	if stamina != old_stamina:
		stamina_changed.emit(stamina, max_stamina)
	
	if stamina <= 0 and not is_exhausted:
		is_exhausted = true
		exhausted.emit()

## Recalculate all attributes and update component values
func recalculate_attributes():
	
	# Recalculate max stamina
	var new_max_stamina = AttributeModifier.calculate_attribute_value(attributes, ATTRIBUTE_TARGET.MAX_STAMINA, base_max_stamina)
	max_stamina = new_max_stamina
	
	# Make sure re-adjust stamina if over max
	if stamina > max_stamina:
		stamina = max_stamina
	
	# Recalculate regeneration rate (percentage-based)
	stamina_regen_rate = AttributeModifier.calculate_attribute_value(attributes, ATTRIBUTE_TARGET.REGENERATION, base_stamina_regen_rate)
	
	attributes_updated.emit()
	
	if debug:
		print("Stamina Attributes recalculated:")
		print("  Max Stamina: ", max_stamina, " (base: ", base_max_stamina, ")")
		print("  Regen Rate: ", stamina_regen_rate, " (", stamina_regen_rate * 100, "% per second, base: ", base_stamina_regen_rate * 100, "%)")
		var time_to_full = 1.0 / stamina_regen_rate if stamina_regen_rate > 0 else 0
		print("  Time to full regen: ", time_to_full, " seconds")

## Start continuous stamina consumption at the given rate per second
func start_consuming_stamina(rate: float = base_consumption_rate) -> void:
	is_consuming = true
	current_consumption_rate = rate

## Stop continuous stamina consumption
func stop_consuming_stamina() -> void:
	is_consuming = false
	consumption_time = max_time_before_stamina_regen  # Start regen delay
	current_consumption_rate = 0.0

## Check if there's enough stamina for an action
func can_consume_stamina(amount: float) -> bool:
	if infinite_stamina: return true
	return stamina >= amount

## Try to consume stamina for an action. Returns true if successful.
func try_consume_stamina(amount: float) -> bool:
	if can_consume_stamina(amount):
		decrease_stamina(amount)
		consumption_time = max_time_before_stamina_regen  # Reset regen delay
		return true
	return false

## Get current stamina percentage (0.0 to 1.0)
func get_stamina_percentage() -> float:
	return stamina / max_stamina

## Set stamina to a specific value (useful for save/load or special effects)
func set_stamina(new_stamina: float) -> void:
	var old_stamina = stamina
	stamina = clamp(new_stamina, 0.0, max_stamina)
	
	if stamina != old_stamina:
		stamina_changed.emit(stamina, max_stamina)
	
	# Update exhausted state
	var was_exhausted = is_exhausted
	is_exhausted = stamina <= 0
	
	if was_exhausted and not is_exhausted:
		recovery_started.emit()
	elif not was_exhausted and is_exhausted:
		exhausted.emit()

## Get the current regeneration rate as percentage per second
func get_stamina_regen_rate() -> float:
	return stamina_regen_rate

## Get how long it takes to fully regenerate stamina from empty
func get_time_to_full_regen() -> float:
	return 1.0 / stamina_regen_rate if stamina_regen_rate > 0 else 0.0

# Add a modifier that increases regen rate by 50%
func increase_regen_rate(id: String, percentage: float):
	AttributeModifier.add_attribute(
		self, 
		ATTRIBUTE_TARGET.REGENERATION, 
		id, 
		percentage / 10, 
		AttributeModifier.OPERATION_TYPE.ADD_MULTIPLIED_TOTAL, 
		id)
# Now regens at 30% per second (3.33 seconds to full)
