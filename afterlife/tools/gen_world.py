"""Generate tiles, VFX sprites, and UI icons."""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(__file__))
from pixelart import *

random.seed(42)

# ============ TILES 16x16 ============
TS = 16

def floor_tile(base, speck, moss=None):
    img = new_img(TS, TS, base + (255,))
    d = ImageDraw.Draw(img)
    # noise speckles
    for _ in range(14):
        x, y = random.randrange(TS), random.randrange(TS)
        c = speck + (255,)
        d.point((x, y), fill=c)
    # cracks
    if random.random() < 0.6:
        x0, y0 = random.randrange(TS), random.randrange(TS)
        d.line([(x0, y0), (x0 + random.randint(-4, 4), y0 + random.randint(-4, 4))],
               fill=(base[0] // 2, base[1] // 2, base[2] // 2, 255))
    if moss:
        for _ in range(5):
            x, y = random.randrange(TS), random.randrange(TS)
            d.ellipse([x - 1, y - 1, x + 1, y + 1], fill=moss + (200,))
    return img

def wall_tile(base, top_color, brick=True):
    img = new_img(TS, TS, base + (255,))
    d = ImageDraw.Draw(img)
    # top highlight
    d.rectangle([0, 0, TS - 1, 2], fill=top_color + (255,))
    # brick pattern
    if brick:
        d.line([(0, 6), (TS - 1, 6)], fill=(base[0] // 2, base[1] // 2, base[2] // 2, 255))
        d.line([(7, 6), (7, TS - 1)], fill=(base[0] // 2, base[1] // 2, base[2] // 2, 255))
        d.line([(0, 11), (TS - 1, 11)], fill=(base[0] // 2, base[1] // 2, base[2] // 2, 255))
        d.line([(3, 0), (3, 6)], fill=(base[0] // 2, base[1] // 2, base[2] // 2, 255))
        d.line([(11, 6), (11, 11)], fill=(base[0] // 2, base[1] // 2, base[2] // 2, 255))
    for _ in range(6):
        x, y = random.randrange(TS), random.randrange(TS)
        d.point((x, y), fill=(max(0, base[0] - 18), max(0, base[1] - 18), max(0, base[2] - 18), 255))
    return img

def deco_torch():
    img = new_img(TS, TS)
    d = ImageDraw.Draw(img)
    # bracket
    d.rectangle([6, 8, 9, 14], fill=(70, 60, 50, 255))
    d.rectangle([5, 14, 10, 15], fill=(50, 44, 38, 255))
    # flame
    d.ellipse([5, 2, 10, 9], fill=(255, 160, 50, 255))
    d.ellipse([6, 4, 9, 8], fill=(255, 220, 100, 255))
    d.point((7, 3), fill=(255, 250, 200, 255))
    return add_glow(img, (255, 170, 60, 255), 4, 0.5)

def deco_candle():
    img = new_img(TS, TS)
    d = ImageDraw.Draw(img)
    d.rectangle([7, 9, 8, 14], fill=(230, 220, 190, 255))
    d.rectangle([6, 14, 9, 15], fill=(200, 190, 160, 255))
    d.ellipse([6, 5, 9, 9], fill=(255, 200, 90, 255))
    d.point((7, 6), fill=(255, 245, 190, 255))
    return add_glow(img, (255, 210, 110, 255), 3, 0.4)

def deco_bones():
    img = new_img(TS, TS)
    d = ImageDraw.Draw(img)
    # skull-ish
    d.ellipse([3, 5, 10, 12], fill=(210, 204, 186, 255))
    d.rectangle([5, 11, 8, 13], fill=(210, 204, 186, 255))
    d.point((5, 8), fill=(30, 26, 34, 255))
    d.point((8, 8), fill=(30, 26, 34, 255))
    # bone
    d.line([(11, 13), (15, 10)], fill=(196, 190, 172, 255), width=2)
    return img

def deco_pillar():
    img = new_img(TS, TS)
    d = ImageDraw.Draw(img)
    d.rectangle([4, 0, 11, 15], fill=(110, 106, 120, 255))
    d.rectangle([4, 0, 5, 15], fill=(134, 130, 146, 255))
    d.rectangle([10, 0, 11, 15], fill=(86, 82, 96, 255))
    d.rectangle([3, 0, 12, 1], fill=(140, 136, 152, 255))
    d.rectangle([3, 14, 12, 15], fill=(90, 86, 100, 255))
    # cracks
    d.line([(7, 2), (8, 7), (6, 12)], fill=(70, 66, 80, 255))
    return img

def deco_statue():
    img = new_img(TS, TS)
    d = ImageDraw.Draw(img)
    # base
    d.rectangle([3, 13, 12, 15], fill=(120, 116, 128, 255))
    # figure
    d.rectangle([6, 4, 9, 13], fill=(140, 136, 148, 255))
    d.ellipse([5, 1, 10, 7], fill=(150, 146, 158, 255))
    d.point((7, 4), fill=(90, 86, 98, 255))
    d.point((9, 4), fill=(90, 86, 98, 255))
    # broken arm
    d.rectangle([4, 6, 5, 9], fill=(140, 136, 148, 255))
    return img

def deco_altar():
    img = new_img(TS, TS)
    d = ImageDraw.Draw(img)
    d.rectangle([2, 8, 13, 14], fill=(90, 70, 80, 255))
    d.rectangle([2, 8, 13, 9], fill=(120, 90, 100, 255))
    # skull on top
    d.ellipse([5, 3, 10, 9], fill=(220, 214, 196, 255))
    d.point((6, 6), fill=(160, 40, 50, 255))
    d.point((9, 6), fill=(160, 40, 50, 255))
    # blood drip
    d.rectangle([7, 9, 8, 12], fill=(140, 30, 40, 220))
    return add_glow(img, (200, 60, 80, 255), 3, 0.35)

def deco_chest(closed=True):
    img = new_img(TS, TS)
    d = ImageDraw.Draw(img)
    wood = (110, 76, 44, 255)
    dark = (76, 52, 30, 255)
    gold = (212, 178, 90, 255)
    d.rectangle([2, 5, 13, 14], fill=wood)
    d.rectangle([2, 5, 13, 8], fill=(130, 92, 54, 255) if closed else (30, 24, 34, 255))
    d.rectangle([2, 8, 13, 9], fill=dark)
    d.rectangle([7, 7, 8, 10], fill=gold)
    if not closed:
        d.rectangle([3, 3, 12, 5], fill=(160, 120, 60, 255))  # open lid
        d.rectangle([4, 9, 11, 13], fill=(255, 230, 140, 255))  # glow inside
    return img

def portal_tile():
    img = new_img(TS, TS)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, TS - 1, TS - 1], fill=(30, 24, 48, 255))
    for r in range(7, 0, -1):
        c = int(80 + r * 20)
        d.ellipse([8 - r, 8 - r, 8 + r, 8 + r], outline=(c // 2, c // 3, c, 255))
    d.point((8, 8), fill=(230, 220, 255, 255))
    return img

def gen_tiles():
    themes = {
        "catacombs": {"floor": ((66, 60, 74), (84, 78, 92), (58, 68, 50)), "wall": ((48, 44, 56), (76, 70, 86))},
        "temple":    {"floor": ((72, 74, 76), (94, 96, 98), (60, 78, 70)), "wall": ((52, 56, 58), (86, 92, 94))},
        "abyss":     {"floor": ((48, 42, 66), (66, 58, 88), (66, 46, 90)), "wall": ((36, 30, 52), (60, 52, 82))},
        "citadel":   {"floor": ((70, 62, 68), (90, 80, 88), (76, 60, 66)), "wall": ((50, 44, 52), (82, 72, 80))},
        "void":      {"floor": ((58, 56, 68), (80, 78, 94), (70, 60, 90)), "wall": ((40, 38, 52), (70, 66, 84))},
    }
    for theme, cols in themes.items():
        fbase, fspeck, moss = cols["floor"]
        wbase, wtop = cols["wall"]
        for v in range(3):
            save(floor_tile(fbase, fspeck, moss if v == 0 else None), f"tiles/{theme}_floor{v}.png")
        save(wall_tile(wbase, wtop), f"tiles/{theme}_wall.png")
        save(wall_tile((wbase[0] + 8, wbase[1] + 8, wbase[2] + 8), wtop, brick=False), f"tiles/{theme}_wall_top.png")
    # universal decorations
    save(deco_torch(), "tiles/torch.png")
    save(deco_candle(), "tiles/candle.png")
    save(deco_bones(), "tiles/bones.png")
    save(deco_pillar(), "tiles/pillar.png")
    save(deco_statue(), "tiles/statue.png")
    save(deco_altar(), "tiles/altar.png")
    save(deco_chest(True), "tiles/chest_closed.png")
    save(deco_chest(False), "tiles/chest_open.png")
    save(portal_tile(), "tiles/portal.png")
    print("tiles OK")

# ============ VFX ============
def gen_vfx():
    # slash arc (32x32)
    img = new_img(48, 48)
    d = ImageDraw.Draw(img)
    for r in range(18, 10, -2):
        alpha = 220 - (18 - r) * 20
        d.arc([24 - r, 24 - r, 24 + r, 24 + r], start=-60, end=60,
              fill=(230, 240, 255, max(60, alpha)), width=3)
    save(img, "vfx/slash.png")
    # heavy slash
    img = new_img(64, 64)
    d = ImageDraw.Draw(img)
    for r in range(30, 14, -3):
        d.arc([32 - r, 32 - r, 32 + r, 32 + r], start=-80, end=80,
              fill=(255, 220, 160, 200), width=4)
    save(img, "vfx/slash_heavy.png")
    # hit spark
    for i in range(4):
        img = new_img(24, 24)
        d = ImageDraw.Draw(img)
        n = 6 + i * 2
        for k in range(n):
            a = k * math.tau / n
            ln = 6 + i * 3
            d.line([(12, 12), (12 + int(math.cos(a) * ln), 12 + int(math.sin(a) * ln))],
                   fill=(255, 240, 200, 240 - i * 40), width=2 if i < 2 else 1)
        save(img, f"vfx/spark{i}.png")
    # soul orb projectile
    img = new_img(16, 16)
    d = ImageDraw.Draw(img)
    d.ellipse([3, 3, 12, 12], fill=(120, 200, 255, 220))
    d.ellipse([5, 5, 10, 10], fill=(220, 245, 255, 255))
    img = add_glow(img, (120, 200, 255, 255), 3, 0.6)
    save(img, "vfx/soul_bolt.png")
    # enemy projectile (dark red)
    img = new_img(16, 16)
    d = ImageDraw.Draw(img)
    d.ellipse([3, 3, 12, 12], fill=(220, 90, 90, 220))
    d.ellipse([5, 5, 10, 10], fill=(255, 200, 200, 255))
    img = add_glow(img, (255, 90, 90, 255), 3, 0.6)
    save(img, "vfx/dark_bolt.png")
    # abyss wave
    img = new_img(64, 32)
    d = ImageDraw.Draw(img)
    for x in range(64):
        h = int(8 + math.sin(x * 0.4) * 6)
        d.line([(x, 16 - h), (x, 16 + h)], fill=(150, 100, 255, 160 + int(60 * math.sin(x * 0.3))))
    save(img, "vfx/abyss_wave.png")
    # telegraph circle (ring)
    img = new_img(128, 128)
    d = ImageDraw.Draw(img)
    d.ellipse([2, 2, 125, 125], outline=(255, 80, 80, 200), width=3)
    d.ellipse([8, 8, 119, 119], outline=(255, 80, 80, 90), width=2)
    save(img, "vfx/telegraph_ring.png")
    # dash afterimage puff
    for i in range(3):
        img = new_img(32, 32)
        d = ImageDraw.Draw(img)
        a = 180 - i * 50
        d.ellipse([6 - i, 10, 26 + i, 26], fill=(90, 120, 160, a))
        save(img, f"vfx/puff{i}.png")
    # heal sparkle
    img = new_img(24, 24)
    d = ImageDraw.Draw(img)
    for k in range(5):
        a = k * 1.256
        x = 12 + int(math.cos(a) * 7); y = 12 + int(math.sin(a) * 7)
        d.point((x, y), fill=(140, 255, 170, 255))
    d.ellipse([10, 10, 13, 13], fill=(200, 255, 220, 255))
    save(img, "vfx/heal.png")
    # soul shard pickup (meta currency)
    img = new_img(16, 16)
    d = ImageDraw.Draw(img)
    d.polygon([(8, 1), (14, 8), (8, 15), (2, 8)], fill=(140, 220, 255, 255))
    d.polygon([(8, 4), (11, 8), (8, 12), (5, 8)], fill=(220, 250, 255, 255))
    img = add_glow(img, (140, 220, 255, 255), 3, 0.5)
    save(img, "vfx/shard.png")
    # echo spawn ring
    img = new_img(96, 96)
    d = ImageDraw.Draw(img)
    for r, a in ((44, 120), (40, 200), (36, 255)):
        d.ellipse([48 - r, 48 - r, 48 + r, 48 + r], outline=(160, 220, 255, a), width=2)
    save(img, "vfx/echo_ring.png")
    # blood splat
    img = new_img(32, 32)
    d = ImageDraw.Draw(img)
    random.seed(7)
    for _ in range(12):
        x, y = random.randint(8, 24), random.randint(8, 24)
        r = random.randint(1, 4)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(150, 30, 40, 230))
    save(img, "vfx/blood.png")
    # frost
    img = new_img(24, 24)
    d = ImageDraw.Draw(img)
    for k in range(6):
        a = k * 1.047
        d.line([(12, 12), (12 + int(math.cos(a) * 9), 12 + int(math.sin(a) * 9))],
               fill=(180, 230, 255, 240), width=2)
    save(img, "vfx/frost.png")
    print("vfx OK")

# ============ UI ICONS 16x16 ============
def icon_base(fn, size=18):
    img = new_img(size, size)
    d = ImageDraw.Draw(img)
    fn(d, size)
    img = outline(img, (16, 14, 22, 255))
    return img

def gen_icons():
    def heart(d, s):
        d.ellipse([3, 4, 9, 10], fill=(200, 60, 70, 255))
        d.ellipse([8, 4, 14, 10], fill=(200, 60, 70, 255))
        d.polygon([(3, 8), (14, 8), (8, 15)], fill=(200, 60, 70, 255))
        d.point((5, 6), fill=(240, 130, 140, 255))
    def stamina(d, s):
        d.polygon([(8, 1), (4, 10), (8, 9), (5, 17), (13, 7), (9, 8), (13, 1)], fill=(230, 200, 90, 255))
    def soul(d, s):
        d.ellipse([4, 4, 13, 13], fill=(120, 200, 255, 255))
        d.ellipse([6, 6, 11, 11], fill=(230, 250, 255, 255))
    def echo(d, s):
        d.ellipse([3, 3, 12, 12], outline=(160, 220, 255, 255), width=2)
        d.ellipse([6, 6, 15, 15], outline=(160, 220, 255, 160), width=2)
    def dash(d, s):
        for k in range(3):
            d.polygon([(2 + k * 4, 4), (7 + k * 4, 9), (2 + k * 4, 14)], fill=(140, 180, 255, 255 - k * 60))
    def blood(d, s):
        d.polygon([(9, 2), (13, 9), (9, 16), (5, 9)], fill=(210, 50, 60, 255))
        d.point((9, 6), fill=(255, 150, 160, 255))
    def wave(d, s):
        for x in range(2, 16):
            y = 9 + int(math.sin(x * 0.9) * 4)
            d.point((x, y), fill=(160, 110, 255, 255))
            d.point((x, y + 1), fill=(120, 80, 220, 255))
    def drain(d, s):
        d.ellipse([3, 3, 14, 14], outline=(120, 255, 150, 255), width=2)
        d.polygon([(9, 5), (12, 10), (9, 9), (6, 10)], fill=(120, 255, 150, 255))
    def phantom(d, s):
        d.polygon([(4, 15), (9, 2), (14, 15)], fill=(200, 210, 255, 200))
        d.polygon([(6, 15), (9, 6), (12, 15)], fill=(240, 245, 255, 255))
    def blade(d, s):
        d.line([(3, 15), (14, 3)], fill=(220, 226, 240, 255), width=3)
        d.line([(13, 4), (15, 2)], fill=(255, 255, 255, 255), width=2)
        d.rectangle([3, 13, 7, 17], fill=(120, 90, 50, 255))
    def skull(d, s):
        d.ellipse([3, 2, 14, 12], fill=(225, 220, 205, 255))
        d.rectangle([5, 11, 12, 15], fill=(225, 220, 205, 255))
        d.ellipse([5, 5, 8, 9], fill=(30, 26, 34, 255))
        d.ellipse([9, 5, 12, 9], fill=(30, 26, 34, 255))
        d.point((8, 10), fill=(30, 26, 34, 255))
    def shield(d, s):
        d.polygon([(9, 1), (16, 4), (15, 11), (9, 17), (3, 11), (2, 4)], fill=(110, 140, 200, 255))
        d.polygon([(9, 4), (13, 6), (12, 10), (9, 13), (6, 10), (5, 6)], fill=(150, 180, 230, 255))
    def eye(d, s):
        d.ellipse([2, 5, 16, 13], outline=(230, 220, 180, 255), width=2)
        d.ellipse([7, 6, 11, 12], fill=(100, 180, 220, 255))
        d.point((8, 8), fill=(20, 20, 30, 255))
    def speed(d, s):
        for k in range(3):
            d.line([(2, 5 + k * 4), (15, 5 + k * 4)], fill=(140, 220, 200, 255 - k * 50), width=2)
    def wind(d, s):
        d.arc([2, 3, 14, 12], start=180, end=360, fill=(170, 230, 255, 255), width=2)
        d.line([(4, 9), (14, 9)], fill=(170, 230, 255, 255), width=2)
        d.point((15, 9), fill=(255, 255, 255, 255))
    def reach(d, s):
        d.line([(2, 15), (16, 3)], fill=(200, 190, 160, 255), width=2)
        d.ellipse([12, 1, 17, 6], outline=(255, 230, 150, 255), width=2)
    def bone(d, s):
        d.line([(4, 14), (14, 4)], fill=(220, 214, 196, 255), width=3)
        d.ellipse([2, 12, 6, 16], fill=(220, 214, 196, 255))
        d.ellipse([12, 2, 16, 6], fill=(220, 214, 196, 255))
    def shard(d, s):
        d.polygon([(9, 1), (16, 9), (9, 17), (2, 9)], fill=(140, 220, 255, 255))
        d.polygon([(9, 5), (13, 9), (9, 13), (5, 9)], fill=(225, 250, 255, 255))
    def lock(d, s):
        d.rectangle([4, 8, 14, 16], fill=(150, 150, 160, 255))
        d.arc([5, 2, 13, 11], start=180, end=360, fill=(150, 150, 160, 255), width=3)
        d.point((9, 11), fill=(60, 60, 70, 255))
    def curse(d, s):
        d.polygon([(9, 1), (12, 7), (18, 8), (13, 12), (15, 18), (9, 14), (3, 18), (5, 12), (0, 8), (6, 7)],
                  fill=(180, 80, 220, 255))
    def boss_icon(d, s):
        d.polygon([(9, 1), (17, 6), (15, 16), (3, 16), (1, 6)], fill=(220, 80, 80, 255))
        d.ellipse([5, 7, 8, 11], fill=(40, 20, 30, 255))
        d.ellipse([10, 7, 13, 11], fill=(40, 20, 30, 255))
    def gear(d, s):
        d.ellipse([4, 4, 14, 14], outline=(180, 180, 190, 255), width=3)
        for k in range(6):
            a = k * 1.047
            x = 9 + int(math.cos(a) * 7); y = 9 + int(math.sin(a) * 7)
            d.rectangle([x - 1, y - 1, x + 1, y + 1], fill=(180, 180, 190, 255))
        d.point((9, 9), fill=(120, 120, 130, 255))
    def scythe(d, s):
        d.line([(4, 16), (12, 3)], fill=(110, 84, 60, 255), width=3)
        d.arc([5, 1, 17, 11], start=120, end=300, fill=(210, 216, 230, 255), width=3)
    def daggers(d, s):
        d.line([(3, 15), (9, 4)], fill=(210, 216, 230, 255), width=2)
        d.line([(15, 15), (9, 4)], fill=(210, 216, 230, 255), width=2)
        d.rectangle([7, 13, 11, 16], fill=(110, 84, 60, 255))
    def staff(d, s):
        d.line([(9, 3), (9, 17)], fill=(90, 70, 110, 255), width=3)
        d.ellipse([5, 1, 13, 8], fill=(120, 210, 230, 255))
        d.point((8, 3), fill=(240, 255, 255, 255))

    icons = {
        "heart": heart, "stamina": stamina, "soul": soul, "echo": echo, "dash": dash,
        "blood": blood, "wave": wave, "drain": drain, "phantom": phantom, "blade": blade,
        "skull": skull, "shield": shield, "eye": eye, "speed": speed, "wind": wind,
        "reach": reach, "bone": bone, "shard": shard, "lock": lock, "curse": curse,
        "boss": boss_icon, "gear": gear, "scythe": scythe, "daggers": daggers, "staff": staff,
    }
    for name, fn in icons.items():
        save(icon_base(fn), f"ui/icon_{name}.png")
    print("icons OK")

# ============ HUD FRAMES ============
def gen_hud():
    # health bar frame (decorative ends) — drawn as 9-slice-ish
    img = new_img(64, 14)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, 63, 13], fill=(24, 20, 30, 230))
    d.rectangle([0, 0, 63, 0], fill=(90, 80, 100, 255))
    d.rectangle([0, 13, 63, 13], fill=(12, 10, 16, 255))
    d.rectangle([0, 0, 0, 13], fill=(70, 62, 82, 255))
    d.rectangle([63, 0, 63, 13], fill=(70, 62, 82, 255))
    # corner studs
    for cx, cy in ((2, 2), (60, 2), (2, 10), (60, 10)):
        d.point((cx, cy), fill=(140, 130, 150, 255))
    save(img, "ui/bar_frame.png")
    # panel background for menus
    img = new_img(96, 96)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, 95, 95], fill=(20, 16, 28, 245))
    d.rectangle([0, 0, 95, 1], fill=(110, 96, 130, 255))
    d.rectangle([0, 95, 95, 95], fill=(8, 6, 12, 255))
    d.rectangle([0, 0, 0, 95], fill=(90, 78, 110, 255))
    d.rectangle([95, 0, 95, 95], fill=(90, 78, 110, 255))
    # ornamental corners
    for (ox, oy, sx, sy) in ((4, 4, 1, 1), (91, 4, -1, 1), (4, 91, 1, -1), (91, 91, -1, -1)):
        d.line([(ox, oy), (ox + 8 * sx, oy)], fill=(150, 130, 170, 255))
        d.line([(ox, oy), (ox, oy + 8 * sy)], fill=(150, 130, 170, 255))
        d.point((ox + 2 * sx, oy + 2 * sy), fill=(180, 160, 200, 255))
    save(img, "ui/panel.png")
    # skull divider
    img = new_img(48, 16)
    d = ImageDraw.Draw(img)
    d.line([(0, 8), (16, 8)], fill=(110, 100, 120, 255))
    d.line([(32, 8), (48, 8)], fill=(110, 100, 120, 255))
    d.ellipse([19, 2, 29, 12], fill=(210, 204, 188, 255))
    d.point((22, 7), fill=(30, 26, 34, 255))
    d.point((26, 7), fill=(30, 26, 34, 255))
    d.rectangle([21, 11, 27, 13], fill=(210, 204, 188, 255))
    save(img, "ui/divider.png")
    print("hud OK")

# ============ BACKGROUNDS ============
def gen_backgrounds():
    # main menu background: dark fantasy cemetery silhouette
    W, H = 640, 360
    img = new_img(W, H)
    d = ImageDraw.Draw(img)
    # gradient sky
    for y in range(H):
        t = y / H
        r = int(14 + t * 18); g = int(10 + t * 14); b = int(24 + t * 26)
        d.line([(0, y), (W, y)], fill=(r, g, b, 255))
    # moon
    d.ellipse([440, 40, 500, 100], fill=(220, 216, 230, 255))
    d.ellipse([455, 35, 510, 95], fill=(24, 18, 36, 255))  # crescent
    # distant towers silhouette
    random.seed(3)
    for tx, tw, th in [(60, 40, 150), (130, 26, 110), (300, 50, 180), (390, 30, 130), (540, 44, 160), (600, 30, 120)]:
        base_y = 300
        d.rectangle([tx, base_y - th, tx + tw, base_y], fill=(16, 12, 26, 255))
        # battlements
        for bx in range(tx, tx + tw, 8):
            d.rectangle([bx, base_y - th - 6, bx + 4, base_y - th], fill=(16, 12, 26, 255))
        # window glow
        for _ in range(3):
            wx = tx + random.randint(3, tw - 6); wy = base_y - th + random.randint(10, th - 15)
            d.rectangle([wx, wy, wx + 2, wy + 4], fill=(200, 160, 80, 220))
    # ground
    d.rectangle([0, 300, W, H], fill=(22, 17, 30, 255))
    # graves
    random.seed(11)
    for _ in range(18):
        gx = random.randint(10, W - 20); gy = random.randint(305, 345)
        gw = random.randint(6, 12); gh = random.randint(8, 16)
        d.rectangle([gx, gy - gh, gx + gw, gy], fill=(34, 28, 46, 255))
        d.rectangle([gx - 1, gy, gx + gw + 1, gy + 2], fill=(28, 23, 38, 255))
        if random.random() < 0.4:
            d.line([(gx + gw // 2, gy - gh + 2), (gx + gw // 2, gy - 3)], fill=(44, 38, 58, 255))
            d.line([(gx + 2, gy - gh + 5), (gx + gw - 2, gy - gh + 5)], fill=(44, 38, 58, 255))
    # fog band
    fog = new_img(W, H)
    fd = ImageDraw.Draw(fog)
    for i in range(40):
        y = 290 + i
        alpha = int(60 * math.sin(i / 40.0 * math.pi))
        fd.line([(0, y), (W, y)], fill=(90, 84, 120, alpha))
    img = Image.alpha_composite(img, fog)
    # faint figure standing (the hero silhouette)
    d = ImageDraw.Draw(img)
    fx, fy = 320, 310
    d.rectangle([fx - 3, fy - 18, fx + 3, fy], fill=(10, 8, 16, 255))
    d.ellipse([fx - 4, fy - 26, fx + 4, fy - 17], fill=(10, 8, 16, 255))
    d.line([(fx + 4, fy - 14), (fx + 12, fy - 4)], fill=(10, 8, 16, 255), width=2)
    # ghostly echoes behind him (translucent blue figures)
    for i, (gx, gy) in enumerate([(280, 315), (360, 318), (250, 325), (395, 322), (320, 332)]):
        a = 70 - i * 8
        gimg = new_img(20, 30)
        gd = ImageDraw.Draw(gimg)
        gd.rectangle([7, 12, 13, 28], fill=(140, 190, 255, a))
        gd.ellipse([6, 4, 14, 13], fill=(160, 200, 255, a))
        img = blend(img, gimg, gx - 10, gy - 26)
    img = scale_nearest(img, 2)
    save(img, "ui/bg_menu.png")
    # death screen vignette
    img = new_img(W, H)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W, H], fill=(8, 4, 8, 255))
    for i in range(80):
        t = i / 80.0
        r = int(30 * (1 - t))
        d.rectangle([i, i, W - 1 - i, H - 1 - i], outline=(r, 4, 6, 255))
    save(img, "ui/bg_death.png")
    print("backgrounds OK")

if __name__ == "__main__":
    gen_tiles()
    gen_vfx()
    gen_icons()
    gen_hud()
    gen_backgrounds()
