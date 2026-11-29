class_name Orb
extends XRToolsPickable

# A glowing orb of colour that the player can pick up.

# The colours an orb can be. The name is used later by the bowl.
const COLOURS = {
	"cyan": Color(0, 1, 1),
	"magenta": Color(1, 0, 1),
	"yellow": Color(1, 1, 0),
	"red": Color(1, 0, 0),
	"green": Color(0, 1, 0),
	"blue": Color(0, 0, 1),
	"white": Color(1, 1, 1),
	"black": Color(0, 0, 0),
}

# Pick the colour of this orb in the Inspector.
@export_enum("cyan", "magenta", "yellow", "red", "green", "blue", "white", "black")
var colour_name: String = "cyan"

# How many seconds an orb waits on the floor before going home.
@export var drop_wait: float = 3.0

# Where the orb floats when it is waiting to be picked up.
var home_transform: Transform3D

# The controller that last held this orb, so the bowl can buzz that hand.
var last_controller = null

@onready var respawn_timer = $RespawnTimer


func _ready():
	# Run the XR Tools pickable setup first.
	super()
	set_colour()
	home_transform = global_transform

	# Listen to our own XR Tools signals and the timer.
	dropped.connect(_on_dropped)
	picked_up.connect(_on_picked_up)
	respawn_timer.timeout.connect(respawn_with_pop)


# Paint the orb in its colour.
func set_colour():
	var mesh = $MeshInstance3D
	# Make a copy of the material so each orb has its own colour.
	var material = mesh.mesh.material.duplicate()
	material.albedo_color = COLOURS[colour_name]
	material.emission = COLOURS[colour_name]
	mesh.material_override = material


# Turn this orb into a different colour, e.g. cyan into red,
# and send it back home.
func change_colour(new_name):
	# Let go of it first if a hand is holding it.
	if is_picked_up():
		drop()
	colour_name = new_name
	set_colour()
	respawn()
	pop_in()


# Show or hide the orb. White and black are only used with paint,
# so they hide in light mode.
func set_shown(shown):
	if is_picked_up():
		drop()
	# Send it home first. This also stops any respawn countdown, so a
	# hidden orb can't pop back by itself.
	respawn()
	visible = shown
	enabled = shown
	if shown:
		pop_in()


# Fly the orb by itself from its home to a spot, used for the
# "watch this" demo at the start of a level. Wait for it with await.
func fly_to(target_position):
	# Start from home and visible, even if it was just used.
	respawn()
	# Stop hands grabbing it in mid-air.
	enabled = false
	var above = target_position + Vector3(0, 0.25, 0)
	var tween = create_tween()
	# Up and over the bowl, slowing down at the top...
	tween.tween_property(self, "global_position", above, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# ...then drop in, speeding up like it's falling.
	tween.tween_property(self, "global_position", target_position, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished


# True when the orb is falling or rolling freely.
# It is not loose while held or while floating at home (both are frozen).
func is_loose():
	return not freeze


# Put the orb back where it started, floating and still.
func respawn():
	respawn_timer.stop()
	visible = true
	enabled = true
	freeze = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = home_transform


# Come back home with a little pop, instead of just appearing.
func respawn_with_pop():
	respawn()
	pop_in()


# Grow the orb from tiny to full size with a small bounce.
# We scale the mesh, not the orb itself, because physics bodies
# don't like being scaled.
func pop_in():
	var mesh = $MeshInstance3D
	mesh.scale = Vector3.ONE * 0.01
	var tween = create_tween()
	tween.tween_property(mesh, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Hide the orb, then bring it back home after a short wait.
func respawn_later(wait_seconds):
	visible = false
	# Stop hands grabbing it while it is hidden.
	enabled = false
	# Freeze it so it stops moving and the bowl does not count it again.
	freeze = true
	respawn_timer.start(wait_seconds)


# When the player lets go, start the countdown to go home.
func _on_dropped(_pickable):
	respawn_timer.start(drop_wait)


# If the player grabs it again, cancel the countdown.
func _on_picked_up(_pickable):
	respawn_timer.stop()
	last_controller = get_picked_up_by_controller()
	# A little tick so the player feels they have got it.
	Haptics.pulse(last_controller, 0.3, 0.04)
