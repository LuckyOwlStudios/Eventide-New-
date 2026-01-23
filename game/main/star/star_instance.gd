class_name StarInstance
extends DirectionalLight3D

@export var star: Star

@onready var mesh: MeshInstance3D = $MeshInstance3D

func _ready() -> void:
	setup()

func setup():
	# Setting up the light
	light_color = star.color
	
	# Setting up the mesh
	var mesh_material: StandardMaterial3D = mesh.get_active_material(0).duplicate()
	mesh_material.albedo_color = star.color
	mesh_material.emission = star.color
	mesh.set_surface_override_material(0, mesh_material)
	
	mesh.mesh.radius = star.size * 1000
	mesh.mesh.height = (star.size * 1000) * 2
