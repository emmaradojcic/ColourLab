class_name Torch
extends XRToolsPickable

# A coloured torch the player can pick up and point at the wall.
# Its beam is a SpotLight3D. Where beams overlap, Godot adds the lights
# together, so red + green really does make yellow on the wall.
#
# When the player lets go, the torch stays frozen where they left it
# (Release Mode is "Frozen" in torch.tscn), still shining. So they can
# aim one torch, let go, then aim the next one.
#
# The beam is off while the torch rests on the rack, and turns on when
# the player picks it up. Otherwise the resting torches would already
# mix on the wall and give away the answer to the prediction question.

# The colour of this torch's light. Light primaries only.
@export_enum("red", "green", "blue") var colour_name: String = "red"

# Where the torch rests on the rack.
var home_transform: Transform3D

@onready var beam = $Beam
@onready var lens = $Lens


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
	picked_up.connect(_on_picked_up)
	set_beam(false)


# Turn the torch's light on or off.
func set_beam(on):
	beam.visible = on


# True if the torch's light is on.
func is_beam_on():
	return beam.visible


# Put the torch back on the rack, still, with its light off.
func respawn():
	freeze = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = home_transform
	set_beam(false)


# Show or hide the torch. Torches are only used in light mode.
# Hiding the torch also hides its SpotLight3D, so the beam goes off.
func set_shown(shown):
	if is_picked_up():
		drop()
	respawn()
	visible = shown
	enabled = shown


func _on_picked_up(_pickable):
	# Picking it up switches the light on. It stays on when let go.
	set_beam(true)
	# A little tick so the player feels they have got it.
	Haptics.pulse(get_picked_up_by_controller(), 0.3, 0.04)
