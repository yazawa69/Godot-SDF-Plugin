@tool
extends EditorPlugin

var _gizmo := AABBPickGizmo.new()

func _enter_tree() -> void:
	add_node_3d_gizmo_plugin(_gizmo)

func _exit_tree() -> void:
	remove_node_3d_gizmo_plugin(_gizmo)


class AABBPickGizmo extends EditorNode3DGizmoPlugin:
	func _init() -> void:
		create_material("pick", Color(0.0, 1.0, 0.0, 0.012))
	
	func _get_gizmo_name() -> String:
		return "SDFPickBox"

	func _has_gizmo(node: Node3D) -> bool:
		return node is SDFInstance3D

	func _redraw(gizmo: EditorNode3DGizmo) -> void:
		gizmo.clear()
		var node := gizmo.get_node_3d() as SDFInstance3D
		var size := node.get_pick_size() # get aabb from sdfInstance3D node
		print("redraw ", node.name, " size=", size)
		var box := BoxMesh.new()
		box.size = size
		gizmo.add_collision_triangles(box.generate_triangle_mesh())
		gizmo.add_mesh(box, get_material("pick", gizmo))
