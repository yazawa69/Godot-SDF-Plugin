@tool
extends CompositorEffect
class_name SpheretracingCompositorEffect

# TODO: free all RID's in _notification() predelete


@export_group("Render Settings")
@export var maxRayDistance: float = 50.0
@export var minDistToSurface: float = 0.001
@export var maxIteration: int = 80
@export_range(0.0, 0.01, 0.000001, "or_greater") var normalAccuracy: float = 0.001

@export_subgroup("Render Mode")
@export_enum("Display Color", "Display Normal", "Display Depth", "Display Iteration") var renderMode: int = 0

var _rd: RenderingDevice

func _init() -> void:
	# set default values
	self.effect_callback_type = EFFECT_CALLBACK_TYPE_PRE_TRANSPARENT
	self.access_resolved_depth = true
	self._rd = RenderingServer.get_rendering_device()
	RenderingServer.call_on_render_thread(_initialize_compute)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		# if shader.is_valid(): rd.free_rid(shader) for example
		pass

func _initialize_compute() -> void:
	if not _rd:
		assert(false, "Rendering Device is empty")
		
	# compile shader
	
	# create spirv
	
	# create compute pipeline 
	
	# creat buffers and sampler here in init and only update in _render_callback()
	

func _render_callback(effect_callback_type: EffectCallbackType, render_data: RenderData) -> void:
	pass
