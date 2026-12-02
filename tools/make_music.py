# Makes the calm background music loop for Colour Lab.
# Run it from the project folder:
#     python tools/make_music.py
# It writes sounds/music.wav: 8 soft chords, 4 seconds each, with a gentle
# plucked arpeggio on top. The end leads straight back into the start, so
# the game can loop it forever without a click.

import wave
import numpy as np

RATE = 22050          # samples per second (low, to keep the file small)
CHORD_TIME = 4.0      # seconds per chord
VOLUME = 0.25         # the game also plays it quietly

# Notes as MIDI numbers (60 = middle C).
# C, Am, F, G, C, Em, F, G: a calm, friendly progression.
CHORDS = [
    [48, 55, 60, 64],
    [45, 52, 57, 60],
    [41, 48, 53, 57],
    [43, 50, 55, 59],
    [48, 55, 60, 64],
    [40, 47, 52, 55],
    [41, 48, 53, 57],
    [43, 50, 55, 59],
]


def frequency(note):
    return 440.0 * 2 ** ((note - 69) / 12)


def pad(note, length):
    # A soft, warm tone: a sine wave plus a quieter one an octave up.
    t = np.arange(length) / RATE
    f = frequency(note)
    tone = np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * 2 * f * t)
    # Fade in and out so each chord blends into the next.
    fade = int(0.8 * RATE)
    envelope = np.ones(length)
    envelope[:fade] = np.linspace(0, 1, fade)
    envelope[-fade:] = np.linspace(1, 0, fade)
    return tone * envelope


def pluck(note, length):
    # A short bell-like note that dies away, like a music box.
    t = np.arange(length) / RATE
    f = frequency(note)
    tone = np.sin(2 * np.pi * f * t) + 0.2 * np.sin(2 * np.pi * 3 * f * t)
    return tone * np.exp(-t * 3.0)


def main():
    chord_length = int(CHORD_TIME * RATE)
    total = chord_length * len(CHORDS)
    # One extra chord of space so the last chord's tail can wrap round.
    music = np.zeros(total + chord_length)

    for i, chord in enumerate(CHORDS):
        start = i * chord_length
        # Hold the chord, overlapping the next one a little.
        overlap = int(0.8 * RATE)
        length = chord_length + overlap
        for note in chord:
            music[start:start + length] += 0.12 * pad(note, length)
        # Arpeggio: the chord's top notes, an octave up, one every second.
        for beat in range(4):
            note = chord[1 + beat % 3] + 12
            at = start + beat * RATE
            length = 2 * RATE
            music[at:at + length] += 0.08 * pluck(note, length)

    # Wrap the tail past the end back onto the start, so the loop is seamless.
    tail = music[total:]
    music = music[:total]
    music[:len(tail)] += tail

    music = music / np.max(np.abs(music)) * VOLUME
    samples = (music * 32767).astype(np.int16)

    with wave.open("sounds/music.wav", "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(samples.tobytes())
    print("Wrote sounds/music.wav,", round(total / RATE), "seconds")


main()
