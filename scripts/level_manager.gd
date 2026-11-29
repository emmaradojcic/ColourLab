extends Node

# Runs the game: checks the player's mix against the target,
# and moves on to the next colour and the next level.

# The scene's bowl and target sign. Set these in the Inspector.
@export var bowl: Bowl
@export var target_display: TargetDisplay

# The orbs on the rack, left to right. They change colour with the mode.
@export var orbs: Array[Orb]

# The white and black orbs. They only make sense with paint,
# so they hide in light mode.
@export var paint_only_orbs: Array[Orb]

# The button that flips the bowl between paint and light.
@export var mode_button: PressButton

# The Done button. It turns into "Next" while the explanation shows.
@export var done_button: PressButton

# The answer buttons that pop up for "predict" questions.
@export var quiz_panel: QuizPanel

# The bouncing arrow that shows the player which button to press.
@export var pointer: PointerArrow

# The torch station on the right, for torch targets.
@export var light_corner: LightCorner

# The score you need to move on to the next colour.
@export var pass_score: int = 90

# In the final challenge, how many seconds to wait before the next colour.
@export var next_wait: float = 2.0

# Which level to start on (1 = the first). Handy for testing later
# levels without playing through the earlier ones.
@export var start_level: int = 1

# The orb colours for each mode, left to right on the rack.
const ORB_COLOURS = {
	"paint": ["cyan", "magenta", "yellow"],
	"light": ["red", "green", "blue"],
}

# The welcome pages shown before Level 1. Done shows the next one.
const WELCOME = [
	"Hello! Welcome to Colour Lab, where you will learn how to mix colours PROPERLY.",
	"Paint and light mix in completely different ways. By the end, you'll know why!",
	"Grab the glowing orbs, drop them in the bowl to mix them, then press Done to check.",
]

# Colours for the answer buttons in "predict" questions.
const YELLOW = {"name": "Yellow", "colour": Color(1, 1, 0)}
const WHITE = {"name": "White", "colour": Color(1, 1, 1)}
const BLACK = {"name": "Black", "colour": Color(0.08, 0.08, 0.08)}
const GREY = {"name": "Grey", "colour": Color(0.5, 0.5, 0.5)}
const MUD = {"name": "Mud", "colour": Color(0.45, 0.4, 0.1)}
const BROWN = {"name": "Brown", "colour": Color(0.6, 0.3, 0.05)}
const DARK_RED = {"name": "Dark red", "colour": Color(0.5, 0, 0)}
const NAVY = {"name": "Navy", "colour": Color(0, 0, 0.5)}

# Every level, in order. "mode" says whether it uses paint or light.
# Each target is a recipe: how many parts of each colour make it.
# "why" explains the result once the player has made it.
# "intro" is shown at the start of the level, and "demo" is a list of
# orbs that fly into the bowl by themselves to show the idea.
# "demo_says" sums up what the demo showed.
# "summary" is shown when the level is finished, comparing light and paint.
# "torches" makes it a torch target: shine those torches on the wall.
# "predict" asks a question before the player mixes. "answer" is which
# of the three choices is right (0, 1 or 2).
const LEVELS = [
	{
		"title": "Level 1: Paint primaries",
		"mode": "paint",
		"intro": "Paint soaks up light. Cyan, magenta and yellow each soak up one colour. Watch cyan and magenta mix...",
		"demo": ["cyan", "magenta"],
		"demo_says": "Cyan + magenta = blue!",
		"targets": [
			{"name": "Green", "amounts": {"cyan": 1, "yellow": 1}, "why": "Cyan paint soaks up red and yellow soaks up blue. Only green is left to bounce back."},
			{"name": "Red", "amounts": {"magenta": 1, "yellow": 1}, "why": "Magenta soaks up green and yellow soaks up blue. Only red is left to bounce back."},
			{"name": "Blue", "amounts": {"cyan": 1, "magenta": 1}, "why": "Cyan soaks up red and magenta soaks up green. Only blue is left to bounce back."},
		],
	},
	{
		"title": "Level 2: Amounts",
		"mode": "paint",
		"intro": "Every orb is one part. Watch what happens to red when more and more yellow goes in...",
		"demo": ["magenta", "yellow", "yellow"],
		"demo_says": "More yellow made it orange!",
		"targets": [
			{"name": "Orange", "amounts": {"yellow": 2, "magenta": 1}, "why": "Half as much magenta soaks up only half the green. Red plus half green looks orange."},
			{"name": "Redder orange", "amounts": {"yellow": 3, "magenta": 2}, "why": "More magenta soaks up more of the green, so the orange moves towards red."},
		],
	},
	{
		"title": "Level 3: Light primaries",
		"mode": "light",
		"intro": "Now the bowl mixes LIGHT, like a screen. Light adds up, so mixing makes colours brighter. Watch...",
		"demo": ["red", "blue"],
		"demo_says": "Red + blue light = magenta!",
		"targets": [
			{"name": "Cyan", "amounts": {"green": 1, "blue": 1}, "why": "Green light plus blue light makes cyan, one of the paint primaries!"},
			{"name": "Magenta", "amounts": {"red": 1, "blue": 1}, "why": "Red light plus blue light makes magenta. Two light primaries make a paint primary."},
			{"name": "Yellow spot", "mode": "light", "torches": ["red", "green"], "amounts": {"red": 1, "green": 1}, "why": "Real light adds up too! Where the red and green beams overlap, the wall glows yellow."},
			{"name": "White spot", "mode": "light", "torches": ["red", "green", "blue"], "amounts": {"red": 1, "green": 1, "blue": 1}, "why": "All three beams together make white. Stage lights and screens mix light just like this."},
		],
	},
	{
		# This level swaps back and forth, so each target says its own mode.
		# Red paint is magenta + yellow and green paint is cyan + yellow,
		# so red + green paint is cyan + magenta + 2 yellow: a muddy olive.
		"title": "Level 4: Light vs paint",
		"mode": "light",
		"intro": "Same colours, different rules! Make each mix as light, then as paint, and compare what you get.",
		"targets": [
			{"name": "Red + green light", "mode": "light", "amounts": {"red": 1, "green": 1},
				"predict": {"question": "What will red light + green light make?", "choices": [MUD, YELLOW, WHITE], "answer": 1}, "why": "Light ADDS: red and green light together make a bright yellow."},
			{"name": "Red + green paint", "mode": "paint", "amounts": {"cyan": 1, "magenta": 1, "yellow": 2},
				"predict": {"question": "Now as PAINT. What will red + green paint make?", "choices": [YELLOW, WHITE, MUD], "answer": 2}, "why": "Paint TAKES AWAY: red and green paint soak up most of the light, leaving muddy olive."},
			{"name": "All three lights", "mode": "light", "amounts": {"red": 1, "green": 1, "blue": 1},
				"predict": {"question": "What will red + green + blue light make?", "choices": [WHITE, BLACK, MUD], "answer": 0}, "why": "More light makes it brighter: all three lights add up to white."},
			{"name": "All three paints", "mode": "paint", "amounts": {"cyan": 1, "magenta": 1, "yellow": 1},
				"predict": {"question": "What will cyan + magenta + yellow paint make?", "choices": [WHITE, BLACK, GREY], "answer": 1}, "why": "More paint makes it darker: all three paints soak up every colour, so you get black."},
		],
		# Shown when the level is finished: every pair side by side.
		"summary": {
			"text": "Light ADDS, so mixing makes it brighter. Paint TAKES AWAY, so mixing makes it darker.",
			"rows": [
				{"name": "Red + green", "light": {"red": 1, "green": 1}, "paint": {"cyan": 1, "magenta": 1, "yellow": 2}},
				{"name": "All three", "light": {"red": 1, "green": 1, "blue": 1}, "paint": {"cyan": 1, "magenta": 1, "yellow": 1}},
			],
		},
	},
	{
		# White makes a colour lighter (a tint), black makes it darker (a shade).
		"title": "Level 5: Tints and shades",
		"mode": "paint",
		"intro": "White makes a colour lighter: a TINT. Black makes it darker: a SHADE. Watch white go into cyan...",
		"demo": ["cyan", "white"],
		"demo_says": "Cyan + white = light cyan!",
		"targets": [
			{"name": "Pink", "amounts": {"magenta": 1, "yellow": 1, "white": 2}, "why": "Adding white makes a TINT. Half red, half white gives a lighter red: pink."},
			{"name": "Navy", "amounts": {"cyan": 1, "magenta": 1, "black": 2}, "why": "Adding black makes a SHADE. Blue with black mixed in becomes dark navy."},
			{"name": "Orange + black", "amounts": {"yellow": 2, "magenta": 1, "black": 1},
				"predict": {"question": "Orange is 2 yellow + 1 magenta. What will it make with black added?", "choices": [DARK_RED, BROWN, NAVY], "answer": 1}, "why": "Brown is really a dark orange! Orange plus a little black makes brown."},
			{"name": "Grey", "amounts": {"white": 1, "black": 1}, "why": "With no colour at all, white and black make grey. More black makes a darker grey."},
		],
	},
	{
		# A level with a "time_limit" is timed. Done locks in your score
		# for that colour and moves on, and the scores are added up.
		"title": "Level 6: Final challenge",
		"mode": "paint",
		"intro": "5 colours, 2 minutes, one try each. Paint, light, tints and shades: use everything you learned!",
		"time_limit": 120,
		"targets": [
			{"name": "Purple", "mode": "paint", "amounts": {"cyan": 1, "magenta": 2}},
			{"name": "Orange light", "mode": "light", "amounts": {"red": 2, "green": 1}},
			{"name": "Sky blue", "mode": "paint", "amounts": {"cyan": 2, "magenta": 1, "white": 2}},
			{"name": "Magenta light", "mode": "light", "amounts": {"red": 1, "blue": 1}},
			{"name": "Dark green", "mode": "paint", "amounts": {"cyan": 1, "yellow": 1, "black": 1}},
		],
	},
]

# Which level and which target in that level we are on (counting from 0).
var level_index = 0
var target_index = 0

# True while waiting to show the next colour, so Done is ignored.
var moving_on = false

# True while the "why" explanation is showing. Done then means "Next".
var explaining = false

# True while the level intro is showing. Done then means "Start".
var showing_intro = false

# Which welcome page is showing, or -1 once the welcome is over.
var welcome_page = -1

# True while a level's summary is showing. Done then means "Next".
var showing_summary = false

# True while waiting for the player to answer a "predict" question.
var predicting = false

# Whether the player's prediction for this target was right.
# null means there was no prediction.
var predicted_right = null

# True once every level is finished.
var finished = false

# The scores from the final challenge, added up.
var challenge_total = 0

# Counts down during a timed level. It is a child node in main.tscn.
@onready var challenge_timer = $ChallengeTimer


func _ready():
	# Levels count from 1 in the Inspector but from 0 in the LEVELS list.
	# clamp() keeps it in range if someone types a level that doesn't exist.
	level_index = clamp(start_level - 1, 0, LEVELS.size() - 1)
	update_mode_label()
	# The welcome only shows when starting from the beginning.
	if level_index == 0:
		welcome_page = 0
		show_welcome_page()
	else:
		start_level_intro()


# Change the words on the Done button. When it says Next, Play or Start,
# the player has to press it to carry on, so point the arrow at it.
func set_done_label(text):
	done_button.set_label(text)
	if text in ["Next", "Play", "Start"]:
		pointer.point_at(done_button)
	else:
		pointer.stop()


# Type out one welcome page, then let the player press Next (or Play).
func show_welcome_page():
	# Ignore Done until the page has finished typing.
	moving_on = true
	set_done_label("...")
	await target_display.show_intro("Colour Lab", "Welcome!", WELCOME[welcome_page])
	moving_on = false
	if welcome_page == WELCOME.size() - 1:
		set_done_label("Play")
	else:
		set_done_label("Next")


# Keyboard shortcuts for testing in the simulator, where pressing the
# 3D buttons with the mouse is fiddly. They only work when the game is
# run from the Godot editor, so they are switched off on the Quest.
func _unhandled_input(event):
	if not OS.has_feature("editor"):
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.keycode:
		KEY_SPACE:
			_on_done_button_pressed(null)
		KEY_M:
			_on_mode_button_pressed(null)
		KEY_Z:
			quiz_panel._on_answer_pressed(null, 0)
		KEY_X:
			quiz_panel._on_answer_pressed(null, 1)
		KEY_C:
			quiz_panel._on_answer_pressed(null, 2)
		KEY_T:
			if is_torch_target():
				light_corner.debug_solve()


# The "show" part of a level: explain the idea and play the demo,
# then wait for the player to press Start.
func start_level_intro():
	var level = LEVELS[level_index]
	showing_intro = true
	# Ignore the buttons until the intro has finished.
	moving_on = true
	set_done_label("...")
	if bowl.mode != level["mode"]:
		set_mode(level["mode"])
	bowl.empty()

	if level.has("demo"):
		await target_display.show_intro(level["title"], "Watch:", level["intro"])
		await play_demo(level["demo"])
		await target_display.type_text(target_display.result_label, level["demo_says"])
		target_display.show_heading("Your turn! Press Start")
	else:
		await target_display.show_intro(level["title"], "Get ready:", level["intro"])
		await target_display.type_text(target_display.result_label, "Press Start when you're ready.")
	moving_on = false
	set_done_label("Start")


# Fly each orb in the list into the bowl, one after another.
func play_demo(colour_names):
	# A pause so the player can finish reading before anything moves.
	await get_tree().create_timer(1.5).timeout
	for colour_name in colour_names:
		var orb = find_orb(colour_name)
		if orb:
			await orb.fly_to(bowl.liquid.global_position + Vector3(0, 0.03, 0))
			bowl.add_orb(orb)
			# Time to see the colour change before the next orb.
			await get_tree().create_timer(1.5).timeout


# The orb on the rack that is this colour right now, or null.
func find_orb(colour_name):
	for orb in orbs + paint_only_orbs:
		if orb.colour_name == colour_name:
			return orb
	return null


# The target the player is working on right now.
func current_target():
	return LEVELS[level_index]["targets"][target_index]


# True if the current target is made with the torches.
func is_torch_target():
	return current_target().has("torches")


# Called when the light corner sees the right spot (connected in main.tscn).
func _on_torch_challenge_done():
	target_display.show_result("100%  Perfect!")
	show_explanation()


# Called when the player picks an answer (connected in main.tscn).
func _on_quiz_answered(index):
	predicting = false
	var predict = current_target()["predict"]
	predicted_right = index == predict["answer"]
	var guess = predict["choices"][index]["name"]
	target_display.show_heading("Mix it and find out:")
	target_display.type_text(target_display.hint_label, "You said " + guess + ". Now make it in the bowl and see!")


# Put the current level's current target on the sign.
func show_current_target():
	var level = LEVELS[level_index]
	var target = level["targets"][target_index]
	# A target can have its own mode. If not, it uses the level's mode.
	var mode = target.get("mode", level["mode"])
	# Switch the bowl and orbs over if this target uses different rules.
	if bowl.mode != mode:
		set_mode(mode)
	target_display.show_target(target["name"], target["amounts"], mode)

	# Start the clock at the first colour of a timed level.
	if is_timed_level() and target_index == 0:
		challenge_total = 0
		challenge_timer.start(level["time_limit"])

	update_level_label()

	# A torch target is made on the wall, not in the bowl.
	light_corner.stop_challenge()
	if is_torch_target():
		var names = target["torches"]
		light_corner.start_challenge(names, "Make a " + target["name"].to_lower() + " here!")
		target_display.type_text(target_display.hint_label, "Use the torches on your right! Shine them on the wall.")
		pointer.point_at(light_corner.torches[1])

	# Ask a "predict" question first if this target has one. The answer
	# buttons pop up once the question has finished typing.
	predicted_right = null
	if target.has("predict"):
		predicting = true
		await target_display.show_prediction(target["predict"]["question"])
		quiz_panel.ask(target["predict"]["choices"])


# Show the level, how far through it we are, and the time left if timed,
# e.g. "Level 6: Final challenge  (2/5)  1:23"
func update_level_label():
	var level = LEVELS[level_index]
	var text = level["title"] + "  (" + str(target_index + 1) + "/" + str(level["targets"].size()) + ")"
	if not challenge_timer.is_stopped():
		# ceil rounds up, so the clock shows 0:01 until the very end.
		var seconds_left = int(ceil(challenge_timer.time_left))
		text += "  " + str(floori(seconds_left / 60.0)) + ":" + str(seconds_left % 60).pad_zeros(2)
	target_display.show_level(text)


# Keep the clock on the sign ticking down while the timer runs.
func _process(_delta):
	if not challenge_timer.is_stopped():
		update_level_label()


# True if the current level has a time limit.
func is_timed_level():
	return LEVELS[level_index].has("time_limit")


# Called when the challenge timer runs out (connected in main.tscn).
func _on_challenge_timer_timeout():
	if not finished:
		finish_challenge(true)


# End the final challenge and show the total score.
func finish_challenge(times_up):
	challenge_timer.stop()
	finished = true
	var most_possible = 100 * LEVELS[level_index]["targets"].size()
	if times_up:
		target_display.show_level("Time's up!")
	else:
		target_display.show_level("Challenge complete!")
	target_display.show_result("Final score: " + str(challenge_total) + " / " + str(most_possible))
	target_display.show_hint("Thanks for playing Colour Lab!")


# Change the bowl's rules and swap the orbs to that mode's colours.
func set_mode(new_mode):
	bowl.set_mode(new_mode)
	var colour_names = ORB_COLOURS[new_mode]
	for i in orbs.size():
		orbs[i].change_colour(colour_names[i])
	for orb in paint_only_orbs:
		orb.set_shown(new_mode == "paint")
	update_mode_label()


# Show both modes on the switch, with the one in use in capitals,
# e.g. "PAINT" above "light" in paint mode.
func update_mode_label():
	if not mode_button:
		return
	if bowl.mode == "paint":
		mode_button.set_label("PAINT\nlight")
	else:
		mode_button.set_label("paint\nLIGHT")


# Called by the mode switch's signal (connected in main.tscn).
func _on_mode_button_pressed(_button):
	if moving_on or explaining or showing_intro or predicting or showing_summary or welcome_page >= 0:
		return
	if bowl.mode == "paint":
		set_mode("light")
	else:
		set_mode("paint")
	# The old score was for the other mode, so clear it.
	target_display.show_result("")
	target_display.show_hint("")


# Called by the Done button's signal (connected in main.tscn).
func _on_done_button_pressed(_button):
	if moving_on or finished or predicting:
		return
	# Next welcome page, or on to Level 1 after the last one.
	if welcome_page >= 0:
		welcome_page += 1
		if welcome_page < WELCOME.size():
			show_welcome_page()
		else:
			welcome_page = -1
			start_level_intro()
		return
	# The player has watched the intro and wants to start.
	if showing_intro:
		showing_intro = false
		set_done_label("Done")
		bowl.empty()
		show_current_target()
		return
	# The player has read the summary and wants the next level.
	if showing_summary:
		showing_summary = false
		set_done_label("Done")
		start_next_level()
		return
	# The player has read the explanation and wants the next colour.
	if explaining:
		explaining = false
		set_done_label("Done")
		next_target()
		return
	# Torch targets are checked on the wall, not in the bowl.
	if is_torch_target():
		target_display.show_hint("This one is made with the torches. Shine them on the wall on your right!")
		return
	check_mix()


# Empty the bowl and show the next target.
# Moves to the next level when this level's targets are all done.
func next_target():
	bowl.empty()
	target_index += 1
	if target_index < LEVELS[level_index]["targets"].size():
		show_current_target()
		return

	# That was the last target in this level.
	# The final challenge ends the game with a total score.
	if is_timed_level():
		finish_challenge(false)
		return
	# Some levels sum up what they taught before moving on.
	if LEVELS[level_index].has("summary"):
		show_summary()
		return
	start_next_level()


# Show the level's summary, then wait for the player to press Next.
func show_summary():
	var summary = LEVELS[level_index]["summary"]
	showing_summary = true
	# Ignore Done until the summary has finished typing.
	moving_on = true
	set_done_label("...")
	await target_display.show_comparison("Light vs paint:", summary["rows"], summary["text"])
	moving_on = false
	set_done_label("Next")


# Move on to the next level and play its intro.
func start_next_level():
	level_index += 1
	target_index = 0
	if level_index >= LEVELS.size():
		finished = true
		target_display.show_level("All levels done!")
		target_display.show_result("You finished every level!")
		target_display.show_hint("")
		return
	start_level_intro()


# Compare the bowl with the target and show a score.
func check_mix():
	if bowl.amounts.is_empty():
		target_display.show_result("The bowl is empty!")
		target_display.show_hint("Drop some orbs in first.")
		return

	# Paint and light follow different rules, so check the bowl is
	# using the same rules as the target.
	if bowl.mode != target_display.target_mode:
		target_display.show_result("Wrong mode!")
		target_display.show_hint("This colour is made with " + target_display.target_mode + ". Press the switch to change to " + target_display.target_mode.capitalize() + ".")
		return

	var score = ColourMixer.score(bowl.get_colour(), target_display.target_colour)
	print("Score: ", score)
	target_display.show_result(str(score) + "%  " + get_message(score))

	# In the final challenge every colour gets one try, so lock in
	# the score and move on, whatever it is.
	if is_timed_level():
		challenge_total += score
		target_display.show_hint("Next colour coming up...")
		moving_on = true
		await get_tree().create_timer(next_wait).timeout
		moving_on = false
		# The clock may have run out while we were waiting.
		if not finished:
			next_target()
		return

	if score >= pass_score:
		show_explanation()
	else:
		target_display.show_hint(get_hint(score))


# Explain why the mix made this colour, then wait for the player
# to press Next. The mix stays in the bowl so they can look at it.
func show_explanation():
	Haptics.celebrate(get_tree())
	# Burst and "ta-da" where the player made the colour.
	if is_torch_target():
		light_corner.celebrate()
	else:
		bowl.celebrate(target_display.target_colour)
	var target = current_target()
	# If the player predicted, show the real colour and how they did.
	if predicted_right != null:
		target_display.reveal()
		if predicted_right:
			target_display.show_heading("You predicted it!")
		else:
			target_display.show_heading("Surprise!")
	target_display.type_text(target_display.hint_label, target.get("why", "Well done!"))
	explaining = true
	set_done_label("Next")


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

	# Compare what share of the bowl each colour makes up with its
	# share of the target. 2 yellow + 1 magenta is 1/3 magenta, but
	# 3 yellow + 2 magenta is 2/5 magenta, so the bowl needs more magenta.
	var bowl_parts = count_parts(bowl.amounts)
	var target_parts = count_parts(target_amounts)

	var short_colour = ""   # the colour the bowl needs more of
	var over_colour = ""    # the colour the bowl has too much of
	var biggest_short = 0.0
	var biggest_over = 0.0

	for colour_name in target_amounts:
		var bowl_share = bowl.amounts.get(colour_name, 0) / float(bowl_parts)
		var target_share = target_amounts[colour_name] / float(target_parts)
		var gap = target_share - bowl_share
		if gap > biggest_short:
			biggest_short = gap
			short_colour = colour_name
		if -gap > biggest_over:
			biggest_over = -gap
			over_colour = colour_name

	if short_colour == "":
		return ""
	if over_colour == "":
		return "Try adding more " + short_colour + "."
	return "A bit too " + over_colour + ". Try adding more " + short_colour + "."


# How many orbs are in a recipe altogether, e.g. {"yellow": 3, "magenta": 2} is 5.
func count_parts(amounts):
	var total = 0
	for colour_name in amounts:
		total += amounts[colour_name]
	return total


# A short message to go with the score.
func get_message(score):
	if score >= 90:
		return "Perfect!"
	elif score >= 70:
		return "Close!"
	else:
		return "Keep trying"
