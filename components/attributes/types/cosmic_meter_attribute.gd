class_name CosmicMeterAttribute
extends Attribute

## The base rate in which the meter increases overtime
@export var base_rate: float = 1
## Whether to stop the progress of the meter
var paused: bool

func _ready() -> void:
	super._ready()
	full.connect(meter_filled)
	begin_standard_increase()

func meter_filled():
	EventHandler.cosmic_meter_full.emit()

func begin_standard_increase():
	base_rate_of_change = base_rate
	recalculate_attributes()

func stop_standard_increase():
	base_rate_of_change = 0
	recalculate_attributes()
