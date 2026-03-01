extends Area3D

@onready var animation_player:AnimationPlayer = $"../AnimationPlayer"
@export var interaction_text= "E to open drawer"
var toggle = false

func interact():
	toggle=!toggle
	if toggle:
		animation_player.play("open")
	else :
		animation_player.play_backwards("open")
		
func get_interaction_text() -> String:
	return interaction_text
