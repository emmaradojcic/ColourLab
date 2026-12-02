# Makes the colour notes and the success sound for Colour Lab.
# Run it from the project folder:
#     python tools/make_tones.py
# It writes one short note per colour into sounds/, plus success.wav.
#
# Every colour has its own note, so mixing colours in the bowl plays a
# chord. The paint colours make a C major chord (C, E, G) and the light
# colours make a D major chord (D, F#, A), so paint and light sound
# different too. White is a high C and black is a low C.

import wave
import numpy as np

RATE = 44100      # samples per second
NOTE_TIME = 0.7   # seconds per colour note
LOUDNESS = 0.5    # 1 is the loudest a file can be

# Frequencies in Hz.
NOTES = {
    "cyan": 523.25,     # C5
    "magenta": 659.25,  # E5
    "yellow": 783.99,   # G5
    "red": 587.33,      # D5
    "green": 739.99,    # F#5
    "blue": 880.00,     # A5
    "white": 1046.50,   # C6
    "black": 261.63,    # C4
}

# The success sound: C, E, G, then high C, one after another.
SUCCESS_NOTES = [523.25, 659.25, 783.99, 1046.50]
SUCCESS_GAP = 0.12    # seconds between the notes
SUCCESS_TIME = 1.1    # seconds for the whole sound


def bell(freq, length):
    # A sine wave with a quieter one an octave up, dying away like a bell.
    t = np.arange(length) / RATE
    tone = np.sin(2 * np.pi * freq * t) + 0.3 * np.sin(2 * np.pi * 2 * freq * t)
    return tone * np.exp(-t * 5.6)


def save(name, sound):
    samples = (sound / np.max(np.abs(sound)) * LOUDNESS * 32767).astype(np.int16)
    with wave.open("sounds/" + name + ".wav", "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(samples.tobytes())
    print("Wrote sounds/" + name + ".wav")


def main():
    for name, freq in NOTES.items():
        save(name, bell(freq, int(NOTE_TIME * RATE)))

    # Each success note starts a little after the last, and they ring together.
    success = np.zeros(int(SUCCESS_TIME * RATE))
    for i, freq in enumerate(SUCCESS_NOTES):
        start = int(i * SUCCESS_GAP * RATE)
        success[start:] += bell(freq, len(success) - start)
    save("success", success)


main()
