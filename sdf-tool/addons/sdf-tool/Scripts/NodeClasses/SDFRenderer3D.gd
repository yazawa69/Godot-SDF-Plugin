@tool
extends Node
class_name SDFRenderer3D

#TODO: fill _evaluateCSGTree
# implement set dirty mechanic to only update the buffer when things changed

#TODO: fill _evaluateLights
# use set_notify_transform(true) to check if the light moved only then update the buffer

#TODO: add node configuration warning when tree is not possible to evaluate

@export var compositor: Compositor

func _init():
	pass

func _enter_tree():
	pass

func _exit_tree():
	pass

func _ready():
	# set default compositor effect
	if compositor == null:
		compositor = Compositor.new()
		compositor.compositor_effects = [SpheretracingCompositorEffect.new()]

func _process(delta):
	pass

func _physics_process(delta):
	pass

func _evaluateCSGTree() -> void: 
	pass

func _evaluateLights() -> void:
	pass
