extends Resource
class_name SDFMaterial3D

@export var color: Color = Color.WHITE
@export var texture: Texture2D
@export_range(0.0, 1.0, 0.001, "prefer_slider") var metallic: float = 0.0
@export_range(0.0, 1.0, 0.001, "prefer_slider") var roughness: float = 1.0
