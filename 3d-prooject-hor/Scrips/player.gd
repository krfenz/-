extends CharacterBody3D

# 核心参数（加类型声明避免null）
@export var walk_speed: float = 5.0
@export var jump_force: float = 5.0
@export var mouse_sensitivity: float = 0.002
@export var run_speed: float = 10.0

# 严格匹配你的场景树（无Head节点）
@onready var camera: Camera3D = $Camera3D
@onready var interaction_ray: RayCast3D = $Camera3D/IntercationRay
@onready var interaction_ui: Control = $UI/InteractionPrompt
@onready var animation_player:AnimationPlayer=$AnimationPlayer
var current_interactable = null
var toggle_light=false
enum State{
	IDLE,
	WALKING,
	RUNNING,
	JUMPING
}
var current_state: State = State.IDLE
var gravity: float = 9.8
var current_input_dir = Vector3.ZERO

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	interaction_ui.visible = false

func _physics_process(delta: float) -> void:
	current_input_dir = get_input_direction()
	
	match current_state:
		State.IDLE:
			process_idle_state(delta)
		State.WALKING:
			process_walking_state(delta)
		State.RUNNING:
			process_running_state(delta)
		State.JUMPING:
			process_jumping_state(delta)
	
	move_and_slide()
	check_interaction()

func process_idle_state(delta: float):
	apply_gravity(delta)
	velocity.x = move_toward(velocity.x, 0.0, walk_speed * delta * 5)
	velocity.z = move_toward(velocity.z, 0.0, walk_speed * delta * 5)
	
	if current_input_dir != Vector3.ZERO:
		current_state = State.WALKING
	if Input.is_action_just_pressed("jump") and is_on_floor():
		trigger_jump()

func process_walking_state(delta: float):
	apply_gravity(delta)
	velocity.x = current_input_dir.x * walk_speed
	velocity.z = current_input_dir.z * walk_speed
	
	if current_input_dir == Vector3.ZERO:
		current_state = State.IDLE
	elif Input.is_action_pressed("run"):
		current_state = State.RUNNING
	elif Input.is_action_just_pressed("jump") and is_on_floor():
		trigger_jump()

func process_running_state(delta: float):
	apply_gravity(delta)
	velocity.x = current_input_dir.x * run_speed
	velocity.z = current_input_dir.z * run_speed
	
	if current_input_dir == Vector3.ZERO:
		current_state = State.IDLE
	elif not Input.is_action_pressed("run"):
		current_state = State.WALKING
	elif Input.is_action_just_pressed("jump") and is_on_floor():
		trigger_jump()

func process_jumping_state(delta: float):
	apply_gravity(delta)
	var move_speed = run_speed if Input.is_action_pressed("run") else walk_speed
	velocity.x = current_input_dir.x * move_speed
	velocity.z = current_input_dir.z * move_speed
	
	if is_on_floor():
		current_state = State.IDLE

func apply_gravity(delta: float):
	if not is_on_floor():
		velocity.y -= gravity * delta

func trigger_jump():
	velocity.y = jump_force
	current_state = State.JUMPING

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		# 修复1：绕玩家（根节点）的世界Y轴旋转（避免斜转）
		rotate_y(-event.relative.x * mouse_sensitivity)
		# 修复2：直接计算+限制X轴角度，移除rotate_x（无抖动）
		camera.rotation.x = clamp(
			camera.rotation.x - event.relative.y * mouse_sensitivity,
			deg_to_rad(-89),  # 避免90°万向节死锁
			deg_to_rad(89)
		)
	if Input.is_action_just_pressed("interact") and current_interactable:
		current_interactable.interact()
	if Input.is_action_just_pressed("turn_on_light"): 
		toggle_light=!toggle_light
		if toggle_light:
			animation_player.play("turnLight")
		else :
			animation_player.play_backwards("turnLight")
# 输入方向（基于Camera3D的旋转，无Head）
func get_input_direction() -> Vector3:
	var input_dir = Vector3.ZERO
	input_dir.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.z = Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	input_dir = input_dir.normalized()
	
	if input_dir != Vector3.ZERO:
		# 修复：基于玩家根节点的旋转（而非Camera3D），移动更稳定
		input_dir = input_dir.rotated(Vector3.UP, global_rotation.y)
	
	return input_dir
func check_interaction():
	if interaction_ray.is_colliding():
		var collider = interaction_ray.get_collider()
		if collider and collider.has_method("interact"):
			if current_interactable != collider:
				current_interactable = collider
				show_interaction_prompt(collider.get_interaction_text())
		else:
			hide_interaction_prompt()
	else:
		hide_interaction_prompt()

func show_interaction_prompt(text):
	interaction_ui.get_node("Label").text = text
	interaction_ui.visible = true

func hide_interaction_prompt():
	current_interactable = null
	interaction_ui.visible = false
