// The liquid in the mixing bowl. It slowly swirls and ripples, but it
// always shows the exact mixed colour, so the player can trust it.
shader_type spatial;

// Unshaded: the room's lights don't change the colour. A colour-learning
// game needs the liquid to show the true mix.
render_mode unshaded;

// The colour of the mix. bowl.gd changes this when an orb lands.
uniform vec4 liquid_colour : source_color = vec4(0.6, 0.6, 0.6, 1.0);

// How fast the swirl turns, and how much it lightens and darkens.
uniform float swirl_speed = 1.2;
uniform float swirl_strength = 0.07;

// The radius of the liquid's surface in metres, so the maths knows
// where the edge is.
uniform float radius = 0.121;

// Where this point is on the surface. vertex() works it out and
// passes it on to fragment().
varying vec2 surface_pos;


// Runs once for every corner (vertex) of the mesh.
void vertex() {
	// Seen from above, the surface is flat in X and Z.
	surface_pos = VERTEX.xz;
}


// Runs once for every pixel of the liquid you can see.
void fragment() {
	// Polar coordinates: how far from the middle (0 in the centre,
	// 1 at the edge), and which way round from the middle.
	float r = length(surface_pos) / radius;
	float angle = atan(surface_pos.y, surface_pos.x);

	// Spiral arms. Mixing the angle with the distance bends the arms
	// into a spiral, and TIME (seconds since start) turns them slowly.
	float swirl = sin(angle * 3.0 + r * 12.0 - TIME * swirl_speed);

	// A softer ripple moving outwards from the middle.
	float ripple = 0.5 * sin(r * 25.0 - TIME * 2.0);

	// Lighten and darken a little around the true colour (1.0 = no change).
	float shade = 1.0 + swirl_strength * (swirl + ripple);

	// A soft bright ring at the edge, where the liquid meets the bowl.
	float edge = smoothstep(0.8, 1.0, r) * 0.12;

	// A faint sheen on the bright arms, so even black liquid swirls.
	vec3 colour = liquid_colour.rgb * shade + edge + 0.02 * max(swirl, 0.0);
	ALBEDO = clamp(colour, 0.0, 1.0);
}
