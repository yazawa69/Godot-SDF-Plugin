@tool
extends Node3D
class_name SDFOperator3D

enum BooleanOperator{Union, Intersection, Subtraction}

@export var type: BooleanOperator
@export var smoothness: float = 0.0
@export var stairs: int = 0

const HIDDEN_EDITOR_PROPERTIES := ["rotation_edit_mode", "rotation_order", "top_level", "visibility_parent"]

# ---------------- EDITOR BEHAVIOUR ------------------------
# change inspector
func _validate_property(property: Dictionary) -> void:
	if property.name in HIDDEN_EDITOR_PROPERTIES:
		property.usage &= ~PROPERTY_USAGE_EDITOR
# ----------------------------------------------------------
