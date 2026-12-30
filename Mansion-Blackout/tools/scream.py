"""Makes assets/audio/scream.wav: an original scream, from arithmetic only. Needs numpy and scipy."""
import sys

import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, lfilter, sosfilt

RATE, LENGTH = 44100, 1.15
rng = np.random.default_rng(5)
t = np.arange(int(RATE * LENGTH)) / RATE

# Pitch: a fast climb, a wavering hold and a drop.
pitch = np.interp(t, [0, 0.10, 0.30, 0.80, LENGTH], [480, 1020, 1150, 1040, 520])
drift = sosfilt(butter(2, 28, fs=RATE, output="sos"), rng.standard_normal(t.size))
pitch *= 1 + 0.018 * np.sin(2 * np.pi * 7.5 * t) + 0.02 * drift / np.abs(drift).max()
phase = np.cumsum(pitch) / RATE

# A voice: a buzz of harmonics, roughened by a slower throb the way a strained throat is.
buzz = sum(np.sin(2 * np.pi * k * phase) / k**0.8 for k in range(1, 16))
rough = 1 + 0.45 * np.sin(2 * np.pi * 0.5 * phase) + 0.25 * np.sin(2 * np.pi * 73 * t)
breath = rng.standard_normal(t.size) * (0.5 + 0.5 * np.clip(np.sin(2 * np.pi * phase), 0, 1))
source = buzz * rough + 0.9 * breath


def resonance(x, centre, width):
    r = np.exp(-np.pi * width / RATE)
    a = [1, -2 * r * np.cos(2 * np.pi * centre / RATE), r * r]
    y = lfilter([1 - r], a, x)
    return y / np.abs(y).max()


# The mouth: an open "aah".
voice = sum(g * resonance(source, f, w) for f, w, g in [(1050, 160, 1), (1750, 200, 0.8), (3100, 300, 0.6), (4300, 450, 0.3)])
voice = np.tanh(1.8 * voice / np.abs(voice).max())
voice *= np.interp(t, [0, 0.03, 0.75, LENGTH], [0, 1, 0.85, 0])
voice = sosfilt(butter(2, [250, 9000], "band", fs=RATE, output="sos"), voice)
wavfile.write(sys.argv[1], RATE, (voice / np.abs(voice).max() * 0.85 * 32767).astype(np.int16))
