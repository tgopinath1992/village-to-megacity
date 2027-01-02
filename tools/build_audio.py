#!/usr/bin/env python3
"""Makes every sound in the game. Original work, no samples used."""
import math, random, struct, wave, pathlib
R = 22050; OUT = pathlib.Path(__file__).resolve().parent.parent / "audio"; random.seed(4)
def write(name, s, peak=0.8):
    m = max(abs(x) for x in s) or 1
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes(b"".join(struct.pack("<h", int(x / m * peak * 32767)) for x in s))
def noise(n, cut):
    y = 0; o = []
    for _ in range(n): y += cut * (random.uniform(-1, 1) - y); o.append(y)
    return o
def bells(notes, d, gap, parts=((1,1),(2.01,.4),(3.9,.15))):
    n = int((d+gap*len(notes))*R); o = [0.0]*n
    for k, f in enumerate(notes):
        st = int(k*gap*R)
        for i in range(int(d*R)):
            if st+i < n: o[st+i] += sum(a*math.sin(2*math.pi*f*m*i/R) for m, a in parts)*math.exp(-i/R*(5/d))*min(1, i/80)
    return o
def sweep(d, f0, f1, hiss=0.3):
    n = int(d*R); ns = noise(n, .2); ph = 0; o = []
    for i in range(n):
        t = i/n; ph += 2*math.pi*f0*(f1/f0)**t/R
        o.append((math.sin(ph)*.6 + ns[i]*hiss*3)*math.sin(math.pi*t)**1.5)
    return o
def pad(name, chord, bells_at, secs=16, level=.5):
    """A quiet loop. Whole-number cycles keep the join silent."""
    L = secs*R; o = [0.0]*L
    for k, f in enumerate(chord):
        f = round(f*secs)/secs; lfo = k % 3 + 1
        for i in range(L): o[i] += (.5/(k+1))*math.sin(2*math.pi*f*i/R)*(.6+.4*math.sin(2*math.pi*lfo*i/L + k))
    for _ in range(12):
        st = random.randrange(L); f = random.choice(bells_at)
        for i in range(int(2.2*R)): o[(st+i) % L] += .08*math.sin(2*math.pi*f*i/R)*math.exp(-i/R*2.4)*min(1, i/300)
    write(name, o, level)

n = int(.12*R); ns = noise(n, .3)
write("place", [(ns[i]*2 + math.sin(2*math.pi*190*i/R))*math.exp(-i/n*6)*min(1, i/30) for i in range(n)], .5)
write("merge", bells([523, 784, 1047], .35, .05), .55)
n = int(.22*R)
write("bell", [sum(math.sin(2*math.pi*f*i/R) for f in (1480, 1975))*math.exp(-i/n*4)*min(1, i/40) for i in range(n)], .4)
n = int(.5*R); ns = noise(n, .3)
write("build", [ns[i]*2.5*max(math.exp(-((i/n*4) % 1)*12), 0)*(1 if i/n < .8 else .4) for i in range(n)], .45)
write("buy", bells([587, 880], .25, .06), .5)
write("good", bells([523, 659, 784, 1047], .9, .1), .6)
write("no", bells([220, 185], .25, .1, ((1,1),(2,.3))), .45)
pad("air", (98, 146.8, 196, 246.9, 293.7), (783.99, 987.77, 1174.66, 1318.5), 20, .34)
