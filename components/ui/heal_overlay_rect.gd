class_name HealOverlayRect
extends TextureRect

@export var health_container: HealthContainer
var base_intensity: float
var tween: Tween

func _ready() -> void:
	modulate.a = 0
	if health_container:
		health_container.value_changed.connect(_update)

func _update(_previous_value: float, _current_value: float, change_amount: float, silent: bool):
	if silent: 
		return
	if change_amount > 0:
		_heal_effect()

func _heal_effect() -> void:
	# If there's an existing tween, remove it to prevent overlap
	if tween and tween.is_running():
		tween.kill()
	# Create a new tween
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	# Set the initial alpha (immediate flash)
	modulate.a = 1
	# Fade out smoothly to the health-based intensity
	tween.tween_property(self, "modulate:a", base_intensity, 1)  # Gradual return to health-based intensity
