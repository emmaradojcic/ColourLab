# Colour Lab

Name: Emma Radojcic

Student Number: C22369396

Class Group: TU858

Video: https://youtu.be/NS-j_N9kzPM

[![Colour Lab video](https://img.youtube.com/vi/NS-j_N9kzPM/0.jpg)](https://youtu.be/NS-j_N9kzPM)

# Description of the project

Colour Lab is an XR learning experience made in Godot that teaches how colour mixing works, and why mixing light is different from mixing paint.

![The Colour Lab studio](images/studio.png)

The learner stands at a workbench in a colourful art studio. On one side is a mixing bowl with glowing paint orbs. Behind it is a dark stage with a white wall and three coloured torches. They mix paint by dropping cyan, magenta, yellow, white and black orbs into the bowl, and they mix light by shining red, green and blue torches at the wall. Along the way they discover that paint and light follow opposite rules: paint takes light away, so mixing makes colours darker, while light adds up, so mixing makes colours brighter.

The experience has six levels that build on each other:

| Level | What the learner learns | How they mix |
|---|---|---|
| 1. Paint primaries | Cyan, magenta and yellow make green, red and blue | Orbs in the bowl |
| 2. Amounts | Changing how much of each colour changes the result (orange, then a redder orange) | Orbs in the bowl |
| 3. Light primaries | Red, green and blue light make yellow, cyan, magenta and white | Torches on the wall |
| 4. Light vs paint | The same colours mixed as light and as paint give completely different results | Both, then a side-by-side comparison |
| 5. Tints and shades | Adding white makes a tint, adding black makes a shade | Orbs in the bowl |
| 6. Final challenge | Everything together: five colours in two minutes, one try each | Both |

Every level follows the same pattern of **show, try, check**:

1. **Show.** The level starts with a short explanation typed out on the sign, and a demo where orbs fly into the bowl, or torches turn to the wall, by themselves.
2. **Try.** A target colour appears and the learner mixes it. For some colours they first predict the answer by pressing one of three answer buttons, e.g. "What will red light + green light make?"
3. **Check.** Pressing Done scores the paint mix out of 100. Light mixes are checked on the wall as soon as the right spots overlap. If the mix is off, a hint says which way to go ("A bit too yellow. Try adding more magenta."). When the colour is right, the sign explains *why* it came out that way, and says whether the prediction was right.

| Mixing paint in the bowl | Predicting before trying |
|---|---|
| ![Mixing green paint in the bowl](images/paint_mix.png) | ![The prediction question with three answer buttons](images/predict.png) |
| **Checking the prediction** | **Comparing light and paint (end of Level 4)** |
| ![Surprise: red and green paint make muddy olive](images/surprise.png) | ![Side-by-side comparison of light and paint](images/comparison.png) |

**Proposal:** [jump to proposal](#proposal)

# Instructions for use

**Getting around**

- **Left thumbstick:** walk.
- **Right thumbstick:** snap turn.
- **Grip:** pick up an orb or a torch. Let go of an orb over the bowl to drop it in.
- **Buttons:** push them with your hand, like a real button.
- **No controllers?** Put them down and use your hands. The Quest's hand tracking takes over: make a fist or pinch to pick things up, and push buttons with your whole hand.

**Playing**

1. Read the welcome pages on the sign and press the big round **Next** button on the right of the table. A bouncing arrow always points at the button to press next.
2. Each level starts with a short demo. Press **Start** when you're ready.
3. The sign shows the colour to make. If three answer buttons pop up in front of the bowl, press the one you think is right.
4. **Paint colours:** drop orbs into the bowl. Each orb is one part of that colour, and the liquid changes colour as you go. Press **Done** to check your mix, or **Empty** to start again. You need 90 or more to pass.
5. **Light colours:** the orbs swap for three torches. Pick one up, point it at the wall and let go. It stays where you leave it, still shining, so you can aim the next one. When the right spots overlap and are held still for a second, the colour is done.
6. The purple **mode** switch swaps between paint and light. You can use it to explore, but each target needs the right mode.
7. After each colour, read the explanation and press **Next**.

**Testing in the Godot editor**

The project runs in the XR Simulator on a PC. When it is run from the editor, these keyboard shortcuts help with testing (they are switched off on the headset):

| Key | Does |
|---|---|
| Space | Press Done / Next / Start |
| Z, X, C | Pick answer 1, 2 or 3 |
| T | Aim the torches at the current light target |
| M | Press the mode switch |

To start on a later level, select **LevelManager** in the scene tree and change **Start Level** in the Inspector.

# How it works

**Scene layout**

`main.tscn` holds the room (`lab_room.tscn`), the workbench, the bowl, the orb rack, the control panel, the light wall with its torches, the sign, the quiz panel, the pointer arrow and the player (XR Tools player body with direct movement and snap turn). Each of these is its own reusable scene, and they talk to each other with signals. For example, the Done button's `button_pressed` signal is connected to the `LevelManager`, and the light wall sends `challenge_done` when the right spots are on the wall.

**The levels**

All six levels live in one `LEVELS` list in `level_manager.gd`. Each colour to make is stored as a recipe, e.g. orange is `{"yellow": 2, "magenta": 1}`, along with its intro text, demo, prediction question and "why" explanation. The target colour on the sign is made from the recipe using the same colour maths as the bowl, so every target can always be made. The `LevelManager` steps through the welcome pages, intro, prediction, mixing, explanation and summary using a few state flags, so the same Done button means Next, Start, Done or Play depending on where the learner is.

**The colour maths** (`colour_mixer.gd`)

- **Paint is subtractive.** Each paint soaks up one colour of light: cyan soaks up red, magenta soaks up green and yellow soaks up blue. The parts of cyan, magenta and yellow are added up and divided by the biggest, and the colour shown is `1 - CMY` for each of red, green and blue. White and black are then blended in by their share of the orbs, which makes tints and shades.
- **Light is additive.** The parts of red, green and blue are added up and divided by the biggest, so mixing makes colours brighter.
- **Scoring** measures the distance between the mixed colour and the target colour in RGB, so 100 is a perfect match.
- **Hints** compare each colour's share of the bowl with its share of the recipe, and say which colour there is too much of and which to add more of.
- `tests/test_colour_mixer.tscn` checks the maths with known answers, e.g. that cyan + yellow paint makes green.

**The light wall** (`light_wall.gd`, `torch.gd`)

Each torch is an XR Tools pickable with a `SpotLight3D` beam. Godot adds overlapping lights together, so red and green beams really do make yellow on the wall. Nothing is faked. To check a light target, the script casts a ray along each torch's beam to find where it hits the wall, and works out the spot's size from the distance and the beam angle. The target is met when every torch it needs overlaps the others and no other torch touches the mix. The torches use the "Frozen" release mode, so they stay where they are left.

![Torch beams overlapping on the light wall](images/light_wall.png)

**Hand tracking** (`hand_tracking_bridge.gd`)

The game is built on XR Tools, which only listens to controllers. When the controllers are off, `HandTrackingBridge` reads the Quest's hand tracking joints every frame and pretends to be a controller. It works out which way the hand is pointing from the wrist and knuckle joints and moves the controller's pose there, so the XR Tools hand model lines up with the real hand. A fist or a pinch is sent as the grip input, so grabbing orbs and torches works with no other changes. With hands, the button-pressing zone grows from a small fingertip to the whole hand, because pressing a small button with a tracked fingertip was hard. When the controllers come back, everything goes back to normal.

`Script1.gd` also turns the room so the table is in front of the player when the game starts or the headset is recentred.

**Feel**

- **Tweens:** orbs pop back in after being used, the quiz panel pops up, the sign slides aside in light mode, demo orbs fly in an arc, torches turn to the wall, and the pointer arrow bounces.
- **Typewriter text** on the sign, so the learner reads at a steady pace.
- **GPU particles:** a splash when an orb hits the liquid, a burst when a colour is made, and a shower of rainbow confetti over the table when the learner finishes the game.
- **A shader** (`liquid.gdshader`) makes the liquid in the bowl swirl and ripple while always showing the exact mixed colour.
- **Sounds:** every colour plays its own note, so mixing plays a chord, buttons click when pressed, there is a success sound, and a calm music loop plays quietly in the background.
- **Haptics:** a tick when picking something up, a bump when an orb lands, and a double buzz on success.
- **Materials:** glossy orbs with a glowing core, a reflection probe so the metal parts reflect the room, and a dark stage so the torch spots stand out.

# Testing

**The colour maths.** `tests/test_colour_mixer.tscn` checks the paint maths against answers I know are right, e.g. cyan + yellow makes green, two yellow + one magenta makes orange, and red + two white makes pink. I ran it every time I changed `colour_mixer.gd`, so a change to the maths could not quietly break a level.

**On the PC.** Most of the building was tested in the XR Simulator, one small step at a time. The keyboard shortcuts (Space, Z/X/C, T, M) and the **Start Level** setting let me jump straight to the part I had just changed instead of playing from the start every time.

**On the Quest.** I deployed the game to a Quest 2 with Godot's one-click Android deploy and played through every level in the headset. My boyfriend, a game designer, also played it as a tester. To see what was going on inside the headset, I read the game's log over USB with `adb logcat`. Testing on the real headset found two problems the simulator could not show:

- **The controllers had flat batteries.** Instead of being stuck, I added hand tracking (`HandTrackingBridge`), so the whole game can be played with bare hands. Fists and pinches pick things up.
- **Pressing small buttons with a tracked fingertip was hard.** Hand tracking is less precise than a controller, so presses were often missed. I made the whole hand press the buttons when hand tracking is on, and after that pressing worked reliably.

After these fixes, the whole game was played from start to finish on the Quest using hand tracking.

# List of classes/assets in the project

| Class/asset | Source |
|-----------|-----------|
| `scripts/level_manager.gd` | Made for this project: levels, game flow, scoring, hints, predictions |
| `scripts/colour_mixer.gd` (`ColourMixer`) | Made for this project: paint and light mixing maths, scoring |
| `scripts/bowl.gd` (`Bowl`) | Made for this project: catches orbs, mixes, splash and sounds |
| `scripts/orb.gd` (`Orb`) | Made for this project, extends XR Tools `XRToolsPickable` |
| `scripts/torch.gd` (`Torch`) | Made for this project, extends XR Tools `XRToolsPickable` |
| `scripts/light_wall.gd` (`LightWall`) | Made for this project: finds the torch spots and checks light targets |
| `scripts/press_button.gd` (`PressButton`) | Made for this project, extends XR Tools `XRToolsInteractableAreaButton` |
| `scripts/quiz_panel.gd` (`QuizPanel`) | Made for this project: the three prediction answer buttons |
| `scripts/target_display.gd` (`TargetDisplay`) | Made for this project: the sign, typewriter text, comparison table |
| `scripts/pointer_arrow.gd` (`PointerArrow`) | Made for this project |
| `scripts/haptics.gd` (`Haptics`) | Made for this project |
| `scripts/sound.gd` (`Sound`) | Made for this project |
| `scripts/hand_tracking_bridge.gd` (`HandTrackingBridge`) | Made for this project: lets the Quest's hand tracking drive the XR Tools controllers |
| `shaders/liquid.gdshader` | Made for this project |
| `scenes/*.tscn` (room, workbench, bowl, orbs, rack, torches, light wall, sign, buttons, quiz panel, arrow, confetti) | Made for this project from Godot primitive meshes and materials |
| `textures/` (wood floor, table, paint splats) | Generated for this project by `tools/make_textures.py` (Python, NumPy and Pillow) |
| `sounds/*.wav` (colour notes, success) | Generated for this project by `tools/make_tones.py` (Python and NumPy) |
| `sounds/music.wav` | Generated for this project by `tools/make_music.py` (Python and NumPy) |
| `sounds/click.wav` | Generated for this project by `tools/make_click.py` (Python and NumPy) |
| `tests/test_colour_mixer.*` | Made for this project |
| [Godot XR Tools](https://github.com/GodotVR/godot-xr-tools) 4.5.1 | Pickables, area buttons, player body, movement and snap turn |
| [Godot OpenXR Vendors](https://github.com/GodotVR/godot_openxr_vendors) 5.2.0 | Meta Quest support for the Android export |
| XR Simulator (`addons/xr-simulator`) | Lets the project run on a PC with the keyboard and mouse |

# References
* [Godot XR documentation](https://docs.godotengine.org/en/stable/tutorials/xr/)
* [Godot XR Tools documentation](https://godotvr.github.io/godot-xr-tools/)
* [Godot docs: Tween](https://docs.godotengine.org/en/stable/classes/class_tween.html)
* [Godot docs: SpotLight3D](https://docs.godotengine.org/en/stable/classes/class_spotlight3d.html)
* [Godot docs: GPU particles](https://docs.godotengine.org/en/stable/tutorials/3d/particles/index.html)
* [Godot docs: Shading language](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/shading_language.html)
* [Godot docs: ReflectionProbe](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/reflection_probes.html)
* [Godot docs: XRHandTracker](https://docs.godotengine.org/en/stable/classes/class_xrhandtracker.html), used for the hand joints
* [Godot docs: Deploying to Android](https://docs.godotengine.org/en/stable/tutorials/xr/deploying_to_android.html)
* [Godot docs: Plane.intersects_ray](https://docs.godotengine.org/en/stable/classes/class_plane.html), used to find where a torch beam hits the wall
* [Additive colour (Wikipedia)](https://en.wikipedia.org/wiki/Additive_color)
* [Subtractive colour (Wikipedia)](https://en.wikipedia.org/wiki/Subtractive_color)
* [CMYK colour model (Wikipedia)](https://en.wikipedia.org/wiki/CMYK_color_model)
* [skooter500/xr26](https://github.com/skooter500/xr26), the course examples

# What I am most proud of in the assignment

I am most proud of turning a simple colour-mixing idea into something the learner can genuinely explore, rather than just a series of instructions to follow.

The part I am happiest with is the light wall. The torches use real overlapping SpotLight3D beams, so when red and green overlap, the wall actually turns yellow. The game is not just showing a colour it decided on in advance. The learner can see for themselves that light does not mix like paint, and move the torches around to experiment.

I am also proud of how the learning side changed during the project. Early on it felt more like a game than a lesson: you mixed colours and got a score. I redesigned every level so it first shows the idea, then asks the learner to predict what will happen, lets them try it, and finally explains why it worked. Smaller details, like the typewriter text, the pointer arrow that shows what to press next, and the torches staying where you let go so you can aim all three with only two hands, came from thinking about what the learner needs at each step.

# What I learned

**Godot and XR.** I started this project as a Godot beginner. I learned to build a game out of small reusable scenes, such as one button scene used for Done, Empty, the mode switch and all three answer buttons, and to connect them with signals so each part does not need to know about the others. I learned to build on Godot XR Tools by extending its classes, for example making the orbs and torches pickables and adding my own label and colour to its area button. I also learned to use tweens, GPU particles, a shader, SpotLight3D, a reflection probe and timers, and how each one adds to how the experience feels.

**Designing for a learner.** The biggest lesson was that a game where you mix colours and get a score does not automatically teach anything. Once I looked at the project from the learner's point of view, I added a demo to show the idea first, prediction questions so the learner commits to an answer before trying, hints that say which way to go, and an explanation after every colour. I also learned that small things matter a lot, like the text typing out slowly enough to read, and an arrow showing which button to press next.

**Colour.** I enjoy painting, and I have always mixed my paints with red, yellow and blue, the way we learn in school. I had never really used cyan and magenta, so I chose them for this project to push myself to understand colour properly instead of just teaching what I already knew. I learned why printers use cyan, magenta and yellow, and why they can mix brighter colours like a clean pink, purple or turquoise that red, yellow and blue cannot. I also learned how the paint primaries and light primaries are linked: two light primaries mixed together make a paint primary, and the other way round. My first attempt at the paint maths averaged the colours, which gave a pale green and grey instead of a proper green. I switched to a cyan, magenta and yellow model where cyan and yellow really do make green, and it showed me that in a learning project, getting the model right comes first.

**Planning and testing.** My proposal included paint splats on the real walls of the room and passthrough, and those did not make it in. I learned to cut scope and focus on making the core of the experience work well, rather than building lots of half-finished features. I also learned to test in small steps: I added keyboard shortcuts so I could test in the XR Simulator quickly, wrote a test scene for the colour maths, and used feature branches so new features did not break the working version.

# Proposal

**Team:** Solo, Emma Radojcic (C22369396)

**Repo:** https://github.com/emmaradojcic/ColourLab

### What will the learner learn?

How colour mixing works, and why mixing light is different from mixing paint.

Most people learn in school that red and yellow make orange. Far fewer people know that red and green **light** make yellow, while red and green **paint** make a muddy brown. Screens, stage lights and the Quest itself all mix light, not paint. By the end the learner will be able to:

- Name the primary colours for paint (cyan, magenta, yellow) and for light (red, green, blue)
- Predict what two colours make when mixed as paint and as light
- Control the result by changing the amounts of each colour
- Make tints and shades by adding white or black
- Explain in their own words why light and paint mix differently

### How will they learn it?

Colour Lab has three ways to mix colour, each built around a different interaction:

**Paint mode: splat paint on your walls**
The learner grabs paint pots and pours or flicks paint onto the real walls of their room. Each throw leaves a paint splat, and where splats overlap the colours mix like real paint, getting darker as more colours are added (subtractive mixing).

**Light mode: shine torches on your walls**
The learner picks up red, green and blue torches and points the beams at a wall. Where two beams overlap they see the mixed colour: red and green make yellow, green and blue make cyan, and all three make white. Colours get brighter as more are added (additive mixing). This is how stage lighting works.

**Bowl mode: get the amounts exactly right**
For precise challenges, the learner drops colour orbs into a mixing bowl. Every orb adds one part of that colour, so they control the **amounts**, not just which colours they use. Two parts magenta and one part yellow gives a different red to one of each. A 3D switch on the bowl changes it between paint rules and light rules.

Each level follows the same pattern:

1. **Show.** A short voice-over and animation demonstrates the idea.
2. **Try.** A target colour appears, e.g. "Make orange". The learner mixes, watching the colour change as they go.
3. **Check.** They press "Done" and get a score based on how close they got. If they're off, a hint tells them which way ("A bit too red, try more yellow"). A reset button lets them start again.

### Levels

| Level | Topic | Mode | Example challenge |
|---|---|---|---|
| 1 | Paint primaries: cyan, magenta and yellow | Paint | Splat cyan and yellow on the wall to make green |
| 2 | Amounts | Bowl | Make orange, then a redder orange, by changing how much of each colour goes in |
| 3 | Light primaries: red, green and blue | Light | Make a yellow spot on the wall using red and green torches, which paint can't do |
| 4 | Light vs paint | Paint and Light | Splat red and green paint next to red and green light beams and compare: brown vs yellow |
| 5 | Tints and shades | Bowl (paint rules) | Make pink by adding white to red, or navy by adding black to blue |
| 6 | Final challenge | All three | Match five target colours as closely as possible against the clock |

The learner starts with paint, which they already know from school, then discovers that light breaks those rules. Level 4 puts both side by side on the same wall so they can see the difference for themselves.

### Interactions

- Grabbing paint pots, torches and orbs (XR Tools pickables)
- Pouring and flicking paint at the walls, using the throw speed and direction
- Pointing torches to aim light beams
- Dropping orbs into the bowl
- Pinching with hand tracking to grab and reset
- Pressing buttons in 3D space for Done, Reset, the bowl's paint/light switch and the menu
- Walking around the room to reach different walls

### Feedback and progression

- A score for how close the mix is to the target, with stars per level
- Hints that say which colour to add more of
- Each colour has its own short sound, so mixing plays a little chord
- Particle bursts and splat animations when paint hits the wall
- Haptic pulse on the controllers when a mix succeeds (when using controllers)

### How the colour mixing works

Getting the maths right is the core of the project, because a wrong model would teach the wrong thing.

- **Paint** uses a subtractive model: colours are combined by multiplying them (a weighted version for amounts), so mixing makes colours darker, the way pigments absorb light. I will also look at pigment-mixing approaches like Mixbox for more realistic results.
- **Light** uses an additive model: colours are added together and clamped, so mixing makes colours brighter. On the walls, this comes naturally from overlapping SpotLight3D beams in Godot.
- **Scoring** measures the distance between the mixed colour and the target colour.

### Technology

- **Godot 4.7** with GDScript
- **Godot OpenXR Vendors** for passthrough, hand tracking and the Meta Scene SDK (to find the walls in the learner's room)
- **Godot XR Tools** for pickables, buttons and UI in 3D
- **Hand Pose Detector** for a pinch gesture to grab or reset
- **Godot systems:** signals, tweens, GPU particles (splats and mix bursts), shaders (glowing orbs and light beams), decals (paint splats on walls), SpotLight3D (torches), timers (final challenge countdown), spatial audio, AnimationPlayer (level intros), scene switching between levels
- **XR Simulator** for testing at home between lab sessions on the Quest

### Original content and style

- A consistent "colour lab" look: glass paint pots, chunky torches and a ceramic mixing bowl, all made by me
- Sound effects and voice-over recorded by me
- Any borrowed assets will be credited with links in the final README

### Scope

**Core:** bowl mode with paint and light rules, light mode with torches, Levels 2 to 5, scoring and hints. If wall splats aren't ready, Level 1 runs in the bowl.

**Stretch:** paint splats on real walls with the Meta Scene SDK, voice-over, the timed final challenge, hand-tracking pinch, and a pull request to one of the starter repos.

### Testing and project management

- Testing with classmates from mid-November, not just at the end, so there's time to act on feedback
- Feature branches for each mode, with regular commits and clear messages

### Plan

| Week of | Goal |
|---|---|
| 19 Oct | Quest export set up. Objects you can grab, running on the Quest in passthrough |
| 26 Oct | Colour mixing model for paint and light, tested. Bowl mode with amounts, Level 2 |
| 2 Nov | Torches and light mode, Level 3. **Proposal submitted by 6 Nov** |
| 9 Nov | Paint mode on the walls (Scene SDK and splats), Level 1. First test with classmates |
| 16 Nov | Light vs paint, tints and shades, Levels 4 and 5. Scoring and hints in every mode |
| 23 Nov | Final challenge, sound, particles and haptics |
| 30 Nov | Second round of testing and polish. README and video |
| 7 Dec | Buffer. **Final submission by 9 Dec** |
