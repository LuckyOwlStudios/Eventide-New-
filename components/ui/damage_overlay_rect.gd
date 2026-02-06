class_name DamageOverlayRect
extends TextureRect

@export var health_container: HealthContainer
var base_intensity: float
var tween: Tween

func _ready() -> void:
	modulate.a = 0
	if health_container:
		health_container.value_changed.connect(_update)

func _update(_previous_value: float, _current_value: float, change_amount: float, _silent: bool):
	var percentage: float = health_container.get_percentage() * 1.5
	base_intensity = 1.0 - percentage
	modulate.a = base_intensity
	if change_amount < 0:
		play_hurt_effect(change_amount)

func play_hurt_effect(damage: float) -> void:
	# If there's an existing tween, remove it to prevent overlap
	if tween and tween.is_running():
		tween.kill()
	
	# Calculate damage impact based on absolute damage amount
	var damage_amount = abs(damage)  # Make sure it's positive
	var max_health = health_container.get_max_value()
	
	# Scale damage relative to max health (so 10 damage on 100 health = 0.1 ratio)
	var damage_ratio = damage_amount / max_health
	
	# Apply some multiplier to make the effect more noticeable
	var damage_intensity = damage_ratio * 3.0  # Adjust multiplier as needed
	
	# Clamp and add to base intensity for the flash
	var flash_intensity = clamp(base_intensity + damage_intensity, 0.0, 1.0)
	
	# Create a new tween
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	
	# Set the initial alpha (immediate flash)
	modulate.a = flash_intensity
	
	# Fade out smoothly to the health-based intensity
	tween.tween_property(self, "modulate:a", base_intensity, 0.5)
