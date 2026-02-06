class_name CosmicMeterReader
extends ProgressBarReader

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventHandler.world_started.connect(setup)
	await get_tree().process_frame
	super._ready()

func setup(world: World):
	if world:
		container_component = world.cosmic_meter
