class_name SystemHandler
extends Node3D

# All the base star systems, in order of min jump counts
const GENTLE_STAR_SYSTEM = preload("uid://bqj7trcyxluh7") as System

const STAR_INSTANCE = preload("uid://5wyeq6mxa6fa")

@export var registered_systems: Array[System] = [
	GENTLE_STAR_SYSTEM,
]

var available_systems: Array[System] = [
	GENTLE_STAR_SYSTEM
]

var current_system: System
var star_angle_offset: float = 30

@onready var world_environment: WorldEnvironment = $WorldEnvironment
@onready var background: Node3D = $Background

func change_system(jump_count: float):
	# Updating the list of available systems 
	for system in registered_systems:
		if system.minimum_jump_count <= jump_count and not available_systems.has(system):
			available_systems.append(system)
	
	# Remove old system
	for child in background.get_children():
		child.queue_free()
	
	# Selecting a new system
	var new_star_system: System = available_systems.pick_random()
	current_system = new_star_system
	
	# --- Building out the new system ---
	
	var mat: PanoramaSkyMaterial = world_environment.environment.sky.sky_material as PanoramaSkyMaterial
	mat.panorama = current_system.background_image
	
	# Add [Star](s)
	if not current_system.stars.is_empty():
		_add_stars()

## Populates the system with star(s)
func _add_stars():
	var stars: Array[Star] = current_system.stars
	var added_holders: Array[Node3D] = []
	for star in stars:
		var star_holder: Node3D = Node3D.new()
		star_holder.name = str(star.name, " Holder")
		background.add_child(star_holder)
		added_holders.append(star_holder)
		var new_star: StarInstance = STAR_INSTANCE.instantiate() as StarInstance
		new_star.star = star
		star_holder.add_child(new_star)
		if stars.size() > 1:
			new_star.rotate_x(deg_to_rad(star_angle_offset))
	
	var star_count: int = added_holders.size()
	
	# Handle rotation based on star count
	if star_count == 1:
		# Single star: no rotation needed (stays at 0)
		pass
	else:
		# Multiple stars: evenly distribute around 360 degrees
		var angle_step: float = deg_to_rad(360.0 / star_count)
		for i in range(star_count):
			added_holders[i].rotation.z = angle_step * i
