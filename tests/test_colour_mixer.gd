extends Node

# Checks the colour maths without the XR part of the game.
# Open tests/test_colour_mixer.tscn and press F6 (Run Current Scene).
# The results show in the Output panel.


func _ready():
	print("--- Paint mixing tests ---")
	check("cyan + yellow = green", {"cyan": 1, "yellow": 1}, Color(0, 1, 0))
	check("cyan + magenta = blue", {"cyan": 1, "magenta": 1}, Color(0, 0, 1))
	check("magenta + yellow = red", {"magenta": 1, "yellow": 1}, Color(1, 0, 0))
	check("all three = black", {"cyan": 1, "magenta": 1, "yellow": 1}, Color(0, 0, 0))
	check("2 yellow + 1 magenta = orange", {"yellow": 2, "magenta": 1}, Color(1, 0.5, 0))
	check("2 cyan + 2 yellow = same green", {"cyan": 2, "yellow": 2}, Color(0, 1, 0))
	check("just cyan = cyan", {"cyan": 3}, Color(0, 1, 1))
	check("empty bowl = white", {}, Color(1, 1, 1))

	print("--- Tints and shades tests ---")
	check("red + 2 white = pink", {"magenta": 1, "yellow": 1, "white": 2}, Color(1, 0.5, 0.5))
	check("blue + 2 black = navy", {"cyan": 1, "magenta": 1, "black": 2}, Color(0, 0, 0.5))
	check("orange + black = brown", {"yellow": 2, "magenta": 1, "black": 1}, Color(0.75, 0.375, 0))
	check("white + black = grey", {"white": 1, "black": 1}, Color(0.5, 0.5, 0.5))
	check("just white = white", {"white": 3}, Color(1, 1, 1))
	check("just black = black", {"black": 1}, Color(0, 0, 0))

	print("--- Light mixing tests ---")
	check_light("red + green = yellow", {"red": 1, "green": 1}, Color(1, 1, 0))
	check_light("green + blue = cyan", {"green": 1, "blue": 1}, Color(0, 1, 1))
	check_light("red + blue = magenta", {"red": 1, "blue": 1}, Color(1, 0, 1))
	check_light("all three = white", {"red": 1, "green": 1, "blue": 1}, Color(1, 1, 1))
	check_light("2 red + 1 green = orange", {"red": 2, "green": 1}, Color(1, 0.5, 0))
	check_light("just blue = blue", {"blue": 2}, Color(0, 0, 1))
	check_light("no light = black", {}, Color(0, 0, 0))

	print("--- Score tests ---")
	check_score("same colour = 100", Color(0, 1, 0), Color(0, 1, 0), 100)
	check_score("black vs white = 0", Color(0, 0, 0), Color(1, 1, 1), 0)
	check_score("red vs orange = 50", Color(1, 0, 0), Color(1, 0.5, 0), 50)
	check_score("nearly the same = 90", Color(1, 0.4, 0), Color(1, 0.5, 0), 90)
	print("--- Tests finished ---")
	# Close the test window, we only need the Output.
	get_tree().quit()


# Mix the amounts and say PASS or FAIL.
func check(test_name, amounts, expected):
	var result = ColourMixer.mix_paint(amounts)
	if result.is_equal_approx(expected):
		print("PASS  ", test_name)
	else:
		print("FAIL  ", test_name, "  got ", result, " expected ", expected)


# Mix the amounts as light and say PASS or FAIL.
func check_light(test_name, amounts, expected):
	var result = ColourMixer.mix_light(amounts)
	if result.is_equal_approx(expected):
		print("PASS  ", test_name)
	else:
		print("FAIL  ", test_name, "  got ", result, " expected ", expected)


# Score two colours and say PASS or FAIL.
func check_score(test_name, made, target, expected):
	var result = ColourMixer.score(made, target)
	if result == expected:
		print("PASS  ", test_name)
	else:
		print("FAIL  ", test_name, "  got ", result, " expected ", expected)
