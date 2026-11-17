class_name TargetDisplay
extends Node3D

# A sign that shows the colour the player should try to make.

# The name shown under the colour, e.g. "Green".
@export var target_name: String = "Green"

# The recipe for the target, in the same form as the bowl's amounts.
@export var target_amounts: Dictionary = {"cyan": 1, "yellow": 1}

# Whether the target is made with "paint" or "light".
var target_mode = "paint"

# The actual colour, worked out from the recipe.
var target_colour: Color

@onready var swatch = $Swatch
@onready var name_label = $NameLabel
@onready var result_label = $ResultLabel
@onready var hint_label = $HintLabel
@onready var level_label = $LevelLabel

# Our own copy of the swatch material, so we can change its colour.
var swatch_material


func _ready():
	swatch_material = swatch.mesh.material.duplicate()
	swatch.material_override = swatch_material
	show_target(target_name, target_amounts)


# Show a new target colour on the sign.
func show_target(new_name, new_amounts, new_mode = "paint"):
	target_name = new_name
	target_amounts = new_amounts
	target_mode = new_mode
	# Use the same maths as the bowl, so the target is always possible.
	target_colour = ColourMixer.mix(target_amounts, target_mode)
	swatch_material.albedo_color = target_colour
	name_label.text = target_name
	# A new target means the old result and hint no longer apply.
	result_label.text = ""
	hint_label.text = ""


# Show how well the player did, under the sign.
func show_result(text):
	result_label.text = text


# Show a tip under the score, e.g. "Try adding more yellow."
func show_hint(text):
	hint_label.text = text


# Show which level we are on, at the top of the sign.
func show_level(text):
	level_label.text = text
