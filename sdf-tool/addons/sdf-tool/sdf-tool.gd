@tool
extends EditorPlugin

var _gizmo := AABBPickGizmo.new()

func _enable_plugin():
	# add autoload singleton here
	pass

func _disable_plugin():
	# remove autoload singleton here
	pass

func _enter_tree() -> void:
	add_node_3d_gizmo_plugin(_gizmo)

func _exit_tree() -> void:
	remove_node_3d_gizmo_plugin(_gizmo)

# for picking the sdf in the scene window
class AABBPickGizmo extends EditorNode3DGizmoPlugin:
	func _init() -> void:
		create_material("pick", Color(0.0, 1.0, 0.0, 0.012))

	func _get_gizmo_name() -> String:
		return "SDFPickPrimitive"

	func _has_gizmo(node: Node3D) -> bool:
		return node is SDFInstance3D

	func _redraw(gizmo: EditorNode3DGizmo) -> void:
		gizmo.clear()
		var node := gizmo.get_node_3d() as SDFInstance3D
		var box := BoxMesh.new()
		box.size = node.get_editor_pick_size()
		gizmo.add_collision_triangles(box.generate_triangle_mesh())
		gizmo.add_mesh(box, get_material("pick", gizmo))
