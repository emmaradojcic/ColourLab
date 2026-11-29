class_name Bowl
extends Node3D

# The mixing bowl. It catches orbs that are dropped into it.

# Sent when an orb lands in the bowl. Other scripts can listen for this.
signal colour_added(colour_name)

# How many seconds before an orb comes back after going in the bowl.
@export var orb_return_wait: float = 1.5

# How many seconds the liquid takes to fade to a new colour.
@export var colour_fade_time: float = 0.6

# The colour of the liquid when the bowl is empty.
# Empty paint is a plain grey. Empty light is dark, because there is no light yet.
const EMPTY_PAINT_COLOUR = Color(0.6, 0.6, 0.6)
const EMPTY_LIGHT_COLOUR = Color(0.05, 0.05, 0.05)

@onready var catcher = $Catcher
@onready var liquid = $Liquid
@onready var splash = $Splash
@onready var burst = $Burst

# How many parts of each colour are in the bowl, e.g. {"cyan": 2}.
var amounts = {}

# Which rules the bowl mixes with: "paint" or "light".
var mode = "paint"

# Our own copy of the liquid material, so we can change its colour.
var liquid_material

# The fade that is playing right now, if any.
var colour_tween

# Our own copy of the splash settings, so we can change the droplet colour.
var splash_material

# The same for the bigger success burst.
var burst_material


func _ready():
	liquid_material = liquid.mesh.material.duplicate()
	liquid.material_override = liquid_material
	splash_material = splash.process_material.duplicate()
	splash.process_material = splash_material
	burst_material = burst.process_material.duplicate()
	burst.process_material = burst_material


func _physics_process(_delta):
	# Check every orb that is inside the bowl right now.
	for body in catcher.get_overlapping_bodies():
		# Only take orbs that are loose (not held or floating at home).
		if body is Orb and body.is_loose():
			add_orb(body)


# Take one orb into the bowl.
func add_orb(orb):
	# Add one part of this colour.
	amounts[orb.colour_name] = amounts.get(orb.colour_name, 0) + 1
	print("Added ", orb.colour_name, "  bowl now has ", amounts)
	update_liquid()
	play_splash(Orb.COLOURS[orb.colour_name])
	play_sound(orb.colour_name)
	# A soft bump in the hand that threw it.
	Haptics.pulse(orb.last_controller, 0.5, 0.08)
	colour_added.emit(orb.colour_name)
	# Hide the orb and send it back to its starting spot soon.
	orb.respawn_later(orb_return_wait)


# A burst of droplets in the colour of the orb that just landed.
func play_splash(colour):
	splash_material.color = colour
	# restart() fires the one-shot burst again from the beginning.
	splash.restart()


# Play this colour's note, e.g. sounds/cyan.wav, from inside the bowl.
func play_sound(colour_name):
	Sound.play(splash, "res://sounds/" + colour_name + ".wav")


# A big burst in the target colour and a "ta-da", for a success.
func celebrate(colour):
	burst_material.color = colour
	burst.restart()
	Sound.play(splash, "res://sounds/success.wav")


# Work out the mixed colour and show it on the liquid.
func update_liquid():
	var mixed_colour = get_colour()

	# Stop the old fade if a new orb lands before it finishes.
	if colour_tween:
		colour_tween.kill()

	# Fade smoothly from the current colour to the new one.
	colour_tween = create_tween()
	# The liquid uses shaders/liquid.gdshader, so we fade its liquid_colour setting.
	colour_tween.tween_property(liquid_material, "shader_parameter/liquid_colour", mixed_colour, colour_fade_time)


# The colour of what is in the bowl right now.
func get_colour():
	if amounts.is_empty():
		if mode == "light":
			return EMPTY_LIGHT_COLOUR
		return EMPTY_PAINT_COLOUR
	return ColourMixer.mix(amounts, mode)


# Throw away everything in the bowl.
func empty():
	amounts = {}
	print("Bowl emptied")
	update_liquid()


# Change between paint rules and light rules.
# The old mix makes no sense with new rules, so empty the bowl too.
func set_mode(new_mode):
	mode = new_mode
	print("Bowl now mixes ", mode)
	empty()


# Called by the Empty button's signal (connected in main.tscn).
func _on_empty_button_pressed(_button):
	empty()
