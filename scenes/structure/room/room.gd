## Rooms are parts of structures
##
## [StructureDoor]: These are doors that divide one room from another, 
## this does not include simple doors that led into smaller sections inside rooms
## [br] - Used to handle pressurization functionality [br]
##
## [br] [BreakerSwitch] [color=yellow][Optional][/color]: Are used to manually control the power state of a room:
## [br] - Rooms are able to have more than one breaker inside them
## [br] - All breakers must be on for a room to turn on (not including the power check)
class_name Room extends Area3D

## When a room gains power
signal gained_power
## When a structure's power level goes below a room's power threshold
signal low_power
## When a room loses power completely
signal lost_power
## A signal that is executed by BreakerSwitches
signal breaker_switch_used()

## The structure in which this room belongs to
@onready var host_structure: Structure

## The name of the room
@export var room_name : String = "Room"
## The minimum power this room requires from the structure in order to operate.
@export var power_requirement: float
## All the doors that are connected to this room that lead to other rooms!
@export var connected_doors: Array[StructureDoor]
## If the room has power
enum POWER_STATE {
	ON,
	EMERGENCY,
	OFF
}
var power_state: POWER_STATE
## The breaker switch for this room
@export var breaker_switches: Array[BreakerSwitch]
var final_breaker_state: bool

func _ready() -> void:
	if get_parent().get_parent() is Node3D:
		var possible_structure: Node3D = get_parent().get_parent()
		if possible_structure is Structure:
			host_structure = possible_structure as Structure
	
	# Search for breaker switches
	if !breaker_switches:
		var children_nodes = get_children()
		for child in children_nodes:
			if child is BreakerSwitch:
				breaker_switches.append(child)
	
	breaker_switch_used.connect(switch_used)
	switch_used()
	
	body_entered.connect(room_entered)
	body_exited.connect(room_exited)

func room_entered(body: Node3D):
	if body is AdvancedCharacterBody3D:
		var character: AdvancedCharacterBody3D = body as AdvancedCharacterBody3D
		if character.current_room != self:
			character.current_room = self
			character.room_changed.emit()

func room_exited(body: Node3D):
	if body is AdvancedCharacterBody3D:
		var character: AdvancedCharacterBody3D = body as AdvancedCharacterBody3D
		if character.current_room == self:
			character.current_room = null
			character.room_changed.emit()

func switch_used():
	var final_state: bool = true
	for switch in breaker_switches:
		if not switch.on:
			final_state = false
	final_breaker_state = final_state
	
	if !host_structure:
		if final_breaker_state:
			enter_on_state()
		else:
			enter_off_state()

func _process(_delta: float) -> void:
	if host_structure:
		update_powered_state()

# Constant check and update on the statis of the room
func update_powered_state():
	match power_state:
		POWER_STATE.ON:
			if (!can_structure_power_room() or !final_breaker_state):
				if structure_has_power():
					enter_emergency_state()
				else:
					enter_off_state()
		POWER_STATE.EMERGENCY:
			if can_structure_power_room() and final_breaker_state:
				enter_on_state()
			elif !structure_has_power():
				enter_off_state()
		POWER_STATE.OFF:
			if final_breaker_state:
				if can_structure_power_room():
					enter_on_state()
				elif structure_has_power():
					enter_emergency_state()



# --- HELPER METHOD ---

func enter_on_state():
	power_state = POWER_STATE.ON
	gained_power.emit()

func enter_emergency_state():
	power_state = POWER_STATE.EMERGENCY
	low_power.emit()

func enter_off_state():
	power_state = POWER_STATE.OFF
	lost_power.emit()

func is_on() -> bool:
	return power_state == POWER_STATE.ON

func is_emergency() -> bool:
	return power_state == POWER_STATE.EMERGENCY

func can_structure_power_room() -> bool:
	var structure_power_level: float = host_structure.get_power_level()
	return structure_power_level >= power_requirement

func structure_has_power() -> bool:
	var structure_power_level: float = host_structure.get_power_level()
	return structure_power_level > 0
