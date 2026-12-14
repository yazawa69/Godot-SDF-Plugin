@tool
extends WorldEnvironment

@onready var directional_light_3d = $"../DirectionalLight3D"
@onready var sdf_sphere_prototype = $"../SDFTree/SDFOperation_Prototype/SDFSphere_Prototype"
@onready var sdf_box_prototype = $"../SDFTree/SDFOperation_Prototype/SDFBox_Prototype"
@onready var sdf_operation_prototype = $"../SDFTree/SDFOperation_Prototype"



var _raymarchEffect: PostProcessRaymarcher

const NODE_STRIDE: int = 64

func _ready():
	#TODO: make loop that finds the right one
	_raymarchEffect = self.compositor.compositor_effects[0]

func _process(delta):
	# first experiment
	_raymarchEffect.sdf_transform = sdf_sphere_prototype.position
	_raymarchEffect.sdf_rotation = sdf_sphere_prototype.rotation
	_raymarchEffect.sdf_scaling = sdf_sphere_prototype.scale
	_raymarchEffect.sdf_color = sdf_sphere_prototype.material_override.albedo_color
	
	# lighting
	_raymarchEffect.light_direction = directional_light_3d.global_transform.basis.z
	var lcol = directional_light_3d.light_color
	_raymarchEffect.light_color = Vector3(lcol.r, lcol.g, lcol.b)
	_raymarchEffect.light_intensity = directional_light_3d.light_energy
	
	# second experiment
	var pos: Vector3 = sdf_sphere_prototype.position
	var scale: Vector3 = sdf_sphere_prototype.scale
	var col: Color = sdf_sphere_prototype.material_override.albedo_color
	var shape: int = sdf_sphere_prototype.shape
	var op: int = sdf_operation_prototype.operation
	var k: float = sdf_operation_prototype.k
	
	var node_bytes := PackedByteArray()
	node_bytes.append_array(pack_node(pos, scale, col, shape, op, k))
	
	pos = sdf_box_prototype.position
	scale = sdf_box_prototype.scale
	col = sdf_box_prototype.material_override.albedo_color
	shape = sdf_box_prototype.shape
	op = sdf_operation_prototype.operation
	k = sdf_operation_prototype.k
	
	node_bytes.append_array(pack_node(pos, scale, col, shape, op, k))
	
	assert(node_bytes.size() == 2*NODE_STRIDE)
	
	_raymarchEffect.sdf_node = node_bytes
	_raymarchEffect.node_count = 2

func pack_node(pos:Vector3, scale:Vector3, col:Color, shape:int, op:int, k:float) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(NODE_STRIDE)
	b.encode_float(0, pos.x)
	b.encode_float(4, pos.y)
	b.encode_float(8, pos.z)
	b.encode_u32(12, shape)
	b.encode_float(16, scale.x)
	b.encode_float(20, scale.y)
	b.encode_float(24, scale.z)
	b.encode_u32(28, op)
	b.encode_float(32, col.r)
	b.encode_float(36, col.g)
	b.encode_float(40, col.b)
	b.encode_float(44, col.a)
	b.encode_float(48, k)
	return b
	
