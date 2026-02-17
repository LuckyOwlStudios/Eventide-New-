## A light that belongs to and is affected by a [Room].
class_name RoomLightController
extends RoomFixture

@export var light_color: Color = Color.WHITE
@export var light_level: float = 10
@export var light_meshes: Array[MeshInstance3D]
@export var lights: Array[Light3D]

var material: StandardMaterial3D

func _ready() -> void:
	super._ready()
	
	if light_meshes:
		material = light_meshes.front().get_active_material(0).duplicate()
	
	if light_meshes:
		for mesh in light_meshes:
			mesh.set_surface_override_material(0, material)
	else:
		push_warning("RoomLight does not have any meshes to edit")
	
	# Set the light to the correct state when the game starts
	if room:
		if room.is_on():
			turned_on()
		else:
			turned_off()

func turned_on():
	if light_meshes:
		material.emission_energy_multiplier = light_level
		material.emission = light_color
	if lights:
		for light in lights:
			if light is SpotLight3D or OmniLight3D:
				light.light_color = light_color
				light.light_energy = light_level
	else:
		push_warning("RoomLight doesn't have any Light3Ds to edit, node is useless")

func turned_off():
	if light_meshes:
		material.emission_energy_multiplier = 0
		material.emission = Color.BLACK
	if lights:
		for light in lights:
			if light is SpotLight3D or OmniLight3D:
				light.light_energy = 0
	else:
		push_warning("RoomLight doesn't have any Light3Ds to edit, node is useless")
