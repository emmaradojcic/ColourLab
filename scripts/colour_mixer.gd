class_name ColourMixer

# The colour maths for the bowl. No XR code here, just numbers.
# "amounts" is a dictionary of how many parts of each colour are in
# the bowl, for example {"magenta": 1, "yellow": 2}.


# Mix paint (subtractive). Paint primaries are cyan, magenta and yellow.
# Each part of paint soaks up some light, so mixing makes colours darker.
# White and black paint make tints and shades: see the end of this function.
static func mix_paint(amounts):
	var cyan = amounts.get("cyan", 0)
	var magenta = amounts.get("magenta", 0)
	var yellow = amounts.get("yellow", 0)
	var white = amounts.get("white", 0)
	var black = amounts.get("black", 0)

	# First mix just the coloured paint.
	var colour = mix_cmy(cyan, magenta, yellow)

	# Then add the white and black. Every orb is one part, so if white
	# is 1 part out of 3, the colour moves 1/3 of the way to white.
	# 1 magenta + 1 yellow + 2 white is half red, half white: pink.
	var colour_parts = cyan + magenta + yellow
	var total = colour_parts + white + black
	if total == 0:
		return Color.WHITE
	var colour_share = colour_parts / float(total)
	var white_share = white / float(total)
	var black_share = black / float(total)
	return colour * colour_share + Color.WHITE * white_share + Color.BLACK * black_share


# Mix cyan, magenta and yellow paint, with no white or black.
static func mix_cmy(cyan, magenta, yellow):
	# No coloured paint: nothing to mix.
	var biggest = max(cyan, magenta, yellow)
	if biggest == 0:
		return Color.WHITE

	# Divide by the biggest amount so the strongest colour is at full
	# strength and the others are a fraction of it.
	# 2 yellow + 1 magenta becomes yellow 1.0 and magenta 0.5 (orange).
	var c = cyan / float(biggest)
	var m = magenta / float(biggest)
	var y = yellow / float(biggest)

	# Turn CMY into RGB. Cyan soaks up red, magenta soaks up green,
	# and yellow soaks up blue.
	return Color(1 - c, 1 - m, 1 - y)


# Mix light (additive). Light primaries are red, green and blue.
# Each part of light adds more light, so mixing makes colours brighter.
static func mix_light(amounts):
	var red = amounts.get("red", 0)
	var green = amounts.get("green", 0)
	var blue = amounts.get("blue", 0)

	# No light at all is black (a dark room).
	var biggest = max(red, green, blue)
	if biggest == 0:
		return Color.BLACK

	# Same idea as paint: the strongest light is at full brightness and
	# the others are a fraction of it. No "1 -" flip this time, because
	# light is already red, green and blue.
	return Color(red / float(biggest), green / float(biggest), blue / float(biggest))


# Mix with paint rules or light rules. mode is "paint" or "light".
static func mix(amounts, mode):
	if mode == "light":
		return mix_light(amounts)
	return mix_paint(amounts)


# How close two colours are, as a score from 0 to 100.
# 100 means exactly the same. Colours 1.0 or more apart score 0.
static func score(made, target):
	# Distance between the colours, like measuring with a ruler
	# in a 3D space where red, green and blue are the three axes.
	var red_gap = made.r - target.r
	var green_gap = made.g - target.g
	var blue_gap = made.b - target.b
	var distance = sqrt(red_gap * red_gap + green_gap * green_gap + blue_gap * blue_gap)

	var closeness = clamp(1.0 - distance, 0.0, 1.0)
	return int(round(closeness * 100))
