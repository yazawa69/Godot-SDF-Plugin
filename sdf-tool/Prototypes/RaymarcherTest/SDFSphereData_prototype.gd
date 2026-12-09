extends GeometryInstance3D
class_name SDFSphere_Prototype

enum Shape {Sphere, Box, Torus}
@export var shape: Shape

enum Operation {Union, Intersection, Subtraction, SmoothUnion, SmoothIntersection, SmoothSubtraction }
@export var operation: Operation

@export var k: float = 0.0
