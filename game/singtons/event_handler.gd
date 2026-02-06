extends Node

# Server and client events
signal world_started(world: World)
signal world_closed(world: World)

signal cosmic_meter_full

signal ship_jump_begins
signal ship_jump_ends

signal character_jumps(character: AdvancedCharacterBody3D)
signal character_dies(character: AdvancedCharacterBody3D)
