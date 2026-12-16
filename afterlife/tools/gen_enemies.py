"""Generate enemy sprites: lost, hunter, wraith, brute, cultist, abomination."""
import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
from pixelart import *

S = 32

def frame(draw_fn, bg=None):
    img = new_img(S, S)
    d = ImageDraw.Draw(img)
    draw_fn(d)
    img = outline(img)
    img = shade_vertical(img, 1.1, 0.85)
    return img

def strip_variants(draw_fn, n=4, jitter=0):
    frames = []
    for i in range(n):
        frames.append(frame(lambda d, i=i: draw_fn(d, i)))
    return frames

# ============ THE LOST: cursed hunched warrior ============
def lost_body(d, i):
    pal = dict(DEFAULT_PAL)
    pal["cloth"] = (74, 66, 82, 255)
    pal["cloth2"] = (52, 46, 60, 255)
    pal["skin"] = (140, 132, 118, 255)   # ashen skin
    pal["hair"] = (50, 44, 56, 255)
    pal["accent"] = (110, 60, 60, 255)
    bob = [0, 1, 0, -1][i % 4]
    sway = [-1, 0, 1, 0][i % 4]
    pose = {"bob": bob, "leg_l": sway, "leg_r": -sway, "arm_l": sway, "arm_r": -sway, "lean": 2}
    # rusted sword held low
    anchors = draw_humanoid_body(d, 16, 5, 1.0, pal, pose)
    hx, hy = anchors["hand_r"]
    for k in range(10):
        d.point((hx + k // 3, hy + k), fill=(120, 96, 70, 255))
        d.point((hx + 1 + k // 3, hy + k), fill=(90, 72, 54, 255))
    # glowing eyes
    d.point((13, 9 + bob), fill=(220, 90, 60, 255))
    d.point((18, 9 + bob), fill=(220, 90, 60, 255))

# ============ THE HUNTER: lean fast attacker ============
def hunter_body(d, i):
    pal = dict(DEFAULT_PAL)
    pal["cloth"] = (58, 66, 58, 255)
    pal["cloth2"] = (40, 48, 42, 255)
    pal["skin"] = (120, 128, 110, 255)
    pal["hair"] = (30, 36, 32, 255)
    pal["boots"] = (36, 40, 36, 255)
    bob = [0, -1, 0, 1][i % 4]
    lunge = [0, 2, 3, 1][i % 4]
    pose = {"bob": bob, "leg_l": 4 - i, "leg_r": -4 + i, "arm_l": -3, "arm_r": 3,
            "lean": lunge, "scarf": -4}
    anchors = draw_humanoid_body(d, 16, 5, 0.92, pal, pose)
    # twin claws
    for hand, sg in (("hand_r", 1), ("hand_l", -1)):
        hx, hy = anchors[hand]
        for c in range(3):
            for k in range(5):
                d.point((hx + sg * k, hy + c - 1 + k // 3), fill=(180, 190, 170, 255))
    # hood points
    d.polygon([(12, 4 + bob), (16, 0 + bob), (20, 4 + bob)], fill=pal["cloth2"])

# ============ THE WRAITH: ghostly floating ============
def wraith_body(d, i):
    bob = [0, -2, -3, -1][i % 4]
    cx = 16 + [-1, 0, 1, 0][i % 4]
    # wispy lower body instead of legs
    col = (140, 170, 200, 235)
    col2 = (100, 130, 170, 220)
    # head
    d.ellipse([cx - 4, 4 + bob, cx + 4, 11 + bob], fill=(190, 205, 230, 240))
    # hood
    d.polygon([(cx - 5, 9 + bob), (cx, 1 + bob), (cx + 5, 9 + bob)], fill=(70, 86, 116, 240))
    # hollow eyes
    d.rectangle([cx - 3, 7 + bob, cx - 1, 9 + bob], fill=(20, 24, 40, 255))
    d.rectangle([cx + 1, 7 + bob, cx + 3, 9 + bob], fill=(20, 24, 40, 255))
    # body robe
    d.polygon([(cx - 5, 11 + bob), (cx + 5, 11 + bob), (cx + 6, 22 + bob), (cx, 20 + bob), (cx - 6, 22 + bob)], fill=col)
    # trailing tail wisps
    for k in range(3):
        tx = cx - 3 + k * 3
        d.polygon([(tx, 21 + bob), (tx + 2, 21 + bob), (tx + 1, 24 + bob + (i + k) % 3)], fill=col2)
    # arms reaching
    d.line([(cx - 5, 13 + bob), (cx - 9, 16 + bob + (i % 2))], fill=col, width=2)
    d.line([(cx + 5, 13 + bob), (cx + 9, 15 + bob - (i % 2))], fill=col, width=2)

# ============ THE BRUTE: massive ============
def brute_body(d, i):
    pal = dict(DEFAULT_PAL)
    pal["cloth"] = (96, 74, 66, 255)
    pal["cloth2"] = (70, 54, 48, 255)
    pal["skin"] = (150, 120, 100, 255)
    pal["hair"] = (60, 46, 40, 255)
    pal["boots"] = (50, 40, 36, 255)
    pal["metal"] = (110, 90, 70, 255)
    bob = [0, 1, 0, 1][i % 4]
    # brute drawn bigger: scale 1.35, centered lower
    pose = {"bob": bob, "leg_l": 2 if i % 2 == 0 else -2, "leg_r": -2 if i % 2 == 0 else 2,
            "arm_l": -2, "arm_r": 2, "lean": 0}
    anchors = draw_humanoid_body(d, 16, 2, 1.35, pal, pose)
    # giant fists
    hx, hy = anchors["hand_r"]
    d.ellipse([hx - 3, hy - 2, hx + 4, hy + 5], fill=pal["skin"])
    hx2, hy2 = anchors["hand_l"]
    d.ellipse([hx2 - 4, hy2 - 2, hx2 + 3, hy2 + 5], fill=pal["skin"])
    # spiked shoulder
    d.polygon([(9, 9 + bob), (7, 5 + bob), (11, 8 + bob)], fill=pal["metal"])
    d.polygon([(23, 9 + bob), (25, 5 + bob), (21, 8 + bob)], fill=pal["metal"])
    # tiny glowing eyes
    d.point((14, 8 + bob), fill=(255, 180, 60, 255))
    d.point((18, 8 + bob), fill=(255, 180, 60, 255))

# ============ THE CULTIST: robed mage ============
def cultist_body(d, i):
    bob = [0, 1, 0, -1][i % 4]
    cx = 16
    # robe
    robe = (70, 50, 90, 255)
    robe2 = (52, 38, 68, 255)
    d.polygon([(cx - 6, 10 + bob), (cx + 6, 10 + bob), (cx + 8, 26 + bob), (cx - 8, 26 + bob)], fill=robe)
    d.polygon([(cx - 6, 10 + bob), (cx, 10 + bob), (cx - 1, 26 + bob), (cx - 8, 26 + bob)], fill=robe2)
    # hood
    d.polygon([(cx - 5, 11 + bob), (cx, 2 + bob), (cx + 5, 11 + bob)], fill=(44, 32, 58, 255))
    # void face
    d.ellipse([cx - 3, 6 + bob, cx + 3, 11 + bob], fill=(16, 12, 24, 255))
    # eyes
    glow = (170, 110, 255, 255) if i % 2 == 0 else (200, 150, 255, 255)
    d.point((cx - 1, 8 + bob), fill=glow)
    d.point((cx + 2, 8 + bob), fill=glow)
    # staff with orb
    sx = cx + 7
    for k in range(16):
        d.point((sx, 10 + k + bob), fill=(80, 60, 50, 255))
    oy = 9 + bob
    d.ellipse([sx - 3, oy - 3, sx + 3, oy + 3], fill=(150, 90, 255, 255))
    d.point((sx - 1, oy - 1), fill=(230, 210, 255, 255))
    # hand
    d.rectangle([cx + 5, 14 + bob, cx + 7, 16 + bob], fill=(130, 110, 140, 255))

# ============ THE ABOMINATION: twisted multi-limb ============
def abomination_body(d, i):
    bob = [0, 1, 1, 0][i % 4]
    cx = 16 + [-1, 0, 1, 0][i % 4]
    flesh = (130, 84, 90, 255)
    flesh2 = (100, 62, 70, 255)
    dark = (60, 36, 44, 255)
    # lopsided torso
    d.ellipse([cx - 8, 8 + bob, cx + 7, 22 + bob], fill=flesh)
    d.ellipse([cx - 5, 10 + bob, cx + 3, 18 + bob], fill=flesh2)
    # extra arm left
    swing = [0, 3, -2, 2][i % 4]
    d.line([(cx - 7, 13 + bob), (cx - 12, 17 + bob + swing)], fill=flesh, width=3)
    d.ellipse([cx - 14, 16 + bob + swing, cx - 10, 20 + bob + swing], fill=flesh2)
    # main arms
    d.line([(cx + 6, 12 + bob), (cx + 11, 15 + bob - swing)], fill=flesh, width=3)
    d.line([(cx - 3, 20 + bob), (cx - 6, 26 + bob)], fill=flesh2, width=3)
    d.line([(cx + 3, 20 + bob), (cx + 6, 26 + bob)], fill=flesh2, width=3)
    # heads: two
    d.ellipse([cx - 6, 2 + bob, cx + 1, 9 + bob], fill=flesh)
    d.ellipse([cx + 1, 4 + bob, cx + 7, 10 + bob], fill=flesh2)
    # eyes scattered
    d.point((cx - 4, 5 + bob), fill=(255, 220, 80, 255))
    d.point((cx - 1, 6 + bob), fill=(255, 220, 80, 255))
    d.point((cx + 4, 7 + bob), fill=(255, 100, 80, 255))
    # mouth teeth
    for k in range(3):
        d.point((cx - 4 + k * 2, 8 + bob), fill=(240, 235, 220, 255))
    # stitches
    for k in range(4):
        d.line([(cx - 6 + k * 3, 14 + bob), (cx - 5 + k * 3, 16 + bob)], fill=dark, width=1)

# ============ generator ============
ENEMIES = {
    "lost": lost_body,
    "hunter": hunter_body,
    "wraith": wraith_body,
    "brute": brute_body,
    "cultist": cultist_body,
    "abomination": abomination_body,
}

def enemy_details(d, name, i):
    if name == "lost":
        b = [0, 1, 0, -1][i % 4]
        d.line([(15,16+b),(19,18+b)],fill=(141,125,121,255))
        d.point((16,20+b),fill=(170,130,92,255))
    elif name == "hunter":
        b = [0,-1,0,1][i % 4]
        x = 16 + [0,2,3,1][i % 4]
        d.line([(x-3,15+b),(x,18+b),(x+3,15+b)],fill=(111,137,104,255))
        d.point((x,19+b),fill=(174,152,103,255))
    elif name == "wraith":
        b = [0,-2,-3,-1][i % 4]
        x = 16 + [-1,0,1,0][i % 4]
        d.line([(x-3,13+b),(x,15+b),(x+3,13+b)],fill=(191,216,227,230))
        d.point((x,18+b),fill=(225,240,255,240))
    elif name == "brute":
        b = [0,1,0,1][i % 4]
        d.line([(11,13+b),(15,16+b),(21,12+b)],fill=(170,143,112,255))
        d.rectangle([14,19+b,18,20+b],fill=(70,51,44,255))
        d.point((16,19+b),fill=(208,167,96,255))
    elif name == "cultist":
        b = [0,1,0,-1][i % 4]
        d.line([(13,14+b),(16,17+b),(19,14+b)],fill=(151,122,176,255))
        d.point((16,20+b),fill=(212,181,237,255))
        d.line([(11,23+b),(12,25+b)],fill=(155,125,171,255))
    elif name == "abomination":
        b = [0,1,1,0][i % 4]
        x = 16 + [-1,0,1,0][i % 4]
        d.line([(x-3,18+b),(x,19+b),(x+3,17+b)],fill=(190,139,134,255))
        d.point((x+2,12+b),fill=(222,177,144,255))

def gen_enemy(name, fn):
    original = fn
    def fn(d, i):
        original(d, i)
        enemy_details(d, name, i)
    # idle: 4 frames; walk: 4; attack: 4 (windup-strike-recover-recover); hurt 1; death 4
    idle = strip_variants(fn, 4)
    save_strip(idle, f"sprites/enemies/{name}_idle.png")
    # walk = idle with leg sway already in fn variants — reuse with different order
    walk = [fn and frame(lambda d, i=i: fn(d, i + 1)) for i in range(4)]
    save_strip(walk, f"sprites/enemies/{name}_walk.png")
    # attack: exaggerate — we just reuse frames (game will scale/rotate sprite during attacks)
    atk = [frame(lambda d, i=i: fn(d, i)) for i in range(4)]
    save_strip(atk, f"sprites/enemies/{name}_attack.png")
    # hurt: single tinted frame
    hurt = frame(lambda d: fn(d, 0))
    hurt = tint(hurt, (255, 90, 90), 0.45)
    save_strip([hurt], f"sprites/enemies/{name}_hurt.png")
    # death: 4 frames fading + collapsing
    deaths = []
    for i in range(4):
        f = frame(lambda d, i=i: fn(d, i))
        if i >= 2:
            a = np.array(f)
            fade = [1.0, 0.75, 0.45, 0.2][i]
            a[:, :, 3] = (a[:, :, 3] * fade).astype(np.uint8)
            # sink down
            f = Image.fromarray(a)
        deaths.append(f)
    save_strip(deaths, f"sprites/enemies/{name}_death.png")
    print(f"  {name} OK")

def main():
    for name, fn in ENEMIES.items():
        gen_enemy(name, fn)

if __name__ == "__main__":
    main()
