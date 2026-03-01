extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible=false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		get_tree().paused =!get_tree().paused
		visible=get_tree().paused
		if get_tree().paused:
			Input.set_mouse_mode(Input.MouseMode.MOUSE_MODE_VISIBLE)
		else :
			Input.set_mouse_mode(Input.MouseMode.MOUSE_MODE_CAPTURED)
