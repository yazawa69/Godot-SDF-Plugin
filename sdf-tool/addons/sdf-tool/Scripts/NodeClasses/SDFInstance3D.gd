@tool
extends Node3D
class_name SDFInstance3D

@export var signedDistanceFunction: SDFPrimitive3D:
	set(value):
		signedDistanceFunction = value
		update_configuration_warnings()

@export_group("Material")
@export var material: SDFMaterial3D

@export_group("Advanced Modelling")
@export var active: bool = false:
	set(value):
		active = value
		notify_property_list_changed()
@export var twist: float = 0.0
@export var bend: float = 0.0

const HIDDEN_EDITOR_PROPERTIES := ["rotation_edit_mode", "rotation_order", "top_level", "visibility_parent"]

# ---------------- EDITOR BEHAVIOUR ------------------------
# change inspector
func _validate_property(property: Dictionary) -> void:
	if property.name in ["twist", "bend"] and not active:
		property.usage &= ~PROPERTY_USAGE_EDITOR
	if property.name in HIDDEN_EDITOR_PROPERTIES:
		property.usage &= ~PROPERTY_USAGE_EDITOR

# add scene tree warnings
func _get_configuration_warnings() -> PackedStringArray:
	if signedDistanceFunction == null: return ["SDFInstance3D needs a SDF to render anything. Please add a Signed Distance Function resource to it!"]
	else: return []

# get aabb size of sdf for editor picking
func get_editor_pick_size() -> Vector3:
	if not signedDistanceFunction: return Vector3.ZERO
	else: return signedDistanceFunction.aabb_size()
# -----------------------------------------------------------
