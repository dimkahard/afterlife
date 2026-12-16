"""Generate player sprites: idle, run, attack x3, dodge, hurt, death, cast."""
import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
from pixelart import *

S = 32  # frame size
PAL = dict(DEFAULT_PAL)
PAL["cloth"] = (52, 56, 76, 255)
PAL["cloth2"] = (38, 42, 60, 255)
PAL["accent"] = (92, 140, 170, 255)   # cold steel blue
PAL["hair"] = (30, 30, 40, 255)
PAL["scarf"] = (120, 50, 56, 255)     # dried-blood scarf

def base_frame(pose, weapon_draw=None, extra=None):
    img = new_img(S, S)
    d = ImageDraw.Draw(img)
    cx = S // 2
    # legs with offsets
    p = dict(pose)
    # scarf behind
    sx = cx + p.get("lean", 0)
    sy = 12 + p.get("bob", 0)
    d.rectangle([sx - 5, sy, sx - 2, sy + 8], fill=PAL["scarf"])
    # trailing scarf piece
    trail = p.get("scarf", 0)
    d.polygon([(sx - 5, sy + 1), (sx - 5 - abs(trail), sy + 4 + trail // 3), (sx - 4, sy + 6)], fill=(100, 42, 48, 255))
    anchors = draw_humanoid_body(d, cx, 4, 1.0, PAL, p)
    # Distinctive worn armour, scarf knot and pale glint; attached to pose anchors.
    hx, hy = anchors["head"]
    tx, ty = anchors["torso"]
    d.point((hx - 2, hy - 1), fill=(115, 129, 150, 255))
    d.point((hx + 2, hy - 1), fill=(80, 96, 119, 255))
    d.line([(tx - 3, ty - 3), (tx, ty - 1), (tx + 3, ty - 3)], fill=(118, 139, 160, 255))
    d.point((tx, ty - 1), fill=(182, 190, 179, 255))
    d.line([(tx - 2, ty + 1), (tx + 2, ty + 2)], fill=(116, 93, 79, 255))
    d.point((tx, ty + 3), fill=(199, 169, 103, 255))
    # weapon
    if weapon_draw:
        weapon_draw(d, anchors, p)
    if extra:
        extra(d, anchors, p)
    img = outline(img)
    img = shade_vertical(img, 1.12, 0.82)
    return img

# ---------- weapons drawn in hand ----------
def draw_sword(d, a, p):
    hx, hy = a["hand_r"]
    ang = p.get("wpn_ang", -0.6)
    ln = 13
    ex = hx + int(math.cos(ang) * ln)
    ey = hy + int(math.sin(ang) * ln)
    # blade
    steps = ln
    for i in range(steps):
        t = i / steps
        x = int(hx + (ex - hx) * t)
        y = int(hy + (ey - hy) * t)
        c = (200, 205, 220, 255) if i % 3 else (160, 166, 184, 255)
        d.point((x, y), fill=c)
        d.point((x, y + 1), fill=(130, 136, 154, 255))
    # guard
    gx = hx + int(math.cos(ang) * 2); gy = hy + int(math.sin(ang) * 2)
    d.rectangle([gx - 2, gy - 1, gx + 1, gy + 2], fill=(90, 76, 50, 255))

def draw_daggers(d, a, p):
    for hand, sign in (("hand_r", 1), ("hand_l", -1)):
        hx, hy = a[hand]
        ang = p.get("wpn_ang", -0.5) * sign
        for i in range(8):
            x = int(hx + math.cos(ang) * i * sign)
            y = int(hy + math.sin(ang) * i)
            d.point((x, y), fill=(190, 196, 214, 255))
            d.point((x, y + 1), fill=(140, 146, 164, 255))

def draw_scythe(d, a, p):
    hx, hy = a["hand_r"]
    ang = p.get("wpn_ang", -0.9)
    ln = 18
    for i in range(ln):
        t = i / ln
        x = hx + int(math.cos(ang) * ln * t)
        y = hy + int(math.sin(ang) * ln * t)
        d.point((x, y), fill=(96, 76, 56, 255))
        d.point((x + 1, y), fill=(74, 58, 42, 255))
    # curved blade at top
    bx = hx + int(math.cos(ang) * ln); by = hy + int(math.sin(ang) * ln)
    for i in range(9):
        a2 = ang + 1.4 + i * 0.12
        x = bx + int(math.cos(a2) * (9 - i * 0.5))
        y = by + int(math.sin(a2) * (9 - i * 0.5)) + i
        d.point((x, y), fill=(210, 214, 228, 255))
        d.point((x, y + 1), fill=(150, 156, 176, 255))

def draw_staff(d, a, p):
    hx, hy = a["hand_r"]
    ang = p.get("wpn_ang", -1.2)
    ln = 20
    for i in range(ln):
        x = hx + int(math.cos(ang) * i)
        y = hy + int(math.sin(ang) * i)
        d.point((x, y), fill=(70, 58, 84, 255))
    # orb
    ox = hx + int(math.cos(ang) * ln); oy = hy + int(math.sin(ang) * ln)
    d.ellipse([ox - 3, oy - 3, ox + 3, oy + 3], fill=(120, 200, 220, 255))
    d.point((ox - 1, oy - 1), fill=(210, 250, 255, 255))

WEAPONS_FN = {"broken_blade": draw_sword, "twin_daggers": draw_daggers,
              "reaper": draw_scythe, "abyssal_staff": draw_staff}

# ---------- animation frames ----------
def idle_frames():
    frames = []
    for i in range(4):
        bob = [0, 1, 0, -1][i]
        pose = {"bob": bob, "leg_l": 0, "leg_r": 0, "arm_l": 0, "arm_r": 0, "scarf": 0}
        frames.append(base_frame(pose))
    return frames

def run_frames():
    frames = []
    cycle = [(4, -3, -2, 3), (2, -1, -1, 0), (-3, 4, 2, -3), (-1, 2, 1, 0)]
    for i in range(4):
        ll, rr, al, ar = cycle[i]
        bob = 0 if i % 2 == 0 else -1
        pose = {"bob": bob, "leg_l": ll, "leg_r": rr, "arm_l": al, "arm_r": ar,
                "scarf": -3 if i % 2 == 0 else -5, "lean": 1}
        frames.append(base_frame(pose))
    return frames

def attack_frames():
    """3-hit combo, each 4 frames: windup / swing / follow / recover."""
    frames = []
    for combo in range(3):
        for f in range(4):
            if combo == 0:   # horizontal slash L->R
                ang = [-2.4, -1.4, -0.2, 0.4][f]
                lean = [0, -1, 1, 1][f]
                arm_r = [ -3, -1, 3, 4][f]
            elif combo == 1: # R->L
                ang = [0.6, -0.4, -1.6, -2.2][f]
                lean = [1, 1, -1, -1][f]
                arm_r = [4, 3, -1, -3][f]
            else:            # overhead
                ang = [-2.8, -2.0, -1.0, -0.4][f]
                lean = [0, -1, 2, 2][f]
                arm_r = [-4, -2, 4, 5][f]
            pose = {"bob": 0, "leg_l": 2 if f >= 2 else 0, "leg_r": -2 if f >= 2 else 0,
                    "arm_l": -1, "arm_r": arm_r, "wpn_ang": ang, "lean": lean, "scarf": -4}
            frames.append(base_frame(pose))
    return frames

def dodge_frames():
    frames = []
    for f in range(4):
        crouch = [0, 3, 4, 1][f]
        lean = [0, 3, 5, 2][f]
        pose = {"bob": 0, "crouch": crouch, "lean": lean, "leg_l": 3, "leg_r": -3,
                "arm_l": 2, "arm_r": -2, "scarf": -7, "wpn_ang": 0.5}
        frames.append(base_frame(pose))
    return frames

def hurt_frames():
    frames = []
    for f in range(2):
        pose = {"bob": 1, "lean": -2 - f, "leg_l": -2, "leg_r": 2,
                "arm_l": -3, "arm_r": -3, "scarf": 3, "wpn_ang": -2.6}
        frames.append(base_frame(pose))
    return frames

def death_frames():
    frames = []
    for f in range(5):
        # fall over: increasing crouch + rotate feel
        img = new_img(S, S)
        d = ImageDraw.Draw(img)
        cx = S // 2
        fall = f / 4.0
        # draw body progressively collapsed: y down, wider
        top = 4 + int(fall * 14)
        lean = int(fall * 8)
        pose = {"bob": int(fall * 8), "crouch": int(fall * 10), "lean": lean,
                "leg_l": 4, "leg_r": -4, "arm_l": -4 - f, "arm_r": -4 - f, "scarf": -2}
        # lying down: shift drawing horizontally as if fallen
        if f >= 3:
            # draw rotated-ish by drawing horizontal body
            d.rectangle([cx - 12 + f, top + 6, cx + 4, top + 12], fill=PAL["cloth"])
            d.rectangle([cx + 4, top + 6, cx + 9, top + 11], fill=PAL["skin"])
            d.rectangle([cx - 14 + f, top + 8, cx - 10, top + 12], fill=PAL["scarf"])
            d.rectangle([cx - 6, top + 12, cx - 2, top + 15], fill=PAL["boots"])
            d.rectangle([cx + 1, top + 12, cx + 5, top + 15], fill=PAL["boots"])
        else:
            anchors = draw_humanoid_body(d, cx, top, 1.0, PAL, pose)
            # Equipped weapon is drawn separately in game.
        img = outline(img)
        img = shade_vertical(img, 1.1, 0.8)
        # fade out last frames via alpha
        if f == 4:
            a = np.array(img)
            a[:, :, 3] = (a[:, :, 3] * 0.55).astype(np.uint8)
            img = Image.fromarray(a)
        frames.append(img)
    return frames

def cast_frames():
    frames = []
    for f in range(4):
        arm_r = [-2, -4, 2, 5][f]
        pose = {"bob": 0, "leg_l": 1, "leg_r": -1, "arm_l": -2, "arm_r": arm_r,
                "wpn_ang": -1.5 - (0.5 if f >= 2 else 0), "lean": 1, "scarf": -5}
        frames.append(base_frame(pose))
    return frames

def main():
    save_strip(idle_frames(), "sprites/player/idle.png")
    save_strip(run_frames(), "sprites/player/run.png")
    save_strip(attack_frames(), "sprites/player/attack.png")   # 12 frames
    save_strip(dodge_frames(), "sprites/player/dodge.png")     # 4
    save_strip(hurt_frames(), "sprites/player/hurt.png")       # 2
    save_strip(death_frames(), "sprites/player/death.png")     # 5
    save_strip(cast_frames(), "sprites/player/cast.png")       # 4
    # Weapon overlays are authored separately in gen_weapon_art.py.
    print("player sprites OK")

if __name__ == "__main__":
    main()
