# EquipmentManager.gd（单独脚本）
extends Node

# 装备数据结构（存储装备属性）
class Equipment:
	var name: String
	var attack_bonus: int  # 攻击加成
	var defense_bonus: int  # 防御加成

# 管理当前穿戴的装备
var current_weapon: Equipment = null
var current_armor: Equipment = null

# 穿戴装备的方法（会计算属性加成）
func equip_weapon(weapon: Equipment) -> void:
	current_weapon = weapon
	# 通知玩家属性变化（比如调用player的更新属性方法）
	get_parent().update_stats(weapon.attack_bonus, 0)  # 假设挂载在player节点下


# player.gd中引用装备管理器
onready var equipment_manager = $EquipmentManager  # 假设装备管理器是player的子节点

# 玩家属性更新方法（供装备管理器调用）
func update_stats(attack_add: int, defense_add: int) -> void:
	current_attack += attack_add
	current_defense += defense_add
