@tool
extends CompositorEffect
class_name SpheretracingCompositorEffect

@export_group("Render Settings")
@export var maxRayDistance: float = 50.0
@export var minDistToSurface: float = 0.001
@export var iterationCount: int = 80
@export_range(0.0, 0.01, 0.000001, "or_greater") var normalAccuracy: float = 0.001

@export_subgroup("Render Mode")
@export_enum("Display Color", "Display Normal", "Display Depth", "Display Iteration") var renderMode: int = 0
