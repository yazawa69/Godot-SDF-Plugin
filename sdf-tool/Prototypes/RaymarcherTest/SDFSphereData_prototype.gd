extends GeometryInstance3D
class_name SDFSphere_Prototype

enum Shape {Sphere, Box, Torus}
@export var shape: Shape

enum Operation {Minimum, Maximum, SmoothMinimum, SmoothMaximum}
@export var operation: Operation

@export var k: float = 1.0
