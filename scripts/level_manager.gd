extends Node

# Runs the game: checks the player's mix against the target.
# Later this will also move between levels.

# The scene's bowl and target sign. Set these in the Inspector.
@export var bowl: Bowl
@export var target_display: TargetDisplay

# The colours the player has orbs for. Hints only suggest these.
const ORB_COLOURS = ["cyan", "magenta", "yellow"]


# Called by the Done button's signal (connected in main.tscn).
func _on_done_button_pressed(_button):
	check_mix()


# Compare the bowl with the target and show a score.
func check_mix():
	if bowl.amounts.is_empty():
		target_display.show_result("The bowl is empty!")
		target_display.show_hint("Drop some orbs in first.")
		return

	var score = ColourMixer.score(bowl.get_colour(), target_display.target_colour)
	print("Score: ", score)
	target_display.show_result(str(score) + "%  " + get_message(score))
	target_display.show_hint(get_hint(score))


# A tip that points the player towards the target colour.
func get_hint(score):
	if score == 100:
		return ""

	var target_amounts = target_display.target_amounts

	# A colour that is not in the target can never be mixed away,
	# so the only fix is to start again.
	for colour_name in bowl.amounts:
		if target_amounts.get(colour_name, 0) == 0:
			return "There's no " + colour_name + " in this colour. Empty the bowl and start again."

	# Pretend to add one more orb of each colour, and see which
	# one would get closest to the target.
	var best_colour = ""
	var best_score = score
	for colour_name in ORB_COLOURS:
		var test_amounts = bowl.amounts.duplicate()
		test_amounts[colour_name] = test_amounts.get(colour_name, 0) + 1
		var test_score = ColourMixer.score(ColourMixer.mix_paint(test_amounts), target_display.target_colour)
		if test_score > best_score:
			best_score = test_score
			best_colour = colour_name

	# No single orb helps, so too much has gone in.
	if best_colour == "":
		return "Too much in there! Empty the bowl and try again."
	return "Try adding more " + best_colour + "."


# A short message to go with the score.
func get_message(score):
	if score >= 90:
		return "Perfect!"
	elif score >= 70:
		return "Close!"
	else:
		return "Keep trying"
