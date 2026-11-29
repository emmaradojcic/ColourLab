# Makes the textures for the Colour Lab room, so every texture in the
# game is original. Run it from the project folder:
#     python tools/make_textures.py
# It writes PNG files into the textures/ folder.

import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = "textures"
random.seed(7)
np.random.seed(7)


def smooth_noise(width, height, scale):
    """Soft random noise: a small grid of random numbers, stretched up."""
    small = np.random.rand(max(2, height // scale), max(2, width // scale))
    img = Image.fromarray((small * 255).astype(np.uint8)).resize((width, height), Image.BICUBIC)
    return np.asarray(img).astype(np.float32) / 255.0


def wood(width, height, plank_height, base, seams):
    """Wooden planks: each plank a slightly different tone, with grain lines."""
    y, x = np.mgrid[0:height, 0:width].astype(np.float32)
    # Wavy grain lines running along the planks.
    wobble = smooth_noise(width, height, 64) * 18.0
    grain = 0.5 + 0.5 * np.sin((y + wobble) * 0.55 + smooth_noise(width, height, 16) * 3.0)
    fine = smooth_noise(width, height, 4)
    shade = 0.82 + 0.12 * grain + 0.06 * fine

    rgb = np.zeros((height, width, 3), np.float32)
    for row in range(height // plank_height):
        top = row * plank_height
        tone = random.uniform(0.85, 1.12)
        for c in range(3):
            rgb[top:top + plank_height, :, c] = base[c] * tone
    rgb *= shade[..., None]

    if seams:
        # Dark gaps between the planks, and staggered ends.
        for row in range(height // plank_height):
            top = row * plank_height
            rgb[top:top + 3, :, :] *= 0.45
            offset = random.randint(0, width)
            for end in range(offset % (width // 2), width, width // 2):
                rgb[top:top + plank_height, end:end + 3, :] *= 0.5
    return Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8))


def splat(size, seed):
    """A white paint splat on a clear background. The game tints it."""
    rnd = random.Random(seed)
    img = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(img)
    centre = size / 2
    # The main blob: a lumpy circle.
    points = []
    for i in range(48):
        angle = i / 48 * math.tau
        radius = size * 0.22 * (1 + 0.25 * math.sin(angle * rnd.randint(3, 6) + rnd.random() * 6) + rnd.uniform(-0.08, 0.08))
        points.append((centre + math.cos(angle) * radius, centre + math.sin(angle) * radius))
    draw.polygon(points, fill=255)
    # Arms that shoot out, with a droplet at the end.
    for _ in range(rnd.randint(6, 10)):
        angle = rnd.random() * math.tau
        length = size * rnd.uniform(0.28, 0.45)
        width = size * rnd.uniform(0.02, 0.05)
        end = (centre + math.cos(angle) * length, centre + math.sin(angle) * length)
        draw.line([(centre, centre), end], fill=255, width=int(width))
        r = width * rnd.uniform(0.8, 1.6)
        draw.ellipse([end[0] - r, end[1] - r, end[0] + r, end[1] + r], fill=255)
    # Loose drops around the outside.
    for _ in range(rnd.randint(8, 14)):
        angle = rnd.random() * math.tau
        dist = size * rnd.uniform(0.3, 0.47)
        r = size * rnd.uniform(0.008, 0.025)
        x, y = centre + math.cos(angle) * dist, centre + math.sin(angle) * dist
        draw.ellipse([x - r, y - r, x + r, y + r], fill=255)
    img = img.filter(ImageFilter.GaussianBlur(1.2))
    rgba = Image.new("RGBA", (size, size), (255, 255, 255, 0))
    rgba.putalpha(img)
    return rgba


os.makedirs(OUT, exist_ok=True)
wood(1024, 1024, 128, (150, 98, 58), seams=True).save(f"{OUT}/wood_floor.png")
wood(512, 512, 512, (176, 124, 78), seams=False).save(f"{OUT}/wood_table.png")
for n in range(1, 4):
    splat(512, n * 11).save(f"{OUT}/splat_{n}.png")
print("Textures written to", OUT)
