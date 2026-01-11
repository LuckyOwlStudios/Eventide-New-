## This is a door that separates two rooms.
class_name StructureDoor extends Node3D

# References
@onready var audio_streamer: AudioStreamPlayer3D = $AudioStreamPlayer3D

@export var front_room: Room
@export var back_room: Room
@onready var area_3d: Area3D = $Area3D
@export var left_door: Node3D
@export var right_door: Node3D

var opened: bool = false
var locked: bool = false
var automatic: bool = true  # Controls if door responds to player proximity

# Door animation settings
@export var slide_distance: float = 1.25   # How far each door slides
@export var slide_speed: float = 3.0      # How fast doors slide
@export var debug: bool = false

# Store original positions
var left_original_position: Vector3
var right_original_position: Vector3
var left_target_position: Vector3
var right_target_position: Vector3

func _ready():
	# Store the doors' starting positions
	call_deferred("setup")

func setup():
	left_original_position = left_door.position
	right_original_position = right_door.position
	left_target_position = left_original_position
	right_target_position = right_original_position
	
	# Connect area signals
	area_3d.body_entered.connect(_on_body_entered)
	area_3d.body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if not locked:
		# Smoothly move doors towards target positions
		left_door.position = left_door.position.lerp(-left_target_position, slide_speed * delta)
		right_door.position = right_door.position.lerp(-right_target_position, slide_speed * delta)

func is_player_in_area() -> bool:
	# Check all bodies in the area for a player
	var bodies = area_3d.get_overlapping_bodies()
	for body in bodies:
		if body.is_in_group("Character"):
			return true
	return false

func update_door_targets():
	if opened:
		# Calculate open positions - left door slides left, right door slides right
		left_target_position = left_original_position + Vector3(-slide_distance, 0, 0)
		right_target_position = right_original_position + Vector3(slide_distance, 0, 0)
		audio_streamer.play()
		if debug:
			print("Ship door opening...")
	else:
		# Close to original positions
		left_target_position = left_original_position
		right_target_position = right_original_position
		audio_streamer.play()
		if debug:
			print("Ship door closing...")

# Signal-based door control (only works when automatic is true)
func _on_body_entered(body):
	if body.is_in_group("Character") and automatic and not locked:
		if debug:
			print("Player entered ship door area (automatic mode)")
		opened = true
		update_door_targets()

func _on_body_exited(body):
	if body.is_in_group("Character") and automatic and not locked:
		if debug:
			print("Player left ship door area (automatic mode)")
		# Check if any players are still in the area before closing
		if not is_player_in_area():
			opened = false
			update_door_targets()

# Public door control methods
func open_door() -> void:
	opened = true
	update_door_targets()

func close_door() -> void:
	opened = false
	update_door_targets()

# Console control functions
func toggle_door_state():
	opened = !opened
	update_door_targets()

func toggle_automatic_mode():
	automatic = !automatic
	
	if automatic and !opened and is_player_in_area():
		toggle_door_state()
	
	if automatic and opened and !is_player_in_area():
		toggle_door_state()

# Optional: Force door state (useful for scripted events)
func force_open():
	opened = true
	update_door_targets()

func force_close():
	opened = false
	update_door_targets()

func get_other_room(room: Room) -> Room:
	if room == front_room:
		return back_room
	if room == back_room:
		return front_room
	else:
		return null
