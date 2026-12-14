extends Node3D
class_name SDFOperation_Prototype

enum Operation {Union, Intersection, Subtraction, SmoothUnion, SmoothIntersection, SmoothSubtraction }
@export var operation: Operation

@export var k: float = 0.0
