extends Label

@export var container_component: BaseFloatContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventHandler.world_started.connect(setup)
	await get_tree().process_frame
	if container_component:
		container_component.value_changed.connect(update)

func setup(world: World):
	if world:
		container_component = world.cosmic_meter

func update(previous_value: float, current_value: float, change_amount: float, silent: bool):
	text = str(CodeUtil.get_time_format(int(container_component.get_time_to_full())))
