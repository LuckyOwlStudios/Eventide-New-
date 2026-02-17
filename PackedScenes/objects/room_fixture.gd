## Used to create objects that are inside and rely on a room in-which they reside in.
@abstract
class_name RoomFixture extends Node3D

@export var debug: bool

# The room this fixture belongs to.
var room: Room
var structure: Structure

enum POWER_DEPENDENT {
	STRUCTURE,
	ROOM
}
@export var dependent: POWER_DEPENDENT
var powered: bool

func _enter_tree() -> void:
	var possible_room: Node3D = get_parent()
	if possible_room is Room:
		room = possible_room as Room
	elif not debug:
		push_warning(self, " didn't find the room it belongs to!")
	
	if room:
		structure = room.host_structure

func _ready() -> void:
	if room:
		room.gained_power.connect(turned_on)
		room.lost_power.connect(turned_off)

@abstract
func turned_on()

@abstract
func turned_off()
