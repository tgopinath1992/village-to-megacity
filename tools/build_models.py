"""The 3D models of Village to Megacity.  Blender -b --factory-startup -P tools/build_models.py"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE + '/../addons/bt_engine/tools')
from models_common import *
GLASS, WOOD, STONE, LEAF, TILE, CREAM, BRICK = '#8fd0ea', '#8a5a36', '#b9ae9c', ('#3f8f3a', '#8fce5c'), '#c8523a', '#f4e3c0', '#b8553c'

def win(m, x, y, z, w=.2, h=.24, r=(0, 0, 0), frame='#fff6e2'):
    m.box((w + .07, h + .07, .05), (x, y - .035, z), frame, bevel=.015, r=r); m.box((w, h, .07), (x, y, z), GLASS, bevel=.01, r=r, mat=WINDOW)
def side(m, x, y, z, w=.2, h=.24, frame='#fff6e2'):  # a window in the wall that looks to the side
    k = 1 if x > 0 else -1; m.box((.05, h + .07, w + .07), (x, y - .035, z), frame, bevel=.015); m.box((.07, h, w), (x, y, z), GLASS, bevel=.01, mat=WINDOW)
def door(m, x, z, w=.26, h=.46, c=WOOD): m.box((w + .08, h + .05, .05), (x, 0, z), '#fff6e2', bevel=.02); m.box((w, h, .08), (x, 0, z), c, bevel=.03); m.ball(.025, (x + w * .3, h * .45, z + .05), '#ffd24a', n=1, mat=SHINY)
def pot(m, x, z, s=1): m.cyl(.07 * s, .12 * s, (x, 0, z), '#c8643c', top=.09 * s, n=10, bevel=.01); m.ball((.13 * s, .12 * s, .13 * s), (x, .2 * s, z), LEAF, lumps=.18, joint=sway(.5))
def chimney(m, x, y, z, h, w=.16, c=BRICK): m.box((w, h, w), (x, y, z), c, bevel=.02); m.box((w + .06, .06, w + .06), (x, y + h - .05, z), '#e8dcc6', bevel=.02)

bit(); cloud(); pine(); tree(); bush(flower='#ff9ab8'); rock(); grass(); flower(); lamp(); slab(); disc(); star()
tree('fruit', fruit='#e8442e'); tree('round', leaf=('#4f9e4a', '#a8d86a'), wide=.85, seed=5)

# ---- homes ----
m = Model('home1'); m.cyl(.6, .58, (0, 0, 0), '#d9a066', top=.56, n=20); m.ball((.13, .3, .05), (0, .2, .57), '#5a3a22')
for i, (r, y, h) in enumerate(((.86, .5, .36), (.66, .76, .34), (.42, 1.0, .3))): m.cyl(r, h, (0, y, 0), ('#c8963e', '#f0cc72'), top=r * .36, n=22, bevel=.05)
m.cyl(.06, .2, (0, 1.24, 0), '#b07a34', n=8); pot(m, .5, .5); [win(m, .56 * math.sin(a), .28, .56 * math.cos(a), .14, .14, r=(0, math.degrees(a), 0), frame=WOOD) for a in (.9, -.9)]
m = Model('home2'); m.box((1.2, .62, .9), (0, 0, 0), CREAM, bevel=.04); m.box((1.26, .12, .96), (0, 0, 0), STONE, bevel=.03); m.roof((1.2, .52, .9), (0, .6, 0), TILE, over=.14)
chimney(m, .36, .72, -.16, .5); door(m, -.05, .46); win(m, -.4, .24, .46); win(m, .34, .24, .46); win(m, 0, .74, .46, .14, .14); [side(m, .61 * k, .24, 0) for k in (-1, 1)]; pot(m, -.62, .5); pot(m, .6, .52, .8)
m.roof((.5, .16, .24), (-.05, .52, .56), '#a8402c')
m = Model('home3'); m.box((1.1, 1.05, .95), (0, 0, 0), '#f6d9a4', bevel=.04); m.box((1.16, .1, 1.01), (0, .5, 0), '#ffffff', bevel=.03); m.roof((1.1, .5, .95), (0, 1.03, 0), '#b8452e', over=.15, hip=.35)
m.box((.7, .06, .26), (0, .54, .56), '#ffffff', bevel=.02); [m.box((.03, .18, .03), (x, .6, .67), WOOD, bevel=0) for x in (-.32, -.16, 0, .16, .32)]; m.box((.72, .04, .04), (0, .76, .67), WOOD, bevel=.01)
door(m, 0, .48, .28, .42, '#3f7a5a'); [win(m, x, .16, .48) for x in (-.36, .36)]; [win(m, x, .68, .48, .18, .26) for x in (-.36, 0, .36)]; [side(m, .56 * k, y, z) for k in (-1, 1) for y in (.16, .68) for z in (-.22, .22)]
for x in (-.28, 0, .28): m.ball((.1, .07, .07), (x, .64, .7), ('#3f8f3a', '#ff8fa8'), lumps=.2)
pot(m, .62, .5, .9)
m = Model('home4'); m.box((1.15, 1.9, .95), (0, 0, 0), '#c46a48', bevel=.04); m.box((1.22, .2, 1.02), (0, 0, 0), STONE, bevel=.03); m.box((1.24, .09, 1.04), (0, 1.86, 0), CREAM, bevel=.03)
for f in range(4):
    y = .28 + f * .41; m.box((1.19, .04, .99), (0, y + .29, 0), CREAM, bevel=.01)
    [win(m, x, y, .48, .17, .22) for x in (-.38, 0, .38) if f or x]; [side(m, .58 * k, y, z, .17, .22) for k in (-1, 1) for z in (-.24, .24)]
    if f in (1, 2, 3): m.box((.34, .05, .16), (.38, y - .07, .55), '#ffffff', bevel=.015); m.ball((.14, .07, .06), (.38, y + .02, .6), LEAF, lumps=.2)
door(m, 0, .49, .28, .42, '#35566b'); m.cyl(.16, .24, (-.3, 1.94, -.1), WOOD, n=12); m.cyl(.19, .12, (-.3, 2.16, -.1), '#7a4a2c', top=.01, n=12); m.ball((.2, .13, .2), (.28, 1.98, .1), LEAF, lumps=.2)
m = Model('home5')
m.lathe([(0, 0), (.58, 0), (.6, .1), (.56, .14), (.54, 2.3), (.5, 2.36), (0, 2.38)], (0, 0, 0), '#bfe6f2', n=24, mat=WINDOW)
for f in range(7): m.cyl(.63 if f % 2 else .68, .07, (0, .16 + f * .33, 0), '#f6faf8', n=24, bevel=.02); a = f * 1.9; [m.ball((.15, .1, .12), (.58 * math.cos(a + k), .27 + f * .33, .58 * math.sin(a + k)), LEAF, lumps=.2) for k in (0, .5, 2.6, 3.2)]
m.box((.34, .34, .14), (0, 0, .58), '#f6faf8', bevel=.03); m.box((.22, .26, .16), (0, 0, .59), GLASS, bevel=.02, mat=WINDOW); m.ball((.34, .18, .34), (0, 2.42, 0), LEAF, lumps=.2)
m = Model('home6')
for k, h in ((-1, 2.7), (1, 2.2)):
    m.box((.52, h, .7), (.33 * k, 0, -.04 * k), '#bfe6f2', bevel=.12, mat=WINDOW)
    for f in range(int(h / .3)): m.box((.56, .05, .74), (.33 * k, .18 + f * .3, -.04 * k), '#f6faf8', bevel=.02)
    m.box((.5, .08, .66), (.33 * k, h - .03, -.04 * k), '#e8f4f0', bevel=.03); m.ball((.2, .14, .24), (.33 * k, h + .06, -.04 * k), LEAF, lumps=.2)
m.box((.5, .16, .36), (0, 1.35, 0), '#f6faf8', bevel=.05); m.ball((.2, .1, .15), (0, 1.54, 0), LEAF, lumps=.2); m.cyl(.02, .5, (-.33, 2.7, 0), '#e0e6ea', n=6); m.ball(.05, (-.33, 3.2, 0), '#ff5a4a', mat=GLOW, n=1); m.box((1.3, .1, .95), (0, 0, 0), '#dfe8e6', bevel=.03)
# ---- food ----
m = Model('food1')
for k, c in ((-1, '#7cc24a'), (0, '#e0622e'), (1, '#9b5ab8')):
    m.box((.42, .2, .95), (.48 * k, 0, 0), WOOD, bevel=.03); m.box((.34, .05, .87), (.48 * k, .17, 0), '#5a3a22', bevel=.02)
    for i in range(4): m.ball((.13, .12, .11), (.48 * k, .27, -.33 + i * .22), c if k else ('#3f8f3a', '#7cc24a'), lumps=.25, seed=i, joint=sway(.6)); k == 0 and m.ball(.05, (.06, .25, -.3 + i * .22), c, n=1)
m.cyl(.03, .8, (.74, 0, -.5), WOOD, n=6); m.box((.34, .05, .05), (.74, .55, -.5), WOOD, bevel=.01); m.ball(.12, (.74, .84, -.5), '#f0d8a0'); m.cyl(.2, .1, (.74, .9, -.5), '#e0b04a', top=.06, n=12)
m = Model('food2'); m.box((1.15, .42, .5), (0, 0, .1), '#c98a50', bevel=.03); [m.cyl(.035, 1.05, (x, 0, z), WOOD, n=8) for x in (-.55, .55) for z in (-.35, .4)]
for i in range(6): m.box((.2, .05, .98), (-.5 + i * .2, 1.06, .05), ('#e8483a', '#ffffff')[i % 2], bevel=.02, r=(16, 0, 0)); m.ball((.1, .07, .04), (-.5 + i * .2, .94, .52), ('#e8483a', '#ffffff')[i % 2])
for i, c in enumerate(('#e8442e', '#f5a623', '#7cc24a', '#9b5ab8')): m.box((.25, .08, .36), (-.42 + i * .28, .4, .12), WOOD, bevel=.02); [m.ball(.065, (-.48 + i * .28 + .11 * (j % 2), .5, .02 + .1 * (j // 2)), c, n=1, mat=SHINY) for j in range(6)]
m.box((.3, .28, .28), (.42, 0, -.28), '#b07a44', bevel=.03)
m = Model('food3'); m.box((1.0, .62, .85), (-.14, 0, 0), '#c43c2e', bevel=.03)
for z, y, h in ((0, .6, .5),): m.roof((1.0, h, .85), (-.14, y, 0), '#8a4a36', over=.08)
m.box((.42, .46, .06), (-.14, 0, .42), '#ffffff', bevel=.02); m.box((.36, .42, .08), (-.14, 0, .42), '#a83226', bevel=.01); [m.box((.05, .5, .1), (-.14, .0, .42), '#ffffff', bevel=0, r=(0, 0, k * 38)) for k in ()]; win(m, -.14, .72, .44, .16, .16)
m.cyl(.24, 1.15, (.6, 0, -.1), '#d8dee2', n=18, mat=SHINY); m.ball((.245, .22, .245), (.6, 1.15, -.1), '#aeb8be', cut=0.0, mat=SHINY); [m.cyl(.25, .03, (.6, .25 + .28 * i, -.1), '#b4bec4', n=18, bevel=0) for i in range(4)]
m.cyl(.15, .26, (.52, .15, .42), '#e8c04a', n=14, r=(0, 0, 90)); m.cyl(.15, .26, (.3, .15, .52), '#e8c04a', n=14, r=(0, 0, 90))
m = Model('food4'); m.box((1.1, .7, .85), (0, 0, 0), '#f8e4bc', bevel=.04); m.roof((1.1, .48, .85), (0, .68, 0), '#d2693c', over=.13); chimney(m, -.34, .8, -.14, .56)
m.box((.5, .34, .08), (.2, .18, .42), GLASS, bevel=.03, mat=WINDOW); [m.ball((.07, .05, .05), (.04 + i * .16, .24, .48), '#d8923e') for i in range(3)]; door(m, -.3, .44)
for i in range(6): m.box((.12, .04, .3), (-.1 + i * .12, .6, .54), ('#e8483a', '#ffffff')[i % 2], bevel=.01, r=(24, 0, 0))
m.ring(.15, .055, (.2, .98, .46), '#d8923e'); [side(m, .56 * k, .24, 0) for k in (-1, 1)]; pot(m, .62, .52)
m = Model('food5'); m.box((1.35, .62, .95), (0, 0, 0), '#f6d9a4', bevel=.04); m.cyl(.5, 1.36, (-.68, .6, 0), '#c8643c', n=28, r=(0, 0, -90), bevel=.02, sx=1.0); m.cyl(.43, 1.42, (-.71, .6, 0), '#bfe6f2', n=28, r=(0, 0, -90), bevel=.01, mat=WINDOW)
for x in (-.5, 0, .5): m.ring(.17, .03, (x, .32, .48), '#ffffff', arc=180, n=12, m=6); m.box((.32, .34, .06), (x, 0, .46), GLASS, bevel=.01, mat=WINDOW); [m.box((.04, .34, .08), (x + k * .17, 0, .48), '#ffffff', bevel=0) for k in (-1, 1)]
for i, c in enumerate(('#e8442e', '#f5a623', '#7cc24a')): m.box((.26, .14, .2), (-.5 + i * .5, 0, .6), WOOD, bevel=.02); [m.ball(.06, (-.57 + i * .5 + .07 * j, .17, .6), c, n=1, mat=SHINY) for j in range(3)]
m = Model('food6'); m.box((1.1, .14, 1.0), (0, 0, 0), '#e4ece8', bevel=.03)
for f in range(6): m.cyl(.5 - .012 * f, .09, (0, .14 + f * .4, 0), '#ffffff', n=26, bevel=.02); m.cyl(.36, .32, (0, .22 + f * .4, 0), '#bdf0cf', n=20, mat=WINDOW, bevel=0); [m.ball((.11, .1, .11), (.42 * math.cos(a), .29 + f * .4, .42 * math.sin(a)), ('#3f9a3a', '#a8e060'), lumps=.2, seed=f) for a in [i * math.pi / 4 + f * .4 for i in range(8)]]
m.ball((.46, .32, .46), (0, 2.5, 0), '#c8f6dc', cut=0.0, mat=WINDOW); [m.ring(.465, .018, (0, 2.5, 0), '#ffffff', r=(0, a, 0), arc=180, m=5) for a in (0, 60, 120)]
# ---- work ----
m = Model('work1'); [m.cyl(.05, .78, (x, 0, z), WOOD, n=8) for x in (-.52, .52) for z in (-.38, .38)]; m.roof((1.15, .42, .9), (0, .76, 0), '#a8683a', over=.08); m.box((1.1, .7, .06), (0, .04, -.38), '#c98a50', bevel=.01)
m.box((.6, .07, .3), (-.12, .34, .02), '#c98a50', bevel=.02); [m.box((.06, .34, .06), (x, 0, .02), WOOD, bevel=.01) for x in (-.36, .12)]; m.cyl(.09, .1, (-.25, .4, .02), '#c8643c', top=.06, n=10); m.cyl(.14, .5, (.4, .1, .18), '#b8854a', n=12, r=(90, 0, 0)); m.cyl(.14, .5, (.4, .34, .1), '#b8854a', n=12, r=(90, 0, 0)); m.ring(.24, .045, (-.5, .26, .46), WOOD, r=(0, 20, 0))
m = Model('work2'); m.box((1.1, .66, .85), (0, 0, 0), '#a89a8a', bevel=.05); m.roof((1.1, .42, .85), (0, .64, 0), '#7a4a3a', over=.12); chimney(m, .3, .6, -.1, .85, .26, '#8a7a6c'); m.ball((.26, .3, .1), (.2, .24, .4), '#3a2a24'); m.ball((.17, .18, .08), (.2, .16, .44), '#ff8a2a', mat=GLOW)
m.box((.24, .12, .12), (-.3, .26, .56), '#4a5058', bevel=.03, mat=METAL); m.box((.14, .26, .12), (-.3, 0, .56), WOOD, bevel=.03); win(m, -.3, .32, .44, .18, .18, frame='#6a5a4c')
m = Model('work3'); m.box((1.2, .6, .95), (0, 0, 0), BRICK, bevel=.03); m.cyl(.48, 1.2, (-.6, .58, 0), '#4f6f86', n=26, r=(0, 0, -90), bevel=.03); m.box((.56, .5, .07), (0, 0, .47), '#e8dcc6', bevel=.02); m.box((.48, .44, .09), (0, 0, .47), '#3a566a', bevel=.01); [m.box((.5, .02, .1), (0, .1 + .1 * i, .475), '#6a8ca2', bevel=0) for i in range(4)]
[win(m, x, .2, .48, .15, .22) for x in (-.43, .43)]; [m.ball((.02, .2, .2), (.6 * k, .64, 0), GLASS, mat=WINDOW) for k in (-1, 1)]; m.cyl(.2, .05, (0, .76, .44), '#ffd24a', n=12, r=(90, 0, 0), mat=METAL)
m = Model('work4'); m.box((1.25, .6, .9), (0, 0, 0), '#b8553c', bevel=.03)
for i in range(3): m.poly([(-.2, 0), (.2, 0), (.2, .3)], .9, (-.42 + i * .42, .58, 0), '#8a5a4a', bevel=.01); m.box((.02, .22, .7), (-.21 + i * .42, .62, 0), GLASS, bevel=0, mat=WINDOW)
for x in (-.3, .12): m.cyl(.12, 1.5, (x, .3, -.25), '#c8694c', top=.09, n=14); m.cyl(.11, .1, (x, 1.45, -.25), '#f0e4d0', top=.1, n=14); m.cyl(.115, .1, (x, 1.2, -.25), '#f0e4d0', n=14, bevel=.01)
[win(m, x, .18, .46, .16, .24) for x in (-.45, -.18, .45)]; door(m, .14, .46, .26, .38, '#3a566a'); m.cyl(.14, .34, (.72, 0, .2), '#8fa8b8', n=12, mat=SHINY)
m = Model('work5'); m.box((1.0, 2.1, .8), (0, 0, 0), '#3f8fd0', bevel=.05, mat=WINDOW)
for f in range(7): m.box((1.04, .06, .84), (0, .1 + f * .3, 0), '#f2f6f8', bevel=.015)
for x in (-.5, -.17, .17, .5): m.box((.05, 2.1, .84), (x, 0, 0), '#f2f6f8', bevel=.01)
m.box((1.1, .1, .9), (0, 2.08, 0), '#f2f6f8', bevel=.03); m.box((.4, .18, .3), (.2, 2.16, -.1), '#c8d2d8', bevel=.03); m.box((.44, .3, .12), (0, 0, .44), '#f2f6f8', bevel=.03); m.box((.3, .24, .14), (0, 0, .45), GLASS, bevel=.02, mat=WINDOW); m.ball((.18, .1, .18), (-.26, 2.2, .1), LEAF, lumps=.2)
m = Model('work6'); m.cyl(.55, .1, (0, 0, 0), '#e4ece8', n=26); m.cyl(.22, 1.5, (0, .08, 0), '#f2f6f8', top=.17, n=20); m.lathe([(0, 1.25), (.3, 1.3), (.62, 1.58), (.66, 1.68), (.6, 1.78), (.2, 1.98), (0, 2.0)], (0, 0, 0), '#f2f6f8', n=28); m.ring(.63, .075, (0, 1.68, 0), '#6fe0ff', r=(90, 0, 0), n=32, mat=WINDOW)
m.ball((.2, .18, .2), (0, 2.0, 0), '#6fe0ff', mat=WINDOW, cut=0.0); m.ring(.34, .03, (0, 2.3, 0), '#58c8e8', joint=rotor(speed=.8), mat=GLOW, r=(90, 0, 0)); m.cyl(.02, .5, (0, 2.15, 0), '#dfe8ee', n=6)
for i in range(3): a = i * 2.1 + .5; m.tube([(.46 * math.cos(a), .05, .46 * math.sin(a)), (.3 * math.cos(a), .7, .3 * math.sin(a)), (.4 * math.cos(a), 1.4, .4 * math.sin(a))], .04, '#c8d6dc'); m.ball((.14, .12, .14), (.48 * math.cos(a + 1), .16, .48 * math.sin(a + 1)), LEAF, lumps=.2)
# ---- landmarks ----
m = Model('banyan'); m.cyl(1.05, .16, (0, 0, 0), STONE, n=28); m.cyl(.95, .06, (0, .15, 0), '#7cb84a', n=28); m.tube([(0, .1, 0), (.05, .7, 0), (0, 1.3, 0)], [.34, .24, .2], '#8a6242', n=12)
for i in range(7): a = i * .9; x, z = .55 * math.cos(a), .55 * math.sin(a); m.tube([(x * .9, .12, z * .9), (x, .8, z), (x * .5, 1.35, z * .5)], [.05, .04, .06], '#9a7250', n=6)
R = random.Random(4)
for i in range(11): a = i * 2.4; r = .78 * math.sqrt(i / 11); m.ball((.5, .38, .5), (r * math.cos(a), 1.6 + .25 * (1 - r), r * math.sin(a)), ('#2f7d33', '#86c552'), n=3, lumps=.16, seed=i, joint=sway(.4, .8))
m = Model('clock'); m.box((.8, .3, .8), (0, 0, 0), '#c8a878', bevel=.04); m.box((.6, 1.8, .6), (0, .25, 0), '#e0bf8c', bevel=.03); m.box((.72, .1, .72), (0, 1.95, 0), '#f4e3c0', bevel=.03); m.box((.64, .5, .64), (0, 2.03, 0), '#e0bf8c', bevel=.03); m.box((.76, .08, .76), (0, 2.5, 0), '#f4e3c0', bevel=.03); m.cyl(.5, .6, (0, 2.56, 0), '#b8452e', top=.02, n=4, r=(0, 45, 0), bevel=.02); m.ball(.06, (0, 3.18, 0), '#ffd24a', mat=METAL)
for a in (0, 90, 180, 270):
    q = math.radians(a); n = (math.sin(q), math.cos(q)); m.cyl(.22, .05, (n[0] * .31, 2.28, n[1] * .31), '#fffdf2', n=20, r=(90, a, 0), mat=WINDOW, bevel=.01) if False else m.ball((.21 if a % 180 == 0 else .03, .21, .03 if a % 180 == 0 else .21), (n[0] * .33, 2.28, n[1] * .33), '#fff6d8', mat=WINDOW); m.box((.03 if a % 180 == 0 else .02, .15, .02 if a % 180 == 0 else .03), (n[0] * .37, 2.28, n[1] * .37), '#3a2a1a', bevel=0)
    m.box((.14 if a % 180 == 0 else .03, .5, .03 if a % 180 == 0 else .14), (n[0] * .3, 1.0, n[1] * .3), GLASS, bevel=.01, mat=WINDOW)
m = Model('wheel'); [m.tube([(x, 0, z), (0, 1.5, z * .45)], .07, '#f2f6f8') for x in (-.75, .75) for z in (-.3, .3)]; m.box((1.9, .14, .9), (0, 0, 0), '#c8d2d8', bevel=.03); m.cyl(.12, .5, (0, 1.5, -.25), '#e8483a', n=12, r=(90, 0, 0))
for z in (-.14, .14): m.ring(1.15, .045, (0, 1.5, z), '#e8483a', n=36, m=6, joint=turnz(0, 1.5, .5)); [m.box((.035, 2.3, .03), (1.15 * math.sin(math.radians(a)), 1.5 - 1.15 * math.cos(math.radians(a)), z), '#ffd24a', r=(0, 0, a), bevel=0, joint=turnz(0, 1.5, .5)) for a in range(0, 180, 30)]
for i in range(12): a = i * math.pi / 6; m.ball((.15, .15, .17), (1.15 * math.cos(a), 1.5 + 1.15 * math.sin(a), 0), ('#3fa9e8', '#ffd24a', '#7cc24a', '#ff8fb0')[i % 4], mat=SHINY, joint=turnz(0, 1.5, .5))
m = Model('stadium'); m.lathe([(0, .08), (.72, .1), (1.12, .66), (1.22, .7), (1.24, .6), (1.12, 0), (0, 0)], (0, 0, 0), '#e8eef0', n=32); m.cyl(.72, .03, (0, .09, 0), '#58b048', n=32, bevel=0); [m.cyl(.735 + .1 * i, .02, (0, .14 + .12 * i, 0), ('#3f8fd0', '#f2f6f8')[i % 2], top=.79 + .1 * i, n=32, bevel=0) for i in range(4)] if False else None
m.ring(1.17, .07, (0, .72, 0), '#3f8fd0', r=(90, 0, 0), n=36); m.box((.02, .01, 1.3), (0, .12, 0), '#ffffff', bevel=0); m.ring(.2, .012, (0, .125, 0), '#ffffff', r=(90, 0, 0), m=4)
for i in range(4): a = i * math.pi / 2 + .78; m.cyl(.035, 1.2, (1.25 * math.cos(a), 0, 1.25 * math.sin(a)), '#c8d2d8', n=6); m.box((.32, .2, .06), (1.25 * math.cos(a), 1.15, 1.25 * math.sin(a)), '#fff6d0', r=(0, 90 - math.degrees(a) + 180, 0), mat=WINDOW)
for i in range(24): a = i * math.pi / 12; m.box((.16, .3, .03), (1.14 * math.sin(a), .16, 1.14 * math.cos(a)), GLASS, r=(-10, math.degrees(a), 0), bevel=.01, mat=WINDOW)
m = Model('tower'); m.lathe([(0, 0), (.5, 0), (.34, .5), (.2, 1.4), (.14, 2.6), (.1, 3.4), (0, 3.42)], (0, 0, 0), '#eef3f5', n=18); m.lathe([(0, 2.5), (.2, 2.52), (.48, 2.74), (.5, 2.84), (.4, 2.98), (.12, 3.06), (0, 3.06)], (0, 0, 0), '#eef3f5', n=26); m.ring(.47, .06, (0, 2.82, 0), '#8fe0ff', r=(90, 0, 0), n=30, mat=WINDOW); m.cyl(.04, .9, (0, 3.35, 0), '#e8483a', top=.012, n=8); m.ball(.06, (0, 4.26, 0), '#ff5a4a', mat=GLOW, n=1)
for i in range(4): a = i * math.pi / 2; m.tube([(.75 * math.cos(a), 0, .75 * math.sin(a)), (.36 * math.cos(a), .6, .36 * math.sin(a)), (.2 * math.cos(a), 1.3, .2 * math.sin(a))], [.09, .07, .04], '#dfe8ec')
m = Model('crane'); [m.box((.05, 1.5, .05), (x, 0, z), '#f2b134', bevel=.01) for x in (-.1, .1) for z in (-.1, .1)]; [m.box((.26, .04, .26), (0, y, 0), '#f2b134', bevel=.01) for y in (.3, .6, .9, 1.2, 1.5)]; m.box((.5, .14, .5), (0, 0, 0), '#9aa4a8', bevel=.03)
m.box((1.5, .1, .1), (.42, 1.56, 0), '#f2b134', bevel=.02, joint=rotor(speed=.12)); m.box((.26, .2, .2), (-.34, 1.45, 0), '#6a7478', bevel=.03, joint=rotor(speed=.12)); m.box((.015, .7, .015), (.95, .88, 0), '#3a3a3a', bevel=0, joint=rotor(speed=.12)); m.box((.26, .12, .12), (.95, .78, 0), '#c8643c', bevel=.02, joint=rotor(speed=.12)); m.box((.2, .22, .2), (0, 1.3, .12), '#8fd0ea', bevel=.03, mat=WINDOW)
# ---- who is on the road ----
def body(m, L, W, h, y, c, top=None, tl=.6, th=.3, tz=0, wr=.13, rows=None, glass=GLASS):
    m.box((W, h, L), (0, y, 0), c, bevel=.09, mat=SHINY, seg=3); top and m.box((W * .9, th, L * tl), (0, y + h - .04, tz), glass, bevel=.08, mat=WINDOW, taper=.86); top and m.box((W * .8, .05, L * tl * .86), (0, y + h + th - .07, tz), top, bevel=.03, mat=SHINY)
    for z in rows or (-L * .3, L * .3): [(m.cyl(wr, .1, (W * .5 * k - .05, wr, z), '#2a2c34', n=14, r=(0, 0, -90), joint=wheel(wr, z), bevel=.02), m.cyl(wr * .5, .12, (W * .5 * k - .06, wr, z), '#d8dee2', n=6, r=(0, 0, -90), joint=wheel(wr, z), bevel=.01)) for k in (-1, 1)]
    for k in (-1, 1): m.ball((.06, .05, .03), (W * .32 * k, y + h * .5, L * .5), '#fff4c0', mat=WINDOW); m.ball((.05, .04, .03), (W * .34 * k, y + h * .55, -L * .5), '#ff5a4a', mat=GLOW)
m = Model('car'); body(m, 1.0, .5, .24, .12, '#3f7fd8', '#3f7fd8', .52, .24, -.06)
m = Model('van'); body(m, 1.15, .52, .5, .12, '#f4f6f6'); m.box((.47, .22, .1), (0, .4, .54), GLASS, bevel=.04, mat=WINDOW); [m.box((.02, .18, .24), (.26 * k, .42, .34), GLASS, bevel=.01, mat=WINDOW) for k in (-1, 1)]; [m.ball((.02, .1, .14), (.265 * k, .38, -.15), '#4fae5a') for k in (-1, 1)]
m = Model('bus'); body(m, 1.8, .6, .72, .13, '#e0402e', rows=(-.55, .55), wr=.15); m.box((.62, .22, 1.5), (0, .5, 0), GLASS, bevel=.02, mat=WINDOW); [m.box((.64, .22, .05), (0, .5, z), '#e0402e', bevel=0) for z in (-.5, -.17, .17, .5)]; m.box((.5, .26, .05), (0, .46, .89), GLASS, bevel=.03, mat=WINDOW); m.box((.58, .05, 1.7), (0, .84, 0), '#fff6e2', bevel=.02)
m = Model('rickshaw'); body(m, .8, .46, .2, .12, '#2f8a3e', rows=(-.24,), wr=.12); m.box((.44, .1, .66), (0, .62, -.06), '#f2c12e', bevel=.05); [m.box((.03, .34, .03), (.2 * k, .3, z), '#2f8a3e', bevel=0) for k in (-1, 1) for z in (.2, -.36)]; m.cyl(.11, .07, (-.035, .11, .32), '#2a2c34', n=12, r=(0, 0, -90), joint=wheel(.11, .32)); m.box((.38, .22, .04), (0, .34, .26), GLASS, bevel=.02, mat=WINDOW); m.ball(.14, (0, .5, .02), '#e8a04a'); [m.cyl(.05, .1, (.07 * k, .6, .02), '#e8a04a', top=.005, n=6) for k in (-1, 1)]
m = Model('tram'); body(m, 2.2, .58, .74, .14, '#3a8f6a', rows=(-.7, .7), wr=.12); m.box((.6, .26, 1.9), (0, .48, 0), GLASS, bevel=.02, mat=WINDOW); [m.box((.62, .26, .06), (0, .48, z), '#fff6e2', bevel=0) for z in (-.7, -.35, 0, .35, .7)]; m.box((.48, .28, .05), (0, .46, 1.09), GLASS, bevel=.03, mat=WINDOW); m.box((.5, .08, 1.8), (0, .87, 0), '#fff6e2', bevel=.03); m.tube([(0, .92, 0), (0, 1.1, .16), (0, 1.25, 0)], .015, '#56606a', n=5); m.box((.4, .02, .03), (0, 1.25, 0), '#56606a', bevel=0)
m = Model('pod'); m.ball((.3, .24, .5), (0, .36, 0), '#f6fafb', mat=SHINY, n=3); m.ball((.26, .2, .3), (0, .43, .14), '#7fe3ff', mat=WINDOW, n=3); m.ring(.26, .03, (0, .16, 0), '#58d8ff', r=(90, 0, 0), mat=GLOW)
m = Model('bicycle'); [(m.ring(.19, .022, (0, .2, z), '#2a2c34', r=(0, 90, 0), n=18, m=6, joint=wheel(.2, z)), m.box((.012, .36, .012), (0, .02, z), '#c8d2d8', bevel=0, joint=wheel(.2, z))) for z in (-.3, .3)]; m.tube([(0, .2, -.3), (0, .46, -.12), (0, .46, .2), (0, .2, .3)], .022, '#3a8f6a', n=6); m.tube([(0, .46, .2), (0, .6, .18), (.12, .62, .14)], .018, '#56606a', n=5); m.tube([(0, .6, .18), (-.12, .62, .14)], .018, '#56606a', n=5)
m.cyl(.085, .26, (0, .56, -.1), '#e8a030', top=.1, n=14, bevel=.03); m.ball(.105, (0, .95, -.06), '#a8683e', n=2); m.ball((.115, .1, .115), (0, .99, -.07), '#1c1210', n=2, cut=.1); [m.ball(.013, (.04 * k, .96, .04), '#2a201c', n=1) for k in (-1, 1)]; [m.tube([(.09 * k, .78, -.06), (.14 * k, .68, .06), (.12 * k, .63, .15)], .032, '#e8a030', n=6) for k in (-1, 1)]; [m.tube([(.06 * k, .56, -.1), (.1 * k, .42, .06), (.07 * k, .24, 0)], .038, '#4a5a8a', n=6, joint=leg(k * .6, .5, -.1)) for k in (-1, 1)]; m.box((.2, .14, .16), (0, .5, .36), '#b8854a', bevel=.02)
m = Model('cart'); m.box((.5, .22, .62), (0, .3, -.34), '#b07a44', bevel=.03); [m.ball(.1, (x, .55, z), '#f0c040', n=1, lumps=.2) for x in (-.12, .12) for z in (-.5, -.34, -.18)]; [(m.ring(.22, .035, (.3 * k, .24, -.34), WOOD, r=(0, 90, 0), n=18, m=6, joint=wheel(.24, -.34)), [m.box((.03, .42, .03), (.3 * k, .03, -.34), WOOD, bevel=0, joint=wheel(.24, -.34))]) for k in (-1, 1)]; [m.box((.03, .03, .8), (.15 * k, .38, .3), WOOD, bevel=.005) for k in (-1, 1)]
m.blob([((0, .48, .42), (.17, .17, .28), '#f2eee6'), ((0, .68, .74), (.12, .13, .14), '#f2eee6'), ((0, .64, .87), (.07, .06, .08), '#fff8f0')], voxel=.04); m.eyes(.06, .72, .84, .026); [m.cyl(.035, .36, (.09 * k, 0, z), '#e4ddd0', n=8, joint=leg(k * f, .36, z)) for k in (-1, 1) for z, f in ((.25, 1), (.58, -1))]; [m.tube([(.05 * k, .8, .72), (.08 * k, .93, .68)], [.025, .008], '#8c7860', n=5) for k in (-1, 1)]; [m.ball((.08, .03, .04), (.15 * k, .73, .7), '#f2eee6', r=(0, 0, -15 * k)) for k in (-1, 1)]
def basket(m): m.cyl(.11, .15, (.42, .36, .22), '#c98a50', top=.14, n=12, joint=HAND); [m.ball(.05, (.42 + x, .53, .22), '#e8442e', n=1, joint=HAND) for x in (-.05, .05)]
def case(m): m.box((.1, .22, .3), (.43, .22, .18), '#8a4a2c', bevel=.03, joint=HAND)
human('woman1', '#a8683e', '#1c1210', '#3f86c8', '#3f86c8', 'long', hold=basket, skirt=True); human('man1', '#e8b48a', '#5a3018', '#34405a', '#2b3348', hold=case, wide=1.1)
human('woman2', '#f0c8a4', '#a84a20', '#e86a8a', '#e86a8a', 'bun', skirt=True); human('man2', '#8a5432', '#1c1210', '#4f9e5a', '#6a5240', hat='cap', hatc='#f2b134', beard='#1c1210')
m = Model('balloon', ground=False, ao=.6); m.lathe([(0, 1.5), (.32, 1.42), (.56, 1.14), (.6, .88), (.5, .58), (.26, .28), (.16, .2), (0, .2)], (0, 0, 0), '#e8483a', n=24)
for i in range(6): a = i * math.pi / 3; m.tube([(.15 * math.cos(a), .22, .15 * math.sin(a)), (.52 * math.cos(a), .6, .52 * math.sin(a)), (.605 * math.cos(a), .9, .605 * math.sin(a)), (.56 * math.cos(a), 1.16, .56 * math.sin(a)), (.3 * math.cos(a), 1.44, .3 * math.sin(a)), (0, 1.51, 0)], [.03, .07, .08, .075, .05, .02], '#ffe08a', n=6)
m.box((.24, .18, .24), (0, -.16, 0), '#b07a44', bevel=.03); [m.tube([(.1 * x, 0, .1 * z), (.12 * x, .22, .12 * z)], .01, WOOD, n=4) for x in (-1, 1) for z in (-1, 1)]; m.ball((.06, .1, .06), (0, .1, 0), '#ffb02a', mat=GLOW, n=1)
m = Model('plane', ground=False, ao=.6); m.ball((.14, .15, .9), (0, 0, 0), '#f6fafb', mat=SHINY, n=3); m.box((1.9, .04, .32), (0, -.04, .02), '#e4ecf0', bevel=.015); m.box((.7, .03, .18), (0, .06, -.74), '#e4ecf0', bevel=.01); m.box((.03, .34, .24), (0, .08, -.74), '#3f8fd0', bevel=.01, taper=.7); [m.cyl(.07, .26, (.42 * k, -.1, .0), '#3f8fd0', n=12, r=(90, 0, 0)) for k in (-1, 1)]; m.box((.1, .06, .1), (0, .06, .74), '#2a3a4a', bevel=.02, mat=SHINY)
m = Model('puff', ground=False, ao=.5); m.ball(.3, (0, 0, 0), '#ffffff', lumps=.15, seed=5)
m = Model('flag', ground=False, ao=.3); m.poly([(-.12, 0), (.12, 0), (0, -.26)], .02, (0, 0, 0), '#ffffff', joint=sway(-3, -.4))
m = Model('dash', ground=False, ao=0); m.box((.42, .02, .06), (0, -.01, 0), '#ffffff', bevel=0)
m = Model('bench'); m.box((.5, .04, .18), (0, .2, 0), '#b07a44', bevel=.01); m.box((.5, .2, .03), (0, .24, -.09), '#b07a44', bevel=.01, r=(-10, 0, 0)); [m.box((.04, .2, .16), (x, 0, 0), '#56606a', bevel=.01) for x in (-.2, .2)]
for i, (w, d, h, c) in enumerate(((.9, .9, 3.6, '#7f9cc4'), (.8, .8, 5.0, '#93a8d0'), (1.1, .8, 2.8, '#a8b4d8'))):  # far skyline
    m = Model('block%d' % (i + 1)); m.box((w, h, d), (0, 0, 0), c, bevel=.05); [m.box((w + .02, .12, d + .02), (0, .3 + f * .4, 0), '#c8e4f4', bevel=0, mat=WINDOW) for f in range(int(h / .4) - 1)]; m.box((w * .5, .3, d * .5), (0, h - .05, 0), c, bevel=.04)
m = Model('hill', ao=.3); m.ball((1, .5, 1), (0, 0, 0), ('#6fae4a', '#a2d468'), n=3, lumps=.1, cut=0.0)
save(HERE + '/../assets/models.bin')
