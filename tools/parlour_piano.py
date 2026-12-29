"""Build the five stereo samples used by the farm's MIDI piano.
Run from the project root with Python 3. No third-party instruments.
"""

import math
from pathlib import Path
import random
import struct
import wave

RATE = 24000
OUT = Path("audio/parlour")


def note(key):
    # Soft hammers, two slightly different string lengths. The higher
    # partials die first. Leave a little space for the wood to ring.
    hz = 440 * 2 ** ((key - 69) / 12)
    seconds = 5.5 - .036 * (key - 30)
    partials = []
    for h, amplitude in enumerate([1, .54, .29, .155, .11, .075, .044, .035, .014], 1):
        f = hz * h * math.sqrt(1 + .00019*h*h)
        if f > 8000:
            break
        damp = (1.12+key/117) * (.73+.31*h+.042*h*h) * (hz/300)**.17
        partials.append((2*math.pi*f, amplitude, damp))
    data = bytearray()
    rng = random.Random(key)
    for frame in range(int(RATE*seconds)):
        t = frame/RATE
        a = b = rng.uniform(-.063,.063)*math.exp(-81*t)
        for w,amp,decay in partials:
            gain = amp*math.exp(-decay*t)
            a += gain*math.sin(w*t)
            b += gain*math.sin(w*t*1.00125)
        env = (1-math.exp(-350*t))*min(1,(seconds-t)*22)*14100
        data.extend(struct.pack("<hh",round(env*(.73*a+.27*b)),round(env*(.68*b+.32*a))))
    with wave.open(str(OUT / f"felt{key}.wav"),"wb") as f:
        f.setparams((2,2,RATE,0,"NONE","NONE"))
        f.writeframes(data)


if __name__ == "__main__":
    for pitch in (32,48,64,80,96):
        note(pitch)
