@tool
extends Node
class_name SDFInstance3D

@export var signedDistanceFunction: SDFPrimitive3D

@export_group("Transform")
@export_custom(PROPERTY_HINT_RANGE, "-99999,99999,0.001,or_less,or_greater,hide_slider,suffix:m")
var position: Vector3
@export_custom(PROPERTY_HINT_RANGE, "-360,360,0.1,or_less,or_greater,radians_as_degrees")
var rotation: Vector3
@export_custom(PROPERTY_HINT_LINK, "")
var scale: Vector3 = Vector3.ONE

@export_group("Material")
@export var material: SDFMaterial3D

@export_group("Advanced Modelling")
@export var active: bool = false:
	set(value):
		active = value
		notify_property_list_changed()
@export var twist: float = 0.0
@export var bend: float = 0.0

# change inspector based on active toggles
func _validate_property(property: Dictionary) -> void:
	if property.name in ["twist", "bend"] and not active:
		property.usage &= ~PROPERTY_USAGE_EDITOR
