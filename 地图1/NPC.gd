extends CharacterBody2D

# ==============================================
# 1. 基础属性与状态定义
# ==============================================
@export var npc_name: String = "SANS"  # NPC名称
@export var speed: float = 80  # 移动速度

# 状态枚举（核心状态）
enum State {
	IDLE,       # 闲置
	MOVING,     # 移动
	TALKING,    # 对话中
	SLEEPING    # 睡觉（不可交互）
}
var current_state: State = State.IDLE

# 时间相关（用于驱动作息）
var current_hour: int = 6  # 当前游戏时间（小时）
var daily_schedule: Dictionary  # 每日作息表（时间→行为）


# ==============================================
# 2. 初始化（_ready）
# ==============================================
func _ready():
	# 初始化作息表（示例：早上6点起床，8点去农场，12点去酒馆）
	daily_schedule = {
		6: {"action": "wake_up", "target_pos": Vector2(100, 200)},  # 起床后移动到目标点
		8: {"action": "go_farm", "target_pos": Vector2(300, 400)},
		12: {"action": "go_tavern", "target_pos": Vector2(500, 300)},
		22: {"action": "sleep", "target_pos": Vector2(100, 200)}
	}

	# 连接玩家交互信号（假设玩家进入NPC碰撞范围时触发）
	$InteractionArea.body_entered.connect(_on_player_enter)
	$InteractionArea.body_exited.connect(_on_player_exit)

	# 启动时间更新（每秒模拟游戏时间流逝，实际项目需和全局时间同步）
	await get_tree().create_timer(1.0).timeout
	_update_time()


# ==============================================
# 3. 时间驱动行为（核心逻辑）
# ==============================================
func _update_time():
	# 模拟游戏时间（每1秒=游戏10分钟，24小时循环）
	current_hour = (current_hour + 10/60) % 24  # 10分钟递增
	var hour_int = int(current_hour)  # 取整数小时

	# 检查是否到了作息表时间
	if daily_schedule.has(hour_int):
		var schedule = daily_schedule[hour_int]
		_execute_schedule(schedule)  # 执行对应行为

	# 循环更新时间
	await get_tree().create_timer(1.0).timeout
	_update_time()


func _execute_schedule(schedule: Dictionary):
	match schedule.action:
		"wake_up":
			current_state = State.IDLE
			$AnimationPlayer.play("wake_up")  # 播放起床动画
			await get_tree().create_timer(1.0).timeout  # 等待动画结束
			_move_to(schedule.target_pos)  # 移动到目标位置

		"go_farm", "go_tavern":
			current_state = State.MOVING
			_move_to(schedule.target_pos)

		"sleep":
			current_state = State.SLEEPING
			$AnimationPlayer.play("sleep")
			_move_to(schedule.target_pos)


# ==============================================
# 4. 移动逻辑（自动寻路到目标点）
# ==============================================
func _move_to(target_pos: Vector2):
	# 计算移动方向（简单直线移动，复杂项目需用A*寻路）
	var dir = (target_pos - global_position).normalized()
	velocity = dir * speed

	# 移动中更新动画
	$AnimationPlayer.play("walk")
	# 翻转精灵朝向（根据X方向）
	$Sprite2D.flip_h = dir.x < 0

	# 持续移动直到到达目标点（距离小于10像素时停止）
	while global_position.distance_to(target_pos) > 10:
		if current_state != State.MOVING:  # 若状态切换（如被玩家对话打断），停止移动
			velocity = Vector2.ZERO
			return
		await get_tree().physics_frame  # 每帧更新位置
		move_and_slide()

	# 到达目标后切换闲置状态
	velocity = Vector2.ZERO
	current_state = State.IDLE
	$AnimationPlayer.play("idle")


# ==============================================
# 5. 玩家交互逻辑（对话触发）
# ==============================================
var nearby_player: Node2D = null  # 附近的玩家

func _on_player_enter(body: Node2D):
	# 检测是否是玩家（假设玩家节点名含"Player"）
	if "Player" in body.name:
		nearby_player = body
		# 显示交互提示（如"按E对话"，需在场景添加Label节点）
		$HintLabel.visible = true
		$HintLabel.text = "按E和%s对话" % npc_name


func _on_player_exit(body: Node2D):
	if body == nearby_player:
		nearby_player = null
		$HintLabel.visible = false


func _input(event: InputEvent):
	# 玩家按E触发对话（仅当NPC处于可交互状态）
	if event.is_action_just_pressed("interact") and nearby_player and current_state in [State.IDLE, State.MOVING]:
		_start_talking()


func _start_talking():
	current_state = State.TALKING
	velocity = Vector2.ZERO  # 停止移动
	$AnimationPlayer.play("talk")  # 播放对话动画

	# 获取对话内容（实际项目需从对话配置文件读取，支持多段/好感度对话）
	var dialog = _get_dialog()
	# 调用全局对话UI显示内容（假设存在DialogUI单例）
	DialogUI.show_dialog(npc_name, dialog, _on_dialog_end)


func _get_dialog() -> String:
	# 简单示例：根据时间返回不同对话
	if current_hour < 12:
		return "早上好！今天天气不错~"
	elif current_hour < 18:
		return "下午好！你在农场忙什么呢？"
	else:
		return "晚上好！早点休息吧。"


func _on_dialog_end():
	# 对话结束后恢复状态
	current_state = State.IDLE
	$AnimationPlayer.play("idle")


# ==============================================
# 6. 物理更新（_physics_process）
# ==============================================
func _physics_process(delta: float):
	# 仅在移动状态下应用速度
	if current_state == State.MOVING:
		move_and_slide()
