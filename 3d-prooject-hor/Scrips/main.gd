#extends Node3D
#
#func _ready() -> void:
	## 关闭所有视口的法线/调试绘制（含根视口和子视口）
	#_disable_all_debug_draw(get_tree().root)
#
#func _disable_all_debug_draw(node: Node) -> void:
	#if node is Viewport:
		#node.debug_draw = Viewport.DEBUG_DRAW_DISABLED
	#for child in node.get_children():
		#_disable_all_debug_draw(child)
