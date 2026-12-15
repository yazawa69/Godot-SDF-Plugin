extends Node3D

enum Operation {Union, Intersection, Subtraction, SmoothUnion, SmoothIntersection, SmoothSubtraction }
@export var operation: Operation

@export var k: float = 0.0
