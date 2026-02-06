class_name AttributableComponent extends Node

@export var debug: bool = false

## Emitted when an attribute is changed
@warning_ignore("unused_signal")
signal attributes_updated

@export_category("Attributes")
@export var attributes: Dictionary[String, AttributeModifier] = {} # All of the attributes this HealthComponent contains

@export var value: float
@export var max_value: float
