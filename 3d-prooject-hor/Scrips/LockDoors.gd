extends Interactable

var toggle = false
var can_interact = true

@export var is_locked = true
@export var required_key = "required key"

@onready var animation_door = $"../AnimationPlayer"

func _ready() -> void:
	update_interaction_text()

func interact():
	if not can_interact:
		return
	# 修复2：锁定状态先尝试解锁，解锁成功后再开门
	if is_locked:
		attempt_unlock() 
	else:
		toggle_door()

func unlock_door():
	# 修复4：添加PlayerInventory空值检查
	if not PlayerInventory:
		print("错误：未找到PlayerInventory节点")
		return
	PlayerInventory.remove_item(required_key, 1)
	is_locked = false
	await get_tree().create_timer(0.5).timeout
	toggle_door()

func attempt_unlock():
	# 修复4：添加PlayerInventory空值检查
	if not PlayerInventory:
		print("错误：未找到PlayerInventory节点")
		return
	if PlayerInventory.has_item(required_key):
		unlock_door()
	else:
		# 可选：提示玩家缺少钥匙（提升体验）
		print("提示：缺少钥匙 - ", required_key)

func toggle_door():
	if not can_interact:
		return
	if toggle:
		close_door()
	else:
		open_door()

func close_door():
	can_interact = false # 修复3：关门时先禁用交互，避免重复触发
	animation_door.play("close")
	update_interaction_text()
	toggle = false
	await animation_door.animation_finished
	can_interact = true # 修复3：动画结束后恢复交互

func open_door():
	can_interact = false
	animation_door.play("open")
	update_interaction_text()
	toggle = true
	await animation_door.animation_finished
	can_interact = true 

func update_interaction_text():
	if is_locked:
		interaction_text = "E to open (need "+required_key+")"
	elif toggle:
		interaction_text = "E to "
	else:
		interaction_text = "E to "
