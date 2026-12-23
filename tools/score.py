"""Mossbeck. Original stereo sound design and plucked-string score.
Run from any directory with Python 3 and NumPy. All loops have fixed boundaries.
"""
from pathlib import Path
import numpy as np
import wave
rng = np.random.default_rng(834)
HZ = 32000
ROOT = Path(__file__).resolve().parents[1] / "audio"
ROOT.mkdir(exist_ok=True)

def bed(seconds):
    return np.zeros((int(seconds*HZ), 2))

def write(title, samples, peak):
    samples *= peak*32766/np.max(abs(samples))
    with wave.open(str(ROOT/(title + ".wav")), "wb") as f:
        f.setparams((2, 2, HZ, 0, "NONE", "not compressed"))
        f.writeframes(np.rint(samples).astype("<i2").tobytes())

def add(buf, signal, when, pan):
    p = int(when*HZ)
    stereo = signal[:,None]*np.sqrt([.5-.5*pan,.5+.5*pan])
    indices = np.arange(p,p+len(stereo)) % len(buf)
    buf[indices] += stereo

def tone(buf, when, key, vol, duration, pan, timbre=1.):
    t = np.arange(int(HZ*duration))/HZ
    f = 440*2**((key-69)/12)*np.pi*2
    s = np.zeros_like(t)
    for h, v in [(1,1.), (2,.45), (3,.21), (4,.075),(5,.04)]:
        s += np.sin(t*f*h*(1+h*h*.00014))*np.exp(-(3+h)*t/duration)*v*(1 if h==1 else timbre)
    add(buf,vol*s*(1-np.exp(-230*t))*np.minimum(1,30*(duration-t)),when,pan)

def noise(n, lo, hi):
    s = np.fft.rfft(rng.normal(size=n))
    hz = np.fft.rfftfreq(n,1/HZ)
    s *= (1-np.exp(-(hz/lo)**2))*np.exp(-(hz/hi)**2)
    data = np.fft.irfft(s, n)
    return data / np.std(data)

def winds(buf):
    n = len(buf)
    phase = 2*np.pi*np.arange(n)/n
    for ch in range(2):
        gust = 1+.17*np.cos(phase*3+ch*.8)+.05*np.sin(7*phase+ch)
        buf[:,ch] = noise(n,95,450)*gust
        buf[:,ch] += noise(n,550,3200)*gust**2*.085

def patter(seconds):
    # A distant layer of rain and separate drops on leaves and timber.
    # Wrap tails across the loop point and keep each close drop in one place.
    rain = bed(seconds)
    phase = 2*np.pi*np.arange(len(rain))/len(rain)
    for ch in range(2):
        swell = 1+.16*np.sin(phase*3+ch*.3)+.09*np.cos(phase*7)
        rain[:,ch] = swell*(.031*noise(len(rain),400,2600)+.013*noise(len(rain),1700,5200))
    t = np.arange(int(.125*HZ))/HZ
    for count, level, lo, hi in [(86,.105,820,3600),(16,.275,520,1900)]:
        for _ in range(seconds*count):
            time = rng.uniform(0,seconds)
            pan = rng.uniform(-.87,.87)
            pitch = rng.uniform(lo,hi)
            decay = rng.uniform(58,132)
            envelope = (1-np.exp(-780*t))*np.exp(-decay*t)
            splash = noise(len(t),.48*pitch,1.85*pitch)
            tick = np.sin(2*np.pi*pitch*t*(1+rng.uniform(-1.5,1.9)*t))
            drop = envelope*(.76*splash+.24*tick)
            add(rain,drop*rng.uniform(.35,1.12)*level,time,pan)
    return rain

write('shower',patter(18),.37)

breeze = bed(24)
winds(breeze)
for when, pan, pitch in [(1,.71,1.),(7.4,-.6,.77),(19,.4,.88)]:
    for k,(f1,f2) in enumerate([(1940,2570),(2600,1850),(2140,2900),(2450,2170),(2350,1950)]):
        t = np.arange(4190)/HZ
        v = np.sin(2*np.pi*pitch*(f1*t+(f2-f1)*t*t*3.8)+.56*np.sin(81*t))
        add(breeze,v*np.sin(np.pi*t/t[-1])**2*rng.uniform(.6,1.54),when+.16*k+.24*(k//2),pan)
write('larks',breeze,.54)

beat = 60/76
song = bed(beat*32)
for bar, (bass, chord, lead) in enumerate([
        (38,[57,62,66],[74,76,78]), (35,[54,59,62],[81,0,78]),
        (31,[55,59,62],[76,74,71]), (33,[52,57,64],[69,0,0]),
        (38,[54,57,62],[66,69,74]), (42,[57,61,64],[73,71,69]),
        (31,[55,59,62],[67,69,71]), (33,[52,57,64],[76,0,0])]):
    start = 4*bar*beat
    tone(song,start,bass,.62,2.75,.01)
    for i,j in enumerate([0,1,2,1,0,2]):
        tone(song,start+beat*(.5+i*.5),chord[j],.30 if i!=3 else .14,1.96,-.37,.64)
    for i,key in enumerate(lead):
        if key:
            tone(song,start+beat*[0.,1.52,2.04][i],key,.47,2.22,.32,.32)
write("beck",song,.57)

for name, seq in [('brass',[81,88]),('stake',[43,50]),('bloom',[62,66,69,74]),('leaf',[74,81,83])]:
    sample = bed(1.7)
    for i,key in enumerate(seq):
        tone(sample,.113*i,key,.8,1.2 if name in ('bloom','leaf') else .28,.0)
    write(name,sample,.52)
boot = bed(.29)
t = np.arange(len(boot))/HZ
v = (.5*noise(len(t),65,240)+.24*noise(len(t),800,3600))*np.minimum(145*t,1)*np.exp(-23*t)
add(boot,v,0,0.)
write('boot',boot,.62)

brook = bed(9)
for ch in range(2):
    n = len(brook)
    swell = np.arange(n)/n
    brook[:,ch] = (noise(n,130,850)+.51*noise(n,1500,5900))*(.86+.23*np.cos(10*np.pi*swell+ch))
for _ in range(930):
    t = np.arange(2160)/HZ
    f = rng.uniform(240,1650)
    bubble = np.sin(2*np.pi*f*(t+rng.uniform(1,7)*t*t))
    add(brook,bubble*4.5*np.sin(np.pi*t/t[-1])**1.4*np.exp(-48*t),9*rng.random(),rng.uniform(-1,1))
write("beckwater",brook,.65)
