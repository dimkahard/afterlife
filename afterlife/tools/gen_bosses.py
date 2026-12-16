"""Generate boss sprites: executioner, hollow_knight, abyssal_beast, hollow_king, first_death."""
import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
from pixelart import *

S = 64  # boss frame size

def frame(fn):
    img = new_img(S, S)
    d = ImageDraw.Draw(img)
    fn(d)
    img = outline(img, (8, 6, 12, 255))
    img = shade_vertical(img, 1.12, 0.8)
    return img

def strip(fn, n=4):
    return [frame(lambda d, i=i: fn(d, i)) for i in range(n)]

# ================= THE EXECUTIONER =================
def executioner(d, i, phase=1):
    bob = [0, 2, 0, 1][i % 4]
    cx = 32
    armor = (78, 74, 86, 255)
    armor_d = (54, 50, 62, 255)
    armor_l = (104, 100, 116, 255)
    rust = (110, 66, 50, 255)
    rage = phase >= 3
    if rage:
        armor = (96, 62, 60, 255)
        armor_d = (68, 40, 40, 255)
        armor_l = (130, 84, 74, 255)
    # legs (thick)
    leg_spread = 3 + phase
    d.rectangle([cx - 10 - leg_spread, 44 + bob, cx - 4 - leg_spread, 60], fill=armor_d)
    d.rectangle([cx + 4 + leg_spread, 44 + bob, cx + 10 + leg_spread, 60], fill=armor_d)
    d.rectangle([cx - 12 - leg_spread, 57, cx - 2 - leg_spread, 62], fill=(40, 36, 44, 255))
    d.rectangle([cx + 2 + leg_spread, 57, cx + 12 + leg_spread, 62], fill=(40, 36, 44, 255))
    # massive torso
    d.rounded_rectangle([cx - 15, 22 + bob, cx + 15, 48 + bob], radius=4, fill=armor)
    d.rectangle([cx - 15, 22 + bob, cx + 15, 26 + bob], fill=armor_l)
    # chest straps
    d.line([(cx - 10, 28 + bob), (cx + 8, 42 + bob)], fill=rust, width=3)
    d.line([(cx + 10, 28 + bob), (cx - 8, 42 + bob)], fill=rust, width=3)
    # pauldrons
    d.rounded_rectangle([cx - 22, 20 + bob, cx - 10, 32 + bob], radius=3, fill=armor_l)
    d.rounded_rectangle([cx + 10, 20 + bob, cx + 22, 32 + bob], radius=3, fill=armor_l)
    # spikes on pauldrons
    d.polygon([(cx - 22, 22 + bob), (cx - 27, 16 + bob), (cx - 19, 18 + bob)], fill=armor_d)
    d.polygon([(cx + 22, 22 + bob), (cx + 27, 16 + bob), (cx + 19, 18 + bob)], fill=armor_d)
    # helmet with slits
    d.rounded_rectangle([cx - 8, 8 + bob, cx + 8, 24 + bob], radius=3, fill=armor)
    d.rectangle([cx - 8, 12 + bob, cx + 8, 14 + bob], fill=(20, 16, 22, 255))
    # glowing eye slits
    eye = (255, 120, 60, 255) if rage else (240, 200, 90, 255)
    d.rectangle([cx - 6, 12 + bob, cx - 2, 14 + bob], fill=eye)
    d.rectangle([cx + 2, 12 + bob, cx + 6, 14 + bob], fill=eye)
    # executioner's axe (right side)
    swing = [-10, 0, 12, 4][i % 4] if phase >= 2 else [-4, 0, 6, 2][i % 4]
    ax = cx + 20
    ay = 30 + bob
    # haft
    for k in range(28):
        d.point((ax + k // 5, ay + k), fill=(86, 64, 46, 255))
        d.point((ax + 1 + k // 5, ay + k), fill=(64, 48, 36, 255))
    # blade
    bx = ax + 5
    by = ay + 24
    blade_c = (170, 174, 190, 255) if not rage else (190, 130, 120, 255)
    d.polygon([(bx, by - 6), (bx + 14 + swing // 3, by - 2), (bx + 14 + swing // 3, by + 12), (bx, by + 8)], fill=blade_c)
    d.polygon([(bx, by - 6), (bx + 14 + swing // 3, by - 2), (bx + 8, by + 2)], fill=(210, 214, 228, 255))
    # left arm with chain
    d.rectangle([cx - 20, 30 + bob, cx - 14, 44 + bob], fill=armor_d)
    for k in range(8):
        d.ellipse([cx - 24 + (k % 2) * 2, 44 + bob + k * 2, cx - 20 + (k % 2) * 2, 47 + bob + k * 2],
                  outline=(120, 116, 130, 255))
    # phase3: flames in eyes & cracks glowing
    if phase >= 2:
        for fx in range(cx - 14, cx + 15, 4):
            d.point((fx, 30 + bob + (fx % 5)), fill=(255, 140, 50, 200))

# ================= THE HOLLOW KNIGHT =================
def hollow_knight(d, i, phase=1):
    bob = [0, 1, -1, 0][i % 4]
    cx = 32
    black_armor = (36, 34, 46, 255)
    black_d = (24, 22, 32, 255)
    black_l = (56, 54, 72, 255)
    # cape flowing
    flow = [0, 2, -2, 1][i % 4]
    d.polygon([(cx - 8, 24 + bob), (cx + 8, 24 + bob), (cx + 14 + flow, 54), (cx - 14 - flow, 54)],
              fill=(70, 34, 44, 255))
    d.polygon([(cx - 8, 24 + bob), (cx, 24 + bob), (cx + 2 + flow, 54), (cx - 14 - flow, 54)],
              fill=(52, 24, 34, 255))
    # legs
    d.rectangle([cx - 8, 44 + bob, cx - 3, 58], fill=black_d)
    d.rectangle([cx + 3, 44 + bob, cx + 8, 58], fill=black_d)
    # torso slim
    d.rounded_rectangle([cx - 9, 24 + bob, cx + 9, 46 + bob], radius=3, fill=black_armor)
    d.rectangle([cx - 9, 24 + bob, cx + 9, 27 + bob], fill=black_l)
    # torn chest showing void
    if phase >= 2:
        d.ellipse([cx - 4, 30 + bob, cx + 4, 40 + bob], fill=(12, 10, 20, 255))
        d.point((cx - 1, 34 + bob), fill=(140, 200, 255, 255))
        d.point((cx + 2, 36 + bob), fill=(140, 200, 255, 255))
    # pauldrons asymmetric (one broken)
    d.rounded_rectangle([cx - 16, 21 + bob, cx - 7, 31 + bob], radius=2, fill=black_l)
    # right pauldron cracked
    d.rounded_rectangle([cx + 7, 22 + bob, cx + 15, 30 + bob], radius=2, fill=black_l)
    d.line([(cx + 9, 22 + bob), (cx + 13, 30 + bob)], fill=(10, 8, 14, 255))
    # helmet with curved horns
    d.rounded_rectangle([cx - 7, 10 + bob, cx + 7, 26 + bob], radius=3, fill=black_armor)
    # horns
    d.polygon([(cx - 7, 12 + bob), (cx - 16, 4 + bob), (cx - 14, 12 + bob)], fill=black_l)
    d.polygon([(cx + 7, 12 + bob), (cx + 16, 4 + bob), (cx + 14, 12 + bob)], fill=black_l)
    # visor glow
    glow = (120, 190, 255, 255) if phase < 3 else (255, 110, 110, 255)
    d.rectangle([cx - 5, 16 + bob, cx + 5, 18 + bob], fill=(8, 8, 14, 255))
    d.rectangle([cx - 4, 16 + bob, cx - 1, 18 + bob], fill=glow)
    d.rectangle([cx + 1, 16 + bob, cx + 4, 18 + bob], fill=glow)
    # greatsword
    ang = [-2.2, -1.6, -0.8, -1.4][i % 4]
    sx = cx + 14
    sy = 34 + bob
    for k in range(26):
        t = k / 26.0
        x = sx + int(math.cos(ang) * k)
        y = sy + int(math.sin(ang) * k)
        d.point((x, y), fill=(150, 156, 180, 255))
        d.point((x + 1, y), fill=(110, 116, 140, 255))
    # crossguard
    gx = sx + int(math.cos(ang) * 3); gy = sy + int(math.sin(ang) * 3)
    d.rectangle([gx - 3, gy - 1, gx + 3, gy + 2], fill=(90, 80, 60, 255))
    # phase3: reflections / copies aura
    if phase >= 3:
        for k in range(5):
            a = k * 1.256 + i
            ox = int(cx + math.cos(a) * 24); oy = int(34 + math.sin(a) * 20)
            d.ellipse([ox - 2, oy - 2, ox + 2, oy + 2], fill=(150, 200, 255, 160))

# ================= THE ABYSSAL BEAST =================
def abyssal_beast(d, i, phase=1):
    bob = [0, 2, 1, -1][i % 4]
    cx = 32
    flesh = (84, 58, 96, 255)
    flesh_d = (58, 38, 70, 255)
    bone = (196, 190, 176, 255)
    abyss = (120, 80, 220, 255)
    # wide low body
    d.ellipse([cx - 24, 24 + bob, cx + 24, 54 + bob], fill=flesh)
    d.ellipse([cx - 18, 28 + bob, cx + 14, 48 + bob], fill=flesh_d)
    # spine ridge of bones
    for k in range(7):
        bx = cx - 20 + k * 6
        h = 8 + (k % 3) * 3
        d.polygon([(bx, 26 + bob), (bx + 3, 26 + bob - h), (bx + 5, 26 + bob)], fill=bone)
    # head (front-left)
    hx = cx - 20
    hy = 30 + bob
    d.ellipse([hx - 8, hy - 6, hx + 8, hy + 10], fill=flesh)
    # jaw open with teeth
    jaw = [0, 3, 6, 2][i % 4]
    d.polygon([(hx - 8, hy + 4), (hx + 8, hy + 4), (hx + 6, hy + 8 + jaw), (hx - 6, hy + 8 + jaw)],
              fill=flesh_d)
    for k in range(5):
        tx = hx - 5 + k * 3
        d.polygon([(tx, hy + 4), (tx + 2, hy + 4), (tx + 1, hy + 7 + jaw)], fill=bone)
    # eye cluster
    eye_c = abyss if phase >= 2 else (255, 200, 80, 255)
    d.ellipse([hx - 2, hy - 4, hx + 3, hy + 1], fill=eye_c)
    d.point((hx, hy - 2), fill=(255, 255, 240, 255))
    # claws (4 limbs)
    lunge = [0, 4, 8, 3][i % 4]
    for lx, ly, sg in ((cx - 16, 48, -1), (cx + 10, 50, 1), (cx - 6, 52, -1), (cx + 18, 46, 1)):
        d.line([(lx, ly + bob), (lx + sg * (6 + lunge // 2), ly + 8 + bob)], fill=flesh_d, width=3)
        for c in range(3):
            d.polygon([(lx + sg * (6 + lunge // 2), ly + 8 + bob),
                       (lx + sg * (11 + lunge // 2), ly + 6 + bob + c * 2),
                       (lx + sg * (7 + lunge // 2), ly + 9 + bob + c * 2)], fill=bone)
    # tail sweep
    tail = [-6, 0, 6, 2][i % 4]
    d.line([(cx + 22, 38 + bob), (cx + 30, 42 + bob + tail)], fill=flesh, width=4)
    d.polygon([(cx + 30, 42 + bob + tail), (cx + 36, 38 + bob + tail), (cx + 33, 46 + bob + tail)], fill=bone)
    # phase3: abyssal fire along back
    if phase >= 3:
        for k in range(6):
            fx = cx - 16 + k * 7
            fy = 24 + bob - (k % 2) * 3
            d.ellipse([fx - 2, fy - 4, fx + 2, fy], fill=(160, 100, 255, 220))
    # phase2+: abyss orbs orbiting
    if phase >= 2:
        for k in range(3):
            a = i * 0.8 + k * 2.09
            ox = cx + int(math.cos(a) * 28); oy = 36 + int(math.sin(a) * 16)
            d.ellipse([ox - 3, oy - 3, ox + 3, oy + 3], fill=abyss)
            d.point((ox - 1, oy - 1), fill=(220, 200, 255, 255))

# ================= THE HOLLOW KING =================
def hollow_king(d, i, phase=1):
    bob = [0, 1, 0, -1][i % 4]
    cx = 32
    royal = (60, 44, 78, 255)
    royal_d = (40, 28, 56, 255)
    royal_l = (88, 66, 112, 255)
    gold = (212, 178, 90, 255)
    # long royal robe
    flow = [0, 2, -2, 1][i % 4]
    d.polygon([(cx - 12, 30 + bob), (cx + 12, 30 + bob), (cx + 18 + flow, 60), (cx - 18 - flow, 60)],
              fill=royal)
    d.polygon([(cx - 6, 34 + bob), (cx + 6, 34 + bob), (cx + 8, 60), (cx - 8, 60)], fill=royal_d)
    # gold trim
    d.line([(cx - 12, 30 + bob), (cx - 16 - flow, 60)], fill=gold, width=1)
    d.line([(cx + 12, 30 + bob), (cx + 16 + flow, 60)], fill=gold, width=1)
    # torso
    d.rounded_rectangle([cx - 11, 22 + bob, cx + 11, 40 + bob], radius=3, fill=royal)
    d.rectangle([cx - 11, 22 + bob, cx + 11, 25 + bob], fill=royal_l)
    # chest emblem
    d.polygon([(cx, 28 + bob), (cx - 4, 33 + bob), (cx, 38 + bob), (cx + 4, 33 + bob)], fill=gold)
    d.point((cx, 33 + bob), fill=(255, 240, 180, 255))
    # shoulders / cape mantle
    d.polygon([(cx - 16, 24 + bob), (cx - 8, 20 + bob), (cx - 8, 30 + bob), (cx - 18, 32 + bob)], fill=royal_l)
    d.polygon([(cx + 16, 24 + bob), (cx + 8, 20 + bob), (cx + 8, 30 + bob), (cx + 18, 32 + bob)], fill=royal_l)
    # head: hollow pale face
    d.ellipse([cx - 8, 8 + bob, cx + 8, 24 + bob], fill=(206, 198, 214, 255))
    # hollow sockets
    d.ellipse([cx - 5, 13 + bob, cx - 1, 18 + bob], fill=(24, 18, 34, 255))
    d.ellipse([cx + 1, 13 + bob, cx + 5, 18 + bob], fill=(24, 18, 34, 255))
    # eyes deep within
    eye = (255, 220, 120, 255) if phase < 4 else (255, 80, 80, 255)
    d.point((cx - 3, 15 + bob), fill=eye)
    d.point((cx + 3, 15 + bob), fill=eye)
    # crown
    d.rectangle([cx - 9, 4 + bob, cx + 9, 9 + bob], fill=gold)
    for k in range(5):
        px = cx - 8 + k * 4
        d.polygon([(px, 5 + bob), (px + 1, 0 + bob), (px + 3, 5 + bob)], fill=gold)
    d.point((cx, 2 + bob), fill=(255, 90, 90, 255))  # red gem
    # sword in right hand
    ang = [-1.9, -1.2, -0.5, -1.0][i % 4]
    sx = cx + 16; sy = 34 + bob
    for k in range(24):
        x = sx + int(math.cos(ang) * k)
        y = sy + int(math.sin(ang) * k)
        d.point((x, y), fill=(230, 226, 240, 255))
        d.point((x, y + 1), fill=(170, 166, 186, 255))
    # left hand: magic orb
    ox = cx - 18; oy = 34 + bob
    r = 4 + (1 if i % 2 == 0 else 0)
    d.ellipse([ox - r, oy - r, ox + r, oy + r], fill=(140, 110, 255, 230))
    d.point((ox - 1, oy - 1), fill=(240, 230, 255, 255))
    # phase 3+: throne shards orbiting
    if phase >= 3:
        for k in range(6):
            a = i * 0.6 + k * 1.05
            ox2 = cx + int(math.cos(a) * 26)
            oy2 = 34 + int(math.sin(a) * 22)
            d.polygon([(ox2, oy2 - 3), (ox2 + 2, oy2), (ox2, oy2 + 3), (ox2 - 2, oy2)], fill=gold)

# ================= THE FIRST DEATH (secret) =================
def first_death(d, i, phase=1):
    bob = [0, -1, 0, 1][i % 4]
    cx = 32
    # distorted mirror of player: pale, cracked, glitching
    skin = (222, 216, 228, 255)
    cloth = (72, 70, 90, 255)
    cloth_d = (50, 48, 66, 255)
    glitch = [0, 1, -1, 0][i % 4]
    # glitch offset slices
    ox1 = glitch * 2
    # legs
    d.rectangle([cx - 7, 46 + bob, cx - 3, 60], fill=cloth_d)
    d.rectangle([cx + 3, 46 + bob, cx + 7, 60], fill=cloth_d)
    # torso
    d.rounded_rectangle([cx - 10 + ox1, 24 + bob, cx + 10 + ox1, 48 + bob], radius=3, fill=cloth)
    d.rectangle([cx - 10 + ox1, 24 + bob, cx + 10 + ox1, 28 + bob], fill=(96, 94, 118, 255))
    # cracks with light
    for cxk, cyk in ((cx - 4, 30), (cx + 3, 36), (cx - 2, 42)):
        d.line([(cxk + ox1, cyk + bob), (cxk + 3 + ox1, cyk + 4 + bob)], fill=(255, 255, 255, 220), width=1)
        d.line([(cxk + 3 + ox1, cyk + 4 + bob), (cxk + 1 + ox1, cyk + 8 + bob)], fill=(180, 230, 255, 220), width=1)
    # arms
    arm_swing = [-3, 0, 3, 0][i % 4]
    d.rectangle([cx - 16 + ox1, 28 + bob, cx - 11 + ox1, 42 + bob], fill=cloth)
    d.rectangle([cx + 11 + ox1, 28 + bob, cx + 16 + ox1, 42 + bob], fill=cloth)
    d.rectangle([cx - 15 + ox1, 40 + bob, cx - 12 + ox1, 44 + bob], fill=skin)
    d.rectangle([cx + 12 + ox1, 40 + bob, cx + 15 + ox1, 44 + bob], fill=skin)
    # head
    d.ellipse([cx - 8 - ox1, 8 + bob, cx + 8 - ox1, 26 + bob], fill=skin)
    # hollow white eyes
    d.ellipse([cx - 5 - ox1, 14 + bob, cx - 1 - ox1, 19 + bob], fill=(255, 255, 255, 255))
    d.ellipse([cx + 1 - ox1, 14 + bob, cx + 5 - ox1, 19 + bob], fill=(255, 255, 255, 255))
    d.point((cx - 3 - ox1, 16 + bob), fill=(10, 8, 16, 255))
    d.point((cx + 3 - ox1, 16 + bob), fill=(10, 8, 16, 255))
    # no mouth — stitched line
    for k in range(5):
        d.point((cx - 4 - ox1 + k * 2, 22 + bob), fill=(40, 36, 50, 255))
    # echo rings around it
    if phase >= 2:
        for ring_i in range(3):
            r = 20 + ring_i * 5 + (i % 2)
            for a in range(0, 360, 30):
                ax = cx + int(math.cos(math.radians(a + i * 15)) * r)
                ay = 34 + int(math.sin(math.radians(a + i * 15)) * r * 0.7)
                if 0 <= ax < S and 0 <= ay < S:
                    d.point((ax, ay), fill=(200, 230, 255, 140))
    # reversed weapon (blade pointing to self)
    ang = 1.2 + math.sin(i) * 0.2
    sx = cx + 14; sy = 36 + bob
    for k in range(18):
        x = sx + int(math.cos(ang) * k)
        y = sy + int(math.sin(ang) * k)
        d.point((x, y), fill=(240, 240, 255, 255))
        d.point((x + 1, y), fill=(180, 180, 210, 255))
    # phase3: time-loop numbers/symbols floating (as pixel marks)
    if phase >= 3:
        for k in range(4):
            lx = cx - 24 + k * 14 + ox1 * 3
            ly = 10 + ((i + k) % 4) * 12
            d.rectangle([lx, ly, lx + 4, ly + 6], outline=(255, 255, 255, 180))

# Hand-placed material details: readable at native resolution and stable per frame.
def boss_details(d, name, i, phase):
    if name == "executioner":
        b = [0, 2, 0, 1][i % 4]
        hi, dark, rust = (145,141,149,255), (30,27,33,255), (163,100,68,255)
        for x in (12,16,48,52): d.point((x, 25+b), fill=hi)
        d.line([(21,34+b),(23,31+b),(26,32+b)], fill=hi)
        d.line([(40,34+b),(39,39+b),(36,40+b)], fill=dark)
        d.line([(29,22+b),(31,25+b),(33,23+b)], fill=dark)
        d.rectangle([29,42+b,34,44+b], fill=dark)
        d.point((31,43+b), fill=rust)
        for x in (19,23,41,45): d.line([(x,51),(x,55)], fill=(104,99,108,255))
        # Scarred iron helm, cheek plates, battered pauldrons and mail.
        d.line([(25,9+b),(28,7+b),(35,7+b),(39,10+b)],fill=hi,width=1)
        d.line([(25,17+b),(27,22+b),(31,24+b),(36,22+b),(39,17+b)],fill=dark,width=2)
        d.line([(30,15+b),(31,21+b),(33,22+b)],fill=hi)
        for dx,dy in ((14,27),(17,24),(46,24),(50,27),(22,39),(41,39)):
            d.point((dx,dy+b),fill=(192,169,134,255))
        d.line([(18,31+b),(20,35+b),(18,39+b)],fill=dark)
        d.line([(44,31+b),(42,35+b),(45,38+b)],fill=dark)
        d.line([(24,48),(29,50),(34,49),(39,48)],fill=hi)
    elif name == "hollow_knight":
        b = [0,1,-1,0][i % 4]
        steel, dark = (103,112,137,255), (18,16,27,255)
        d.line([(27,11+b),(30,10+b),(34,10+b)],fill=steel)
        d.line([(26,22+b),(32,24+b),(38,22+b)],fill=steel)
        d.line([(24,28+b),(27,30+b),(29,29+b)],fill=steel)
        if phase == 1:
            d.line([(28,31+b),(32,35+b),(36,31+b)],fill=steel)
            d.line([(29,36+b),(32,39+b),(35,36+b)],fill=steel)
        for x in (24,40): d.point((x,25+b),fill=(172,161,141,255))
        d.line([(22,47),(20,52)],fill=(119,63,73,255))
        d.line([(42,47),(44,52)],fill=(119,63,73,255))
        d.line([(17,5+b),(22,10+b),(24,12+b)],fill=(124,132,150,255))
        d.line([(47,5+b),(42,10+b),(40,12+b)],fill=(124,132,150,255))
        d.line([(29,20+b),(32,22+b),(35,20+b)],fill=(136,150,164,255))
        d.line([(25,41+b),(29,44+b),(35,44+b),(39,41+b)],fill=(84,92,114,255))
        for dx,dy in ((23,49),(25,52),(39,49),(41,52)): d.point((dx,dy),fill=(151,84,89,255))
    elif name == "abyssal_beast":
        b = [0,2,1,-1][i % 4]
        bone, edge, violet = (208,200,181,255),(123,91,127,255),(177,123,207,255)
        for k in range(4):
            x=22+k*7
            d.line([(x,30+b),(x+3,33+b),(x+4,38+b)],fill=edge)
            d.point((x+1,31+b),fill=bone)
        d.line([(17,45+b),(22,48+b),(28,49+b)],fill=edge)
        d.point((14,27+b),fill=violet)
        d.line([(35,43+b),(38,46+b),(42,44+b)],fill=(38,26,48,255))
        for x in (22,28,34,40,46):
            d.line([(x,33+b),(x+1,35+b),(x,37+b)],fill=(155,116,145,255))
            d.point((x+2,38+b),fill=(34,25,43,255))
        for x in (21,27,33,39,45): d.line([(x,25+b),(x+2,21+b)],fill=(237,227,199,255))
        d.line([(7,31+b),(9,33+b),(13,33+b)],fill=(38,26,48,255))
    elif name == "hollow_king":
        b = [0,1,0,-1][i % 4]
        gold, shadow = (236,200,112,255),(25,17,35,255)
        d.line([(25,8+b),(39,8+b)],fill=(120,85,48,255))
        for x in (26,29,35,38): d.point((x,6+b),fill=(255,231,156,255))
        d.line([(27,20+b),(30,22+b),(34,22+b),(37,20+b)],fill=(118,104,130,255))
        d.line([(25,28+b),(22,31+b),(24,34+b)],fill=gold)
        d.line([(39,28+b),(42,31+b),(40,34+b)],fill=gold)
        d.line([(29,44),(32,47),(35,44)],fill=(152,116,93,255))
        d.line([(30,50),(32,52),(34,50)],fill=gold)
        d.point((32,56),fill=(199,166,109,255))
        d.line([(25,9+b),(27,6+b),(27,3+b)],fill=(255,226,150,255))
        d.line([(37,9+b),(39,6+b),(39,3+b)],fill=(147,104,51,255))
        d.line([(30,10+b),(31,12+b),(30,14+b)],fill=(113,100,115,255))
        d.line([(26,18+b),(29,21+b),(35,21+b),(38,18+b)],fill=(111,95,114,255))
        d.point((31,19+b),fill=shadow);d.point((33,19+b),fill=shadow)
        d.line([(21,26+b),(25,25+b)],fill=(255,226,150,255))
        d.line([(39,25+b),(43,26+b)],fill=(255,226,150,255))
    elif name == "first_death":
        b = [0,1,0,-1][i % 4]
        d.line([(28,25+b),(32,28+b),(36,25+b)],fill=(136,151,175,255))
        d.line([(28,34+b),(30,37+b),(29,42+b)],fill=(123,182,210,255))

def detailed_boss(d, name, fn, i, phase):
    fn(d, i, phase)
    boss_details(d, name, i, phase)

BOSSES = {
    "executioner": executioner,
    "hollow_knight": hollow_knight,
    "abyssal_beast": abyssal_beast,
    "hollow_king": hollow_king,
    "first_death": first_death,
}

def gen_boss(name, fn):
    for phase in (1, 2, 3):
        frames = [frame(lambda d, i=i, p=phase: detailed_boss(d, name, fn, i, p)) for i in range(4)]
        suffix = "" if phase == 1 else f"_p{phase}"
        save_strip(frames, f"sprites/bosses/{name}_idle{suffix}.png")
    # attack: 4 exaggerated frames (phase 1 version + phase 3 version)
    atk = []
    for i in range(4):
        base = frame(lambda d, i=i: detailed_boss(d, name, fn, i, 1))
        # Animate recoil, commitment and recovery rather than replaying idle.
        dims = [(60,62),(64,62),(68,60),(63,63)][i]
        moved = base.resize(dims, Image.Resampling.NEAREST)
        canvas = new_img(S,S)
        canvas.alpha_composite(moved, ((S-dims[0])//2 + [-2,-1,3,1][i], S-dims[1]))
        atk.append(canvas)
    save_strip(atk, f"sprites/bosses/{name}_attack.png")
    # hurt: 1 frame tinted red
    hurt = tint(frame(lambda d: detailed_boss(d, name, fn, 0, 1)), (255, 80, 80), 0.4)
    save_strip([hurt], f"sprites/bosses/{name}_hurt.png")
    # death: 5 frames fading
    deaths = []
    for i in range(5):
        f = frame(lambda d, i=i: detailed_boss(d, name, fn, i, 1))
        a = np.array(f)
        fade = [1.0, 0.8, 0.55, 0.3, 0.0][i]
        a[:, :, 3] = (a[:, :, 3] * fade).astype(np.uint8)
        deaths.append(Image.fromarray(a))
    save_strip(deaths, f"sprites/bosses/{name}_death.png")
    print(f"  {name} OK")

def main():
    for name, fn in BOSSES.items():
        gen_boss(name, fn)

if __name__ == "__main__":
    main()
