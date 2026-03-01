extends Node

signal dialogue_started
signal dialogue_finished

var dialogue_ui : CanvasLayer
var paper_dialogue_ui : Control

var current_dialogue = []
var dialogue_index = 0
var is_paper_dialogue = false
var current_paper_reference = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	dialogue_ui = preload("res://Scenes/Dialogue_UI.tscn").instantiate()
	add_child(dialogue_ui)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func start_dialogue(dialogue_key):
	var dialogue = get_dialogue(dialogue_key)
	if dialogue.is_empty():
		return
	current_dialogue = dialogue
	dialogue_index = 0
	is_paper_dialogue = is_paper_dialogue_key(dialogue_key)
	dialogue_ui.show_dialogue_box()
	show_next_dialogue()
	emit_signal("dialogue_started")

func show_next_dialogue():
	if dialogue_index>=current_dialogue.size():
		end_dialogue()
		return
	var dialogue_text = tr(current_dialogue[dialogue_index])
	if is_paper_dialogue:
		dialogue_ui.set_paper_dialogue_test(dialogue_text)
	else :
		dialogue_ui.set_dialogue_test(dialogue_text)
		
	dialogue_index+=1
func end_dialogue():
	current_dialogue=[]
	dialogue_ui.hide_dialogue_box()
	emit_signal("dialogue_finished") 

func is_paper_dialogue_key(key):
	var paper_keys= ["paper1"]
	return key in paper_keys

func get_dialogue(key):
	match key:
		"PAUSEGAME" :return ["paper1"]
		"paper1":return["SOME_STORY"]
	return []
func _input(event: InputEvent) -> void:
	if not current_dialogue.is_empty():
		if event.is_action_pressed("ui_accept"):
			show_next_dialogue()
		elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
			show_next_dialogue() 
