class_name HandTrackingBridge
extends Node

# Lets the player use their real hands instead of the controllers.
#
# The Quest tracks every joint of the player's hands, but the game is
# built on XR Tools, which listens to controllers. When the controllers
# are off, this script copies the hands into the controllers:
#   - the virtual hand moves to where the real hand is,
#   - a fist or a pinch counts as pressing grip, so grabbing just works,
#   - the whole hand presses buttons, not just the fingertip.
# When the controllers are switched on again, this script puts things back.

# The controllers (XRController3D nodes) and their fingertips.
var left_controller: XRController3D
var right_controller: XRController3D
var left_fingertip: Node3D
var right_fingertip: Node3D

# Where each fingertip normally sits on the controller, so we can put it
# back when the controllers are used again.
var fingertip_home = {}

# Where the XR Tools hand model's wrist is, measured from the controller.
# The model's fingers point forward (-Z) and its thumb points up (+Y).
const MODEL_WRIST = Vector3(0.01, 0.0, 0.077)

# With hands, the button-pressing zone covers the whole hand: a ball this
# big (in metres) around the middle of the hand model.
const HAND_PRESS_RADIUS = 0.07
const HAND_PRESS_CENTRE = Vector3(0.0, 0.0, -0.01)

# The fingertip's normal size with controllers.
var fingertip_radius = 0.02


func setup(left: XRController3D, right: XRController3D):
	left_controller = left
	right_controller = right
	left_fingertip = left.get_node("Fingertip")
	right_fingertip = right.get_node("Fingertip")
	fingertip_home[left_fingertip] = left_fingertip.transform
	fingertip_home[right_fingertip] = right_fingertip.transform
	for fingertip in [left_fingertip, right_fingertip]:
		var shape = fingertip.get_node("CollisionShape3D")
		fingertip_radius = shape.shape.radius
		# Both fingertips share one shape, so give each its own copy
		# before changing its size.
		shape.shape = shape.shape.duplicate()
	# Run before everything else each frame, so XR Tools reads the hand
	# values we set this frame, not last frame's.
	process_priority = -100


func _process(_delta):
	update_hand("left", left_controller, left_fingertip)
	update_hand("right", right_controller, right_fingertip)


func update_hand(side, controller, fingertip):
	var controller_tracker = XRServer.get_tracker(side + "_hand")
	var hand_tracker = XRServer.get_tracker("/user/hand_tracker/" + side)
	if controller_tracker == null or hand_tracker == null:
		return

	# A real controller is being used: back to the small fingertip, and stop.
	if controller_tracker.profile != "/interaction_profiles/none" and controller_tracker.profile != "":
		set_press_zone(fingertip, false)
		fingertip.monitorable = true
		return

	# The hand is out of view of the headset's cameras. Switch its press
	# zone off, so a hand that vanished on top of a button doesn't keep
	# holding it down.
	if not hand_tracker.has_tracking_data:
		fingertip.monitorable = false
		return
	fingertip.monitorable = true
	set_press_zone(fingertip, true)

	# Joint positions are measured from the XROrigin3D, like the controllers.
	var palm = hand_tracker.get_hand_joint_transform(XRHandTracker.HAND_JOINT_PALM)
	var wrist = joint(hand_tracker, XRHandTracker.HAND_JOINT_WRIST)
	var middle_knuckle = joint(hand_tracker, XRHandTracker.HAND_JOINT_MIDDLE_FINGER_PHALANX_PROXIMAL)
	var index_knuckle = joint(hand_tracker, XRHandTracker.HAND_JOINT_INDEX_FINGER_PHALANX_PROXIMAL)
	var little_knuckle = joint(hand_tracker, XRHandTracker.HAND_JOINT_PINKY_FINGER_PHALANX_PROXIMAL)

	# Work out which way the real hand points from the joint positions:
	# "forward" is wrist to knuckles, "thumb side" is little knuckle to index
	# knuckle. Then turn the model so its fingers point forward (-Z) and its
	# thumb side points up (+Y), the same as the model was made.
	var forward = (middle_knuckle - wrist).normalized()
	var thumb_side = (index_knuckle - little_knuckle).normalized()
	var z = -forward
	var x = thumb_side.cross(z).normalized()
	var y = z.cross(x)
	var controller_basis = Basis(x, y, z)

	# Put the controller where the model's wrist lands on the real wrist.
	var position = wrist - controller_basis * MODEL_WRIST
	controller_tracker.set_pose("default", Transform3D(controller_basis, position),
		Vector3.ZERO, Vector3.ZERO, XRPose.XR_TRACKING_CONFIDENCE_HIGH)

	# Fist or pinch = grip (to grab), pinch = trigger (curls the index finger).
	var fist = fist_amount(hand_tracker, palm)
	var pinch = pinch_amount(hand_tracker)
	controller_tracker.set_input("grip", max(fist, pinch))
	controller_tracker.set_input("trigger", pinch)


# Make the button-pressing zone cover the whole hand (true), or go back
# to the small fingertip used with controllers (false).
func set_press_zone(fingertip, whole_hand):
	var shape = fingertip.get_node("CollisionShape3D").shape
	if whole_hand:
		shape.radius = HAND_PRESS_RADIUS
		fingertip.position = HAND_PRESS_CENTRE
	else:
		shape.radius = fingertip_radius
		fingertip.transform = fingertip_home[fingertip]


# The position of one joint of the real hand.
func joint(hand_tracker, which):
	return hand_tracker.get_hand_joint_transform(which).origin


# How much the hand is closed into a fist, from 0 (open) to 1 (fist).
# Uses how close the middle and ring fingertips are to the palm.
func fist_amount(hand_tracker, palm):
	var middle = hand_tracker.get_hand_joint_transform(XRHandTracker.HAND_JOINT_MIDDLE_FINGER_TIP).origin
	var ring = hand_tracker.get_hand_joint_transform(XRHandTracker.HAND_JOINT_RING_FINGER_TIP).origin
	var distance = (middle.distance_to(palm.origin) + ring.distance_to(palm.origin)) / 2.0
	# About 9 cm when open, about 4 cm in a fist.
	return clamp((0.09 - distance) / 0.05, 0.0, 1.0)


# How much the thumb and index finger are pinched, from 0 to 1.
func pinch_amount(hand_tracker):
	var thumb = hand_tracker.get_hand_joint_transform(XRHandTracker.HAND_JOINT_THUMB_TIP).origin
	var index = hand_tracker.get_hand_joint_transform(XRHandTracker.HAND_JOINT_INDEX_FINGER_TIP).origin
	var distance = thumb.distance_to(index)
	# Touching is about 1 cm, apart is 5 cm or more.
	return clamp((0.05 - distance) / 0.035, 0.0, 1.0)
