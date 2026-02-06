class_name CosmicMeterContainer
extends BaseFloatContainer

var base_rate: float = 1

var paused: bool

func _ready() -> void:
	_max_value = _base_max_value
	_value = 0
	_base_rate_of_change = max(_base_rate_of_change, 0)
	_rate_of_change = _base_rate_of_change
	full.connect(meter_filled)
	begin_standard_increase()

func meter_filled():
	EventHandler.cosmic_meter_full.emit()

func begin_standard_increase():
	_base_rate_of_change = base_rate
	recalculate_attributes()

func stop_standard_increase():
	_base_rate_of_change = 0
	recalculate_attributes()
