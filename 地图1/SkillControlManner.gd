# SkillController.gd（单独脚本，挂载在player下）
extends Node

# 存储技能列表（键是技能输入动作名，值是技能实例）
var skills = {
	"skill_1": FireballSkill.new(),
	"skill_2": DashSkill.new()
}

func _input(event: InputEvent) -> void:
	# 检测技能输入（比如按1键释放技能1）
	for action in skills.keys():
		if event.is_action_just_pressed(action):
			var skill = skills[action]
			if skill.can_cast():  # 检查技能是否可释放（冷却是否结束）
				skill.cast(get_parent())  # 调用技能的释放方法，传入player实例


# FireballSkill.gd（单个技能脚本）
extends RefCounted

var cooldown: float = 3.0  # 冷却时间
var last_cast_time: float = 0

func can_cast() -> bool:
	return Time.get_ticks_msec() - last_cast_time > cooldown * 1000

func cast(player: CharacterBody2D) -> void:
	last_cast_time = Time.get_ticks_msec()
	# 生成火球特效、检测伤害等具体逻辑
	var fireball = FireballScene.instantiate()
	player.get_parent().add_child(fireball)  # 把火球添加到场景
