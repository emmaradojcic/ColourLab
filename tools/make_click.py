# Makes the button click sound for Colour Lab.
# Run it from the project folder:
#     python tools/make_click.py
# It writes sounds/click.wav: a short, soft "tock", like pressing a
# chunky plastic button.

import wave
import numpy as np

RATE = 22050      # samples per second
LENGTH = 0.08     # seconds: a click is very short


def main():
    t = np.arange(int(LENGTH * RATE)) / RATE
    # A low "body" tone that drops in pitch, plus a quick bright tap on top.
    pitch = 900 * np.exp(-t * 25) + 300
    body = np.sin(2 * np.pi * np.cumsum(pitch) / RATE)
    tap = np.random.default_rng(1).uniform(-1, 1, len(t)) * np.exp(-t * 400)
    # Both die away fast, so it sounds like a click and not a beep.
    sound = (0.8 * body * np.exp(-t * 60) + 0.25 * tap) * 0.6
    samples = (sound / np.max(np.abs(sound)) * 0.6 * 32767).astype(np.int16)

    with wave.open("sounds/click.wav", "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(samples.tobytes())
    print("Wrote sounds/click.wav")


main()
