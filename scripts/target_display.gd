class_name TargetDisplay
extends Node3D

# A sign that shows the colour the player should try to make.

# Sent when the typewriter has finished writing.
signal typing_done

# How many letters per second the typewriter writes.
@export var type_speed: float = 20.0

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
@onready var title_label = $TitleLabel
@onready var compare = $Compare

# Our own copy of the swatch material, so we can change its colour.
var swatch_material

# Where the hint text normally sits. The level intro moves it up
# into the space the swatch leaves, then it goes back here.
var hint_home_y

# The typewriter: the tween that writes, which label it is writing
# into, and the full text it will end up showing.
var type_tween
var typing_label = null
var typing_text = ""

# The tween that slides the sign to a new spot.
var slide_tween


func _ready():
	swatch_material = swatch.mesh.material.duplicate()
	swatch.material_override = swatch_material
	hint_home_y = hint_label.position.y
	show_target(target_name, target_amounts)


# Show a new target colour on the sign.
func show_target(new_name, new_amounts, new_mode = "paint"):
	target_name = new_name
	target_amounts = new_amounts
	target_mode = new_mode
	finish_typing()
	# Use the same maths as the bowl, so the target is always possible.
	target_colour = ColourMixer.mix(target_amounts, target_mode)
	swatch_material.albedo_color = target_colour
	# Put back what the level intro hid or changed.
	swatch.visible = true
	compare.visible = false
	title_label.text = "Make this colour:"
	hint_label.position.y = hint_home_y
	name_label.text = target_name
	# A new target means the old result and hint no longer apply.
	result_label.text = ""
	hint_label.text = ""


# Clear the sign for a welcome page or a level intro, then type the
# text out. Use await to wait until it has finished typing.
func show_intro(level_title, heading, text):
	finish_typing()
	level_label.text = level_title
	title_label.text = heading
	swatch.visible = false
	compare.visible = false
	name_label.text = ""
	result_label.text = ""
	# Use the empty space where the swatch was.
	hint_label.position.y = 0.13
	await type_text(hint_label, text)


# Ask the player to predict. The swatch is hidden, because it would
# give the answer away. Use await to wait until it has finished typing.
func show_prediction(question):
	finish_typing()
	title_label.text = "Predict!"
	swatch.visible = false
	result_label.text = ""
	hint_label.position.y = 0.13
	await type_text(hint_label, question)


# Show colours side by side, made with light and with paint, then type
# out what they show. Each row has a "name" and a "light" and "paint"
# recipe. Use await to wait until it has finished typing.
func show_comparison(heading, rows, text):
	finish_typing()
	title_label.text = heading
	swatch.visible = false
	name_label.text = ""
	result_label.text = ""
	hint_label.text = ""
	compare.visible = true
	for i in rows.size():
		var row = rows[i]
		# The nodes are called Row1Name, Row1Light, Row2Name and so on.
		var number = str(i + 1)
		compare.get_node("Row" + number + "Name").text = row["name"]
		set_quad_colour(compare.get_node("Row" + number + "Light"), ColourMixer.mix(row["light"], "light"))
		set_quad_colour(compare.get_node("Row" + number + "Paint"), ColourMixer.mix(row["paint"], "paint"))
	# The text goes under the colours.
	hint_label.position.y = -0.175
	await type_text(hint_label, text)


# Give a small square its own flat colour.
func set_quad_colour(quad, colour):
	var material = StandardMaterial3D.new()
	# Unshaded, so the colour looks the same whatever the lighting.
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = colour
	quad.material_override = material


# Write text into a label one letter at a time, like a typewriter.
# Use await to wait until it has finished.
func type_text(label, text):
	finish_typing()
	typing_label = label
	typing_text = text
	label.text = ""
	type_tween = create_tween()
	# tween_method calls type_step over and over with a number that
	# counts up from 0 to the length of the text.
	type_tween.tween_method(type_step, 0, text.length(), text.length() / type_speed)
	type_tween.finished.connect(finish_typing)
	await typing_done


# Show the first "count" letters of the text being typed.
func type_step(count):
	typing_label.text = typing_text.left(int(count))


# Stop typing and show the whole text straight away.
func finish_typing():
	if typing_label == null:
		return
	if type_tween:
		type_tween.kill()
	typing_label.text = typing_text
	typing_label = null
	typing_done.emit()


# Show the target colour again once the player has made it.
func reveal():
	swatch.visible = true
	hint_label.position.y = hint_home_y


# Glide the sign to a marker's position and direction.
# A time of 0 jumps there straight away.
func slide_to(spot, time = 0.8):
	if slide_tween:
		slide_tween.kill()
	if time == 0:
		position = spot.position
		rotation = spot.rotation
		return
	slide_tween = create_tween()
	# set_parallel() makes the move and the turn happen at the same time.
	slide_tween.set_parallel()
	slide_tween.tween_property(self, "position", spot.position, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	slide_tween.tween_property(self, "rotation", spot.rotation, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# Change the heading at the top of the sign, e.g. "Watch:".
func show_heading(text):
	title_label.text = text


# Show how well the player did, under the sign.
func show_result(text):
	finish_typing()
	result_label.text = text


# Show a tip under the score, e.g. "Try adding more yellow."
func show_hint(text):
	finish_typing()
	hint_label.text = text


# Show which level we are on, at the top of the sign.
func show_level(text):
	level_label.text = text
