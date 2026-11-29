class_name LightCorner
extends Node3D

# The torch station. Works out where each torch's beam hits the wall,
# and checks torch challenges like "make a yellow spot".

# Sent when the player has made the spot the challenge asked for.
signal challenge_done

# How many seconds the player must hold the right spot still.
@export var hold_time: float = 1.0

# How close two spots must be to count as mixed, as a share of the
# spot's size. 0.6 means the centres are less than 60% of a spot apart.
@export var overlap: float = 0.6

# Half the wall's width and height, so we know if a beam missed it.
const WALL_HALF_SIZE = Vector2(1.1, 0.7)

@onready var torches = [$TorchRed, $TorchGreen, $TorchBlue]
@onready var wall = $Wall
@onready var wall_label = $Wall/ChallengeLabel

# The torch colours the current challenge needs. Empty means no challenge.
var challenge_colours = []

# What the wall says during the challenge.
var challenge_text = ""

# How long the right spot has been held so far.
var held_for = 0.0


# Ask for a spot made by these torches, e.g. ["red", "green"].
func start_challenge(colour_names, text):
	challenge_colours = colour_names
	challenge_text = text
	held_for = 0.0
	wall_label.text = text


# A "ta-da" from the wall when the player makes the right spot.
func celebrate():
	Sound.play(wall, "res://sounds/success.wav")


# Stop checking and clear the wall. Torches that nobody is holding go
# back to the stand, ready for the next challenge.
func stop_challenge():
	challenge_colours = []
	wall_label.text = ""
	for torch in torches:
		if not torch.is_picked_up():
			torch.respawn()


# For testing in the editor: aim the right torches at the middle of the
# wall, and point the others away, as if the player had done it.
func debug_solve():
	# Wait for the physics step, in case the torches were only just sent
	# home. Moving them twice in one step can lose the second move.
	await get_tree().physics_frame
	var middle = wall.global_position
	for torch in torches:
		torch.global_position = torch.home_transform.origin + Vector3(0, 0.3, 0.1)
		if torch.colour_name in challenge_colours:
			torch.look_at(middle)
		else:
			torch.look_at(middle + Vector3(0.8, -0.4, 0))


func _physics_process(delta):
	if challenge_colours.is_empty():
		return
	if is_challenge_met():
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
	var beam = torch.beam
	var start = beam.global_position
	# A SpotLight3D shines along its own -Z direction.
	var direction = -beam.global_basis.z
	# The wall as a flat plane, facing the stand.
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


# True if the torches the challenge needs are overlapping on the wall,
# and no other torch is mixing in.
func is_challenge_met():
	# Where each torch's spot is, for the torches that hit the wall.
	var spots = {}
	for torch in torches:
		var hit = spot_on_wall(torch)
		if hit != null:
			spots[torch] = hit

	var wanted = torches.filter(func(torch): return torch.colour_name in challenge_colours)

	# Every torch the challenge needs must be shining on the wall.
	for torch in wanted:
		if not spots.has(torch):
			return false

	# Their spots must overlap a lot.
	for a in wanted:
		for b in wanted:
			if a == b:
				continue
			var size = min(spot_radius(a, spots[a]), spot_radius(b, spots[b]))
			if spots[a].distance_to(spots[b]) > size * overlap:
				return false

	# Any other torch on the wall must not touch the mix at all.
	for other in spots:
		if other in wanted:
			continue
		for torch in wanted:
			var touching = spot_radius(other, spots[other]) + spot_radius(torch, spots[torch])
			if spots[other].distance_to(spots[torch]) < touching:
				return false
	return true
