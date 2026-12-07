extends Node3D

var xr_interface: XRInterface

func _ready():
	xr_interface = XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		print("OpenXR initialized successfully")

		# Turn off v-sync!
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

		# Change our main viewport to output to the HMD
		get_viewport().use_xr = true

		# When the headset starts showing the game, turn the room so the
		# table is straight in front of the player, whichever way they face.
		xr_interface.session_begun.connect(_face_the_table)
		# The headset's own "recenter" also brings the table back in front.
		xr_interface.pose_recentered.connect(_face_the_table)

		# Let the player use their real hands when the controllers are off.
		var bridge = HandTrackingBridge.new()
		add_child(bridge)
		bridge.setup($XROrigin3D/LeftHand, $XROrigin3D/RightHand)
	else:
		print("OpenXR not initialized, please check if your headset is connected")


# Safety net: if the player somehow falls through the floor (e.g. the
# headset's tracking jumps when the game starts), put them back at the table.
func _physics_process(_delta):
	var origin = $XROrigin3D
	if origin.global_position.y < -2.0:
		print("Player fell through the floor, putting them back")
		origin.global_position = Vector3.ZERO
		var body = origin.get_node("PlayerBody")
		body.velocity = Vector3.ZERO


# Make the way the player is facing now count as "forward" in the game.
# RESET_BUT_KEEP_TILT only turns left/right, and true keeps their real
# height, so tall and short players still see the table at the right level.
func _face_the_table():
	XRServer.center_on_hmd(XRServer.RESET_BUT_KEEP_TILT, true)
