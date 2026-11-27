class_name PointerArrow
extends Node3D

# A glowing arrow that bounces above something the player should press,
# so they know what to do next.

# How far above the target the arrow floats.
@export var height: float = 0.13

# How far up and down the arrow bounces.
@export var bounce: float = 0.03

# How many seconds one bounce up (or down) takes.
@export var bounce_time: float = 0.4

# The bouncing animation, so we can stop it.
var bounce_tween


func _ready():
	visible = false


# Float above the target and start bouncing.
func point_at(target):
	global_position = target.global_position + Vector3(0, height, 0)
	visible = true
	if bounce_tween:
		bounce_tween.kill()
	var low_y = position.y
	# set_loops() with no number repeats the tween forever.
	bounce_tween = create_tween().set_loops()
	bounce_tween.tween_property(self, "position:y", low_y + bounce, bounce_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bounce_tween.tween_property(self, "position:y", low_y, bounce_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# Hide the arrow and stop bouncing.
func stop():
	visible = false
	if bounce_tween:
		bounce_tween.kill()
