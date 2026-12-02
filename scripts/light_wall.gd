class_name LightWall
extends Node3D

# Light mode: three torches on the rack and a white wall to shine them at.
# Works out where each beam hits the wall, and checks light targets like
# "make yellow" by seeing which spots overlap.

# Sent when the player has made the colour the challenge asked for.
signal challenge_done

# How many seconds the player must hold the right spots still.
@export var hold_time: float = 1.0

# How close two spots must be to count as mixed, as a share of the
# spot's size. 0.6 means the centres are less than 60% of a spot apart.
@export var overlap: float = 0.6

# Half the wall's width and height, so we know if a beam missed it.
const WALL_HALF_SIZE = Vector2(1.3, 0.65)

# Where the demo points the torches: the right of the wall, away from
# where the torches rest, so no other spot mixes in.
const DEMO_SPOT = Vector3(0.8, 1.6, -1.97)

@onready var torches = [$TorchRed, $TorchGreen, $TorchBlue]
@onready var wall = $Wall
@onready var wall_label = $Wall/ChallengeLabel

# The torch colours the current challenge needs. Empty means no challenge.
var challenge_colours = []

# What the wall says during the challenge.
var challenge_text = ""

# How long the right spots have been held so far.
var held_for = 0.0


# Show the torches in light mode, hide them in paint mode.
func set_torches_shown(shown):
	for torch in torches:
		torch.set_shown(shown)


# Ask for a colour made by these torches, e.g. ["red", "green"].
func start_challenge(colour_names, text):
	challenge_colours = colour_names
	challenge_text = text
	held_for = 0.0
	wall_label.text = text


# Stop checking and clear the wall. Torches that nobody is holding go
# back to the rack, ready for the next challenge.
func stop_challenge():
	challenge_colours = []
	wall_label.text = ""
	for torch in torches:
		if not torch.is_picked_up():
			torch.respawn()


# A "ta-da" from the wall when the player makes the right colour.
func celebrate():
	Sound.play(wall, "res://sounds/success.wav")


func _physics_process(delta):
	if challenge_colours.is_empty():
		return
	if check(challenge_colours) == "":
		held_for += delta
		wall_label.text = "Hold it steady..."
		if held_for >= hold_time:
			challenge_colours = []
			wall_label.text = "Yes!"
			challenge_done.emit()
	else:
		held_for = 0.0
		wall_label.text = challenge_text


# Where this torch's beam hits the wall, or null if it misses.
func spot_on_wall(torch):
	# A hidden torch, or one with its light off, makes no spot.
	if not torch.visible or not torch.is_beam_on():
		return null
	var beam = torch.beam
	var start = beam.global_position
	# A SpotLight3D shines along its own -Z direction.
	var direction = -beam.global_basis.z
	# The wall as a flat plane, facing the player.
	var plane = Plane(wall.global_basis.z, wall.global_position)
	# Pointing away from the wall? Then it can't hit the front of it.
	if direction.dot(plane.normal) >= 0:
		return null
	var hit = plane.intersects_ray(start, direction)
	if hit == null:
		return null
	# Too far away for the light to reach.
	if start.distance_to(hit) > beam.spot_range:
		return null
	# Off the edge of the wall.
	var local = wall.to_local(hit)
	if abs(local.x) > WALL_HALF_SIZE.x or abs(local.y) > WALL_HALF_SIZE.y:
		return null
	return hit


# How big the spot is. The further away the torch, the bigger the spot.
func spot_radius(torch, hit):
	var distance = torch.beam.global_position.distance_to(hit)
	return distance * tan(deg_to_rad(torch.beam.spot_angle))


# Check the wall for a colour made by these torches.
# Returns "" if it's right, or a hint saying what to change.
func check(colour_names):
	# Where each torch's spot is, for the torches that hit the wall.
	var spots = {}
	for torch in torches:
		var hit = spot_on_wall(torch)
		if hit != null:
			spots[torch] = hit

	var wanted = torches.filter(func(torch): return torch.colour_name in colour_names)

	# Every torch the colour needs must be shining on the wall.
	for torch in wanted:
		if not spots.has(torch):
			return "Shine the " + torch.colour_name + " torch on the wall too."

	# Their spots must overlap a lot.
	for a in wanted:
		for b in wanted:
			if a == b:
				continue
			var size = min(spot_radius(a, spots[a]), spot_radius(b, spots[b]))
			if spots[a].distance_to(spots[b]) > size * overlap:
				return "Move the " + a.colour_name + " and " + b.colour_name + " spots so they overlap."

	# Any other torch on the wall must not touch the mix at all.
	for other in spots:
		if other in wanted:
			continue
		for torch in wanted:
			var touching = spot_radius(other, spots[other]) + spot_radius(torch, spots[torch])
			if spots[other].distance_to(spots[torch]) < touching:
				return "Take the " + other.colour_name + " torch out of the mix."
	return ""


# For the level intro: turn these torches one by one so their beams
# slide together in the middle of the wall. Wait for it with await.
func play_demo(colour_names):
	for torch in torches:
		if torch.colour_name in colour_names:
			var start = torch.global_transform
			# looking_at gives the same transform turned to face the spot.
			var end = start.looking_at(to_global(DEMO_SPOT))
			# Switch the light on, then turn the torch to the middle.
			torch.set_beam(true)
			var tween = create_tween()
			# Blend smoothly from the start to the end over 1.5 seconds.
			tween.tween_method(func(t): torch.global_transform = start.interpolate_with(end, t), 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			await tween.finished
			await get_tree().create_timer(1.0).timeout


# For testing in the editor: aim the right torches at the middle of the
# wall, and point the others away, as if the player had done it.
func debug_solve():
	# Wait for the physics step, in case the torches were only just sent
	# home. Moving them twice in one step can lose the second move.
	await get_tree().physics_frame
	for torch in torches:
		torch.global_position = torch.home_transform.origin + Vector3(0, 0.3, 0.1)
		if torch.colour_name in challenge_colours:
			torch.set_beam(true)
			torch.look_at(to_global(DEMO_SPOT))
		else:
			torch.look_at(to_global(DEMO_SPOT + Vector3(1.0, -0.4, 0)))
