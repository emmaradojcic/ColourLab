class_name Haptics

# Short buzzes on the controllers, so actions can be felt as well as seen.
# They only do something on a real headset with controllers.


# Buzz one controller. strength is from 0 to 1, duration and delay are
# in seconds. A delay lets you line up a pattern, like a double buzz.
static func pulse(controller, strength, duration, delay = 0.0):
	if controller is XRController3D:
		# "haptic" is the vibration output in openxr_action_map.tres.
		# A frequency of 0 means "use the controller's normal buzz".
		controller.trigger_haptic_pulse("haptic", 0.0, strength, duration, delay)


# Buzz the controller that this node belongs to, e.g. a fingertip.
static func pulse_holder(node, strength, duration):
	# Walk up the scene tree until we find the controller.
	while node != null and not node is XRController3D:
		node = node.get_parent()
	pulse(node, strength, duration)


# A "ta-da" double buzz on every controller, for a success.
static func celebrate(tree):
	for controller in tree.root.find_children("*", "XRController3D", true, false):
		pulse(controller, 0.6, 0.08)
		pulse(controller, 0.9, 0.12, 0.15)
