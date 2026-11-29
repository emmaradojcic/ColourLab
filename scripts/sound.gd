class_name Sound

# Plays one-off sound effects from a spot in the world.


# Play a sound file from the position of "parent", e.g. the bowl.
# Each sound gets its own player, so sounds can overlap (two notes make
# a chord), and the player is thrown away when the sound has finished.
static func play(parent, path):
	# No sound file yet? Just stay quiet.
	if not ResourceLoader.exists(path):
		return
	# AudioStreamPlayer3D makes the sound come from a point in 3D space.
	var player = AudioStreamPlayer3D.new()
	player.stream = load(path)
	parent.add_child(player)
	player.play()
	player.finished.connect(player.queue_free)
