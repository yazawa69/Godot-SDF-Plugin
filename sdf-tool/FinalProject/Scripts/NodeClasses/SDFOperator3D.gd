extends Node
class_name SDFOperator3D

enum BooleanOperator{Union, Intersection, Subtraction}

@export var type: BooleanOperator
@export var smoothness: float = 0.0
@export var stairs: int = 0
