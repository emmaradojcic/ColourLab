class_name PressButton
extends XRToolsInteractableAreaButton

# A button you press down with your fingertip.
# XR Tools does the pressing. We just add a text label and a colour.
# Listen to the "button_pressed" signal to know when it is pressed.

# The words shown above the button.
@export var label_text: String = "Button"

# The colour of the part you press.
@export var button_colour: Color = Color(0.85, 0.2, 0.2)

# The shape of the part you press, so different buttons are easy to tell apart.
@export_enum("round", "square") var button_shape: String = "round"


func _ready():
	# Run the XR Tools button setup first.
	super()
	$Label3D.text = label_text

	# Give this button its own copy of the material in its colour.
	var top = $ButtonTop
	var material = top.mesh.material.duplicate()
	material.albedo_color = button_colour
	# A soft glow in the same colour, like an arcade button.
	material.emission = button_colour
	top.material_override = material

	# Swap the round top for a square block if asked.
	if button_shape == "square":
		var box = BoxMesh.new()
		box.size = Vector3(0.06, 0.02, 0.06)
		top.mesh = box


# XR Tools calls this when something pushes into the button. We run its
# normal code, then add a tiny buzz in the hand that pressed it and a
# click from the button itself.
func _on_button_entered(item: Node3D) -> void:
	super(item)
	Haptics.pulse_holder(item, 0.3, 0.04)
	click()


# Play the click sound from the button.
func click():
	Sound.play(self, "res://sounds/click.wav")


# Change the colour of the part you press while the game is running.
func set_colour(colour):
	button_colour = colour
	$ButtonTop.material_override.albedo_color = colour
	$ButtonTop.material_override.emission = colour


# Change the words above the button while the game is running.
func set_label(text):
	label_text = text
	$Label3D.text = text
