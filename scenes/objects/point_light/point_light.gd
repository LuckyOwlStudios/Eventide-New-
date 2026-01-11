class_name PointLight
extends RoomFixture

@onready var light: SpotLight3D = $SpotLight3D
@onready var light_mesh: MeshInstance3D = $point_light/light
var material: StandardMaterial3D

func _ready() -> void:
	super._ready()
	# Make material unique so changes only affect this camera
	material = light_mesh.get_active_material(0).duplicate()
	light_mesh.set_surface_override_material(0, material)

func turned_on():
	light.light_energy = 2
	material.emission_energy_multiplier = 100
	material.emission = Color.WHITE

func turned_off():
	light.light_energy = 0
	material.emission_energy_multiplier = 0
	material.emission = Color.BLACK
