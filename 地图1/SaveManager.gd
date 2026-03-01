# SaveManager.gd（AutoLoad全局脚本）
extends Node

func save_player_data(player: Player) -> void:
	# 收集玩家数据
	var data = {
		"hp": player.current_hp,
		"position": player.global_position,
		"equipment": player.equipment_manager.get_equipped_data()  # 从装备管理器拿数据
	}
	# 写入本地文件（用JSON或二进制存储）
	var file = FileAccess.open("user://save.dat", FileAccess.WRITE)
	file.store_string(JSON.stringify(data))


# player.gd中调用存档
func _on_save_button_pressed() -> void:
	SaveManager.save_player_data(self)  # 直接调用全局存档管理器
