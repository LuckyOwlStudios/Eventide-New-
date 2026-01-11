class_name Room extends Area3D

signal gained_power
signal lost_power

## The structure in which this room belongs to
@onready var host_structure: Structure

## The name of the room
@export var room_name : String = "Room"
## The minimum power this room requires from the structure in order to operate.
@export var power_requirement: float
## All the doors that are connected to this room that lead to other rooms!
@export var connected_doors: Array[StructureDoor]
## If the room has power
var powered: bool
## A variable the BreakerSwitch can manipulate.
var breaker_state: bool:
	set(value):
		print("Lever used: ", value)
		if host_structure:
			update_powered_state()
		else:
			if value:
				gained_power.emit()
				powered = true
			else:
				lost_power.emit()
				powered = false

func _ready() -> void:
	var possible_structure: Node3D = get_parent()
	if possible_structure is Structure:
		host_structure = possible_structure

func _process(_delta: float) -> void:
	if host_structure:
		pass
		#update_powered_state()
	#print(powered)

func update_powered_state():
	var structure_power_level: float = host_structure.get_power_level()
	if powered and (!can_structure_power_room(structure_power_level) or not breaker_state):
		lost_power.emit()
		powered = false
	if not powered and breaker_state and can_structure_power_room(structure_power_level):
		gained_power.emit()
		powered = true

func can_structure_power_room(structure_power_level: float) -> bool:
	return structure_power_level >= power_requirement
