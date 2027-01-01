#!/usr/bin/env python3
"""Render original timber effects with stock Python 3, then import in Godot.

Run /usr/bin/python3 audio/make_timber.py from the project folder. Rendering
offline keeps the pulsed engine, stick-slip model and debris off the game thread.
The ten clips are separate so the sound of contact follows the falling tree.
"""
from array import array
from math import cos, exp, pi, sin, sqrt, tanh
from pathlib import Path
from random import Random
import sys
import wave

RATE = 32000
OUT = Path(__file__).resolve().parent / 'timber'
TAU = 2 * pi
rng = Random()
pick = rng.uniform


def frames(sec):
    return round(RATE * sec)


def noise(length, low, high):
    """Broad friction band, cut both above and below the material's range."""
    a, b = (1. - exp(-TAU * hz / RATE) for hz in (low, high))
    base = top = energy = 0.
    buf = []
    for i in range(frames(length)):
        top += b * (rng.random() * 2 - 1 - top)
        base += a * (top - base)
        x = top - base
        energy += x * x
        buf.append(x)
    gain = sqrt(len(buf) / max(energy, 1e-8))
    return [x * gain for x in buf]


def body(excitation, center, width):
    """An impulse in wood travels through several short, lossy resonances."""
    decay = exp(-pi * width / RATE)
    c1 = 2 * decay * cos(TAU * center / RATE)
    c2 = decay * decay
    a = b = power = 0.
    buf = []
    for sample in excitation:
        a, b = sample + c1 * a - c2 * b, a
        power += a * a
        buf.append(a)
    gain = sqrt(len(buf) / max(power, 1e-8))
    return [x * gain for x in buf]


def ramp(t):
    t = min(1., max(0., t))
    return t * t * (3 - 2 * t)


class Scene:
    def __init__(self, stem, length):
        self.stem = stem
        rng.seed('Mossbeck timber ' + stem)
        self.left = [0.] * frames(length)
        self.right = self.left.copy()

    def mix(self, at, buf, level, pan=0.):
        pos = frames(at)
        l, r = level * sqrt(1. - pan), level * sqrt(1. + pan)
        lag = round(pan * 15)
        for i in range(max(0, -pos - min(0, lag)),
                       min(len(buf), len(self.left) - pos - max(0, lag))):
            self.left[pos+i+lag] += buf[i] * l
            self.right[pos+i] += buf[i] * r

    def brush(self, start, length, level, low, high, pan, peak=.08):
        x = noise(length, low, high)
        n = len(x)
        for i in range(n):
            u = i/n
            x[i] *= ramp(u/peak) * ramp((1-u)/(1-peak))
        self.mix(start, x, level, pan)

    def split(self, at, level, size, pan):
        """A brittle edge followed by the short, hollow knock of the branch."""
        dur = .068 * size
        n = frames(dur)
        f = 1 / size
        attack = noise(dur, 180*f, min(13000., 4400*f))
        for i in range(n):
            attack[i] *= exp(-i * 10/n)
        self.mix(at, attack, .29*level, pan)
        for hz, width, gain in ((214, 37, .48), (598, 60, .36), (1470, 142, .19)):
            x = body(attack, hz * f * pick(.86, 1.14), width*f)
            self.mix(at, x, gain*level, pan)

    def groan(self, at, length, base, level, pan):
        # Wood fibres slip in irregular groups. Spacing tightens under load,
        # then opens out. Tiny doubled slips make the note catch and rasp.
        n = frames(length)
        impulse = [0.] * n
        t = 0.
        jitter = 1.
        while t < length - .002:
            u = t/length
            jitter = .65*jitter + .35*pick(.78, 1.3)
            hz = base * (.66 + .54*sin(pi*u) + .13*sin(13*u+.4))
            offset = frames(t)
            impulse[offset] = pick(.35, 1.15) * ramp(u/.08) * ramp((1-u)/.23)
            if rng.random() < .43:
                impulse[offset+rng.randint(6, 50)] = pick(-.3, .6) * impulse[offset]
            t += jitter/hz * (1.86 if rng.random() < .075 else 1)
        for hz, width, gain in ((176, 38, .45), (361, 45, .66), (689, 65, .56),
                                (1197, 112, .3), (2150, 196, .13)):
            y = body(impulse, hz * pick(.89, 1.19), width)
            self.mix(at, y, gain*level, pan)

    def litter(self, at, length, count, level, scale=1.):
        # Many uncorrelated little slips in a crown, thinning with time.
        for i in range(count):
            u = rng.random()**1.65
            amp = level * pick(.24, 1.) * (1-u)**1.2
            size = pick(.29,1.) * scale
            pan = pick(-.91,.91)
            if i % 4:
                self.brush(at + u*length, pick(.014,.094)*size,
                           amp, 1200/size, 11200, pan, pick(.07,.41))
            else:
                self.split(at + u*length, amp*.73, size, pan)

    def save(self):
        # Short, uneven outdoor reflections. No long indoor reverb tail.
        for a,b in ((self.left,self.right),(self.right,self.left)):
            for delay,gain in ((.023,.082),(.057,-.064),(.111,.04),(.173,.029)):
                k = frames(delay*pick(.84,1.13))
                filtered = 0.
                for i in range(k,len(a)):
                    filtered += .32*(b[i-k]-filtered)
                    a[i] += filtered * gain
        # Suppress DC, ease the very ends, then round sharp splinters gently.
        for channel in (self.left,self.right):
            lp = 0.
            n = len(channel)
            for i,x in enumerate(channel):
                lp += .005*(x-lp)
                channel[i] = (x-lp)*min(1., i/24., (n-1-i)/frames(.042))
        peak = max(max(map(abs,ch)) for ch in (self.left,self.right))
        audio = array('h')
        for l,r in zip(self.left,self.right):
            audio.append(round(30200*tanh(2.04*l/peak)))
            audio.append(round(30200*tanh(2.04*r/peak)))
        if sys.byteorder == 'big':
            audio.byteswap()
        with wave.open(str(OUT/(self.stem+'.wav')), 'wb') as file:
            file.setparams((2,2,RATE,0,'NONE','not compressed'))
            file.writeframes(audio.tobytes())
        print(self.stem, len(self.left)/RATE, 's')


def saw(small):
    length = .72 if small else .975
    s = Scene('chainsaw_limb' if small else 'chainsaw_cut_wood', length+.082)
    n = frames(length)
    spray = noise(length, 650, 7900)
    rasp = noise(length, 340, 4100)
    pulses, teeth = [0.]*n, [0.]*n
    p = q = 0.
    speed = .85
    for i in range(n):
        u = i/n
        load = .5+.28*sin(15*u)+.14*sin(51*u)+.08*rasp[i]
        target = (161 if small else 147) * (1.16-.24*load)
        target *= (.72+.28*ramp(u/.16))*(1.-.4*ramp((u-.79)/.21))
        speed += .005*(target-speed)
        p += speed/RATE
        q += 7.56*speed/RATE
        gain = ramp(u/.03)*ramp((1-u)/.2)
        if p >= 1.:
            pulses[i] = pick(.65,1.25)*gain
            p -= 1.
        if q >= 1.:
            teeth[i] = pick(.2,1.2)*gain*(.42+load)
            q -= pick(.86,1.14)
        spray[i] *= gain*(.52+.32*load+.18*cos(6.28*q))
        rasp[i] *= gain*(.6+.36*cos(6.28*p))
    for hz,bw,level in ((188,120,.52),(411,210,.37),(738,319,.21)):
        s.mix(0.,body(pulses,hz,bw),level,-.085)
    s.mix(0.,body(teeth,1470,802),.25,.068)
    s.mix(0.,rasp,.48,.043)
    s.mix(0.,spray,.54,-.027)
    s.litter(.064,length*.8,31,.39,.71)
    s.save()


def strain():
    s = Scene('tree_strain',.804)
    s.groan(0.,.39,82,.8,-.21)
    s.groan(.13,.51,134,1.,.14)
    s.groan(.414,.249,94,.72,-.08)
    s.brush(.012,.677,.45,78,580,0.,.55)
    for moment in (.068,.176,.347,.42,.495,.52,.57,.592):
        s.split(moment,pick(.48,.83),pick(.41,.91),pick(-.45,.45))
    s.save()


def crack(small):
    s = Scene('limb_snap' if small else 'trunk_crack',.55 if small else 1.01)
    depth = .74 if small else 1.43
    s.split(0.,1.55,1.1*depth,-.025)
    s.split(.023,1.2,.74*depth,.17)
    s.split(.052,.85,.92*depth,-.1)
    s.brush(.001,.17*depth,.88,110,4650,.12,.018)
    s.groan(.042,.323*depth,144/depth,.51,.05)
    for i in range(19 if small else 33):
        u = rng.random()**1.6
        s.split(.021+u*.46*depth,pick(.26,.89)*(1-u*.79),
                pick(.43,.96)*depth,pick(-.63,.63))
    if not small:
        s.groan(.284,.486,63,.35,-.22)
        s.split(.31,.72,1.94,.07)
        s.brush(.072,.615,.53,49,182,-.12,.19)
    s.save()


def rush(small):
    sec = .74 if small else 1.524
    s = Scene('limb_rush' if small else 'trunk_rush',sec+.11)
    for direction in (-1.,1.):
        s.brush(0.,sec,.59,91,825,direction*.44,.78)
        s.brush(.19*sec,.81*sec,.48,790,5650,direction*.76,.72)
        for i in range(6):
            t = pick(.04,.67)
            s.brush(t*sec,sec*pick(.113,.307),t*.74,541,7340,
                    direction*pick(.18,.81),pick(.35,.7))
    s.litter(.27*sec,.49*sec,54,.45,.64)
    s.litter(.54*sec,.38*sec,80,.63,.75)
    s.save()


def impact(small):
    depth = .68 if small else 1.
    s = Scene('limb_land' if small else 'trunk_land',1.62*depth)
    def thump(start,power):
        n = frames(.644*depth)
        x = noise(.644*depth,28,354)
        phase = 0.
        for i in range(n):
            t = i/RATE
            phase += TAU*(51.+76.*exp(-t/.029))/RATE/depth
            x[i] = (x[i]*.74+sin(phase)*1.3)*exp(-t*10./depth)*ramp(t/.006)
        s.mix(start,x,power,.04)
        s.mix(start,body(x,123/depth,78),power*.27,-.1)
    thump(0.,1.15 if small else 2.06)
    thump(.195*depth,.57 if small else .91)
    thump(.348*depth,.3)
    s.split(.002,1.03,1.58*depth,-.14)
    s.split(.041,1.34,1.45*depth,.17)
    for i in range(31 if small else 57):
        u=rng.random()**1.61
        s.split(.022+u*.77*depth,pick(.49,1.1)*(1.-u*.87),
                pick(.58,1.41)*depth,pick(-.84,.84))
    for pan in (-.68,.58):
        s.brush(0.,depth*.938,.58,174,5460,pan,.115)
        s.brush(.042,depth*1.17,.38,690,7100,pan,.145)
        s.brush(.013,depth*.743,.72,56,551,pan,.081)
    s.litter(.052,depth*1.28,112 if small else 194,.84,.93)
    s.save()


def settle():
    s = Scene('twig_settle',1.48)
    s.litter(.003,1.21,89,.53,.74)
    for moment,amp,size in ((.083,.48,.95),(.215,.31,.78),(.403,.33,.62),(.84,.15,.59),(1.12,.09,.41)):
        s.split(moment,amp,size,pick(-.84,.84))
    for pan in (-.81,.78):
        s.brush(0.,1.12,.095,1048,8350,pan,.17)
    s.save()


if __name__=='__main__':
    OUT.mkdir(exist_ok=True)
    for limb in (True,False):
        saw(limb)
        crack(limb)
        rush(limb)
        impact(limb)
    strain()
    settle()
