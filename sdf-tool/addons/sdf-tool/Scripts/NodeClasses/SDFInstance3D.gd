@tool
extends Node3D
class_name SDFInstance3D

@export var signedDistanceFunction: SDFPrimitive3D

@export_group("Material")
@export var material: SDFMaterial3D

@export_group("Advanced Modelling")
@export var active: bool = false:
	set(value):
		active = value
		notify_property_list_changed()
@export var twist: float = 0.0
@export var bend: float = 0.0

const HIDDEN := ["rotation_edit_mode", "rotation_order", "top_level", "visible", "visibility_parent"]

# change inspector based on active toggles
func _validate_property(property: Dictionary) -> void:
	if property.name in ["twist", "bend"] and not active:
		property.usage &= ~PROPERTY_USAGE_EDITOR
	if property.name in HIDDEN:
		property.usage &= ~PROPERTY_USAGE_EDITOR

# get aabb size of sdf for editor picking
func get_pick_size() -> Vector3:
	if not signedDistanceFunction: return Vector3.ZERO
	else: return signedDistanceFunction.aabb_size()
