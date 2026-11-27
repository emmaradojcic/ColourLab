class_name QuizPanel
extends Node3D

# Three answer buttons that pop up when the game asks the player to
# predict what a mix will make. Listen to "answered" to get the choice.

# Sent when the player picks an answer. index is 0, 1 or 2.
signal answered(index)

# How long the panel takes to pop up.
@export var pop_time: float = 0.3

@onready var buttons = [$Answer1, $Answer2, $Answer3]

# True while a question is being asked. Presses are ignored otherwise,
# so poking the hidden panel does nothing.
var asking = false


func _ready():
	for i in buttons.size():
		# bind(i) adds the button's number to the signal, so we know
		# which answer was pressed.
		buttons[i].button_pressed.connect(_on_answer_pressed.bind(i))
	visible = false


# Pop up with three choices. Each choice has a "name" and a "colour".
func ask(choices):
	for i in buttons.size():
		buttons[i].set_label(choices[i]["name"])
		buttons[i].set_colour(choices[i]["colour"])
	asking = true
	visible = true
	# Grow from tiny to full size, with a little overshoot (TRANS_BACK).
	scale = Vector3.ONE * 0.01
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector3.ONE, pop_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_answer_pressed(_button, index):
	if not asking:
		return
	asking = false
	visible = false
	answered.emit(index)
