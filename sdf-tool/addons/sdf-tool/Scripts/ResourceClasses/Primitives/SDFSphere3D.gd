@tool
extends SDFPrimitive3D
class_name SDFSphere3D

@export var radius: float = 1.0

func aabb_size() -> Vector3:
	return Vector3.ONE * radius
