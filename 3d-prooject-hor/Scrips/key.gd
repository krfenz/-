extends Interactable
@export var key_name="required key"
@export var key_description = "secret door"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interaction_text = "E to pick up " + key_name 

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func interact():
	# 修复1：先检查PlayerInventory是否存在（找不到背包就捡不了）
	if not PlayerInventory:
		print("错误：没找到PlayerInventory节点")
		return
	
	PlayerInventory.add_item(key_name,1)
	
	# 修复2：计时器逗号改小数点（0,2 → 0.2），否则计时器失效，钥匙不消失
	await get_tree().create_timer(0.2).timeout
	queue_free()
