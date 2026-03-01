extends CanvasLayer

@onready var dialogue_box: NinePatchRect = $Control/NinePatchRect
@onready var regular_dialogue_label: RichTextLabel = $Control/NinePatchRect/RichTextLabel
@onready var paper_dialogue_label: RichTextLabel = $Control/NinePatchRect/RichTextLabel2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not regular_dialogue_label:
		push_error("not find richtextlabel in ninepatchrect")
	if not paper_dialogue_label:
		push_error("not find richtextlabel2 in ninepatchrect")

func hide_dialogue_box():
	dialogue_box.visible = false

func show_dialogue_box():
	dialogue_box.visible = true
	regular_dialogue_label.text = ""
	paper_dialogue_label.text = ""

func set_dialogue_text(text):
	regular_dialogue_label.visible = true
	paper_dialogue_label.visible = false
	regular_dialogue_label.text = text

func set_paper_dialogue_text(text):
	regular_dialogue_label.visible = false
	paper_dialogue_label.visible = true
	paper_dialogue_label.text = text

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
