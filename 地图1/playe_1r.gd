extends CharacterBody2D

# 基础属性
@export var max_hp: int = 100  # 最大生命值
@export var move_speed: float = 300  # 移动速度
var current_hp: int = max_hp  # 当前生命值

# 状态管理（用枚举定义清晰的状态类型）
enum State {
	IDLE,       # 闲置
	MOVING,     # 移动
	ATTACKING,  # 攻击
	HURT,       # 受伤
	DEAD        # 死亡
}
var current_state: State = State.IDLE  # 默认闲置

func _physics_process(delta: float) -> void:
	# 根据状态判断是否允许移动（死亡/攻击时无法移动）
	if current_state in [State.DEAD, State.ATTACKING, State.HURT]:
		velocity = Vector2.ZERO  # 停止移动
		move_and_slide()
		return
	
	
	# ...（前面的移动逻辑）

	# 检测周围可交互物体（用Area2D检测交互范围）
	var interact_area: Area2D = $InteractArea
	var interactables: Array = interact_area.get_overlapping_bodies()
	current_interactable = interactables[0] if interactables.size() > 0 else null

	# 获取输入方向（-1到1的向量，处理斜向移动时的速度归一化）
	var input_dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	input_dir = input_dir.normalized()  # 确保斜向移动速度和横向一致

	# 计算移动向量
	velocity = input_dir * move_speed

	# 状态切换：有输入时移动，无输入时闲置
	if input_dir.length_squared() > 0:  # 向量长度大于0 = 有输入
		current_state = State.MOVING
		# （可选）让角色朝向移动方向（俯视角可能不需要旋转，2D角色可用精灵翻转代替）
		$Sprite2D.flip_h = input_dir.x < 0  # 水平方向反转精灵
	else:
		current_state = State.IDLE

	# 应用移动（CharacterBody2D自带的碰撞移动函数）
	move_and_slide()
	
@export var attack_cooldown: float = 0.5  # 攻击冷却时间
var last_attack_time: float = 0  # 上次攻击时间

func _input(event: InputEvent) -> void:
	# 检测攻击输入（如鼠标左键），且不在冷却/非可攻击状态
	if event.is_action_just_pressed("attack") and current_state not in [State.DEAD, State.HURT]and Time.get_ticks_msec() - last_attack_time > attack_cooldown * 1000:
		
		current_state = State.ATTACKING
		last_attack_time = Time.get_ticks_msec()
		
		# 触发攻击动画（假设用AnimationPlayer控制动画）
		$AnimationPlayer.play("attack")
		
		# （关键）攻击判定：检测前方敌人并造成伤害
		attack_detect()
		
		
	  # ...（前面的攻击输入逻辑）

	# 交互输入（如按E）
	if event.is_action_just_pressed("interact") and current_interactable != null:
		# 调用交互物体的交互方法（假设物体有interact()函数）
		if current_interactable.has_method("interact"):
			current_interactable.interact(self)  # 传入玩家自身作为参数


func attack_detect() -> void:
	# 用碰撞形状检测攻击范围内的敌人（需在场景中添加Area2D作为攻击范围）
	var attack_area: Area2D = $AttackArea
	var enemies: Array = attack_area.get_overlapping_bodies()  # 获取范围内的碰撞体
	
	for enemy in enemies:
		if enemy.has_method("take_damage"):  # 检测敌人是否有受伤方法
			enemy.take_damage(20)  # 造成20点伤害
			
func take_damage(damage: int) -> void:
	if current_state == State.DEAD:
		return  # 已死亡不重复受伤
	
	current_hp -= damage
	current_state = State.HURT  # 切换到受伤状态
	$AnimationPlayer.play("hurt")  # 播放受伤动画
	
	# 生命值归0时触发死亡
	if current_hp <= 0:
		die()


func die() -> void:
	current_state = State.DEAD
	$AnimationPlayer.play("dead")  # 播放死亡动画
	velocity = Vector2.ZERO  # 停止移动
	# （可选）禁用碰撞体，避免死亡后继续被攻击
	$CollisionShape2D.set_deferred("disabled", true)
	
var current_interactable: Node2D = null  # 当前可交互的物体





  
