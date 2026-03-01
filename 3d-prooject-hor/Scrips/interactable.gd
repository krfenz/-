class_name  Interactable
extends Node

@export var interaction_text="E to interact"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
func interact():
	print("interact",name)
	
func get_interaction_text()->String:
	return interaction_text
