class_name Torch
extends XRToolsPickable

# A coloured torch the player can pick up and point at the wall.
# Its beam is a SpotLight3D. Where beams overlap, Godot adds the lights
# together, so red + green really does make yellow on the wall.

# The colour of this torch's light. Light primaries only.
@export_enum("red", "green", "blue") var colour_name: String = "red"

# How many seconds a dropped torch waits before going back to its stand.
@export var drop_wait: float = 3.0

# Where the torch rests on its stand.
var home_transform: Transform3D

@onready var beam = $Beam
@onready var lens = $Lens
@onready var respawn_timer = $RespawnTimer


func _ready():
	# Run the XR Tools pickable setup first.
	super()
	var colour = Orb.COLOURS[colour_name]
	beam.light_color = colour
	# Give the lens its own glowing material in the torch's colour.
	var material = lens.mesh.material.duplicate()
	material.albedo_color = colour
	material.emission = colour
	lens.material_override = material

	home_transform = global_transform
	dropped.connect(_on_dropped)
	picked_up.connect(_on_picked_up)
	respawn_timer.timeout.connect(respawn)


# Put the torch back on its stand, still.
func respawn():
	respawn_timer.stop()
	freeze = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = home_transform


# Show or hide the torch. Torches are only used in light mode.
# Hiding the torch also hides its SpotLight3D, so the beam goes off.
func set_shown(shown):
	if is_picked_up():
		drop()
	respawn()
	visible = shown
	enabled = shown


# When the player lets go, start the countdown to go home.
func _on_dropped(_pickable):
	respawn_timer.start(drop_wait)


# If the player grabs it again, cancel the countdown.
func _on_picked_up(_pickable):
	respawn_timer.stop()
	# A little tick so the player feels they have got it.
	Haptics.pulse(get_picked_up_by_controller(), 0.3, 0.04)
