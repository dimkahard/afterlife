"""Shared pixel-art drawing library for AFTERLIFE asset generation."""
from PIL import Image, ImageDraw, ImageFilter
import numpy as np
import os

OUT_ROOT = os.path.join(os.path.dirname(__file__), "..", "assets")

def new_img(w, h, color=(0, 0, 0, 0)):
    return Image.new("RGBA", (w, h), color)

def save(img, rel_path):
    path = os.path.join(OUT_ROOT, rel_path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    return path

def outline(img, color=(10, 8, 14, 255)):
    """Add 1px outline around non-transparent pixels."""
    a = np.array(img)
    alpha = a[:, :, 3] > 8
    # neighbors of transparent that touch opaque
    pad = np.zeros((a.shape[0] + 2, a.shape[1] + 2), dtype=bool)
    pad[1:-1, 1:-1] = alpha
    edge = np.zeros_like(alpha)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx == 0 and dy == 0:
                continue
            shifted = np.roll(np.roll(pad, dy + 1, axis=0), dx + 1, axis=1)[1:-1, 1:-1]
            edge |= shifted & ~alpha
    a[edge] = color
    return Image.fromarray(a)

def shade_vertical(img, top_light=1.25, bottom_dark=0.65):
    """Simple vertical lighting on opaque pixels."""
    a = np.array(img).astype(np.float32)
    h = img.height
    if h <= 1:
        return img
    ramp = np.linspace(top_light, bottom_dark, h)[:, None, None]
    rgb = a[:, :, :3] * ramp
    a[:, :, :3] = np.clip(rgb, 0, 255)
    return Image.fromarray(a.astype(np.uint8))

def recolor(img, color):
    a = np.array(img)
    mask = a[:, :, 3] > 0
    a[mask, 0] = color[0]
    a[mask, 1] = color[1]
    a[mask, 2] = color[2]
    return Image.fromarray(a)

def tint(img, color, amount=0.5):
    a = np.array(img).astype(np.float32)
    mask = a[:, :, 3] > 0
    for c in range(3):
        a[:, :, c][mask] = a[:, :, c][mask] * (1 - amount) + color[c] * amount
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))

def mirror_h(img):
    return img.transpose(Image.FLIP_LEFT_RIGHT)

# ---------- primitive draws ----------
def px_rect(d, x, y, w, h, color):
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=color)

def px_ellipse(d, x, y, w, h, color):
    d.ellipse([x, y, x + w - 1, y + h - 1], fill=color)

def px_line(d, p0, p1, color, width=1):
    d.line([p0, p1], fill=color, width=width)

def blend(dst, src, x, y):
    """Alpha-composite src onto dst at (x, y)."""
    layer = Image.new("RGBA", dst.size, (0, 0, 0, 0))
    layer.paste(src, (x, y), src)
    return Image.alpha_composite(dst, layer)

def scale_nearest(img, factor):
    return img.resize((img.width * factor, img.height * factor), Image.NEAREST)

def add_glow(img, color=(140, 180, 255, 255), radius=3, strength=0.6):
    """Soft glow around opaque pixels."""
    a = np.array(img)
    alpha = Image.fromarray(np.where(a[:, :, 3] > 10, 255, 0).astype(np.uint8))
    blurred = alpha.filter(ImageFilter.GaussianBlur(radius))
    b = np.array(blurred).astype(np.float32) * strength
    glow = np.zeros_like(a, dtype=np.float32)
    glow[:, :, 0] = color[0]
    glow[:, :, 1] = color[1]
    glow[:, :, 2] = color[2]
    glow[:, :, 3] = b
    base = a.astype(np.float32)
    out_a = np.clip(base[:, :, 3] + glow[:, :, 3] * (1 - base[:, :, 3] / 255.0), 0, 255)
    out_rgb = np.where(
        (base[:, :, 3:4] > 10),
        base[:, :, :3],
        glow[:, :, :3],
    )
    # where base is transparent, use glow; where opaque, keep base but blend glow behind edges
    edge_mask = (base[:, :, 3] <= 10) & (glow[:, :, 3] > 5)
    out = np.zeros_like(base)
    out[:, :, :3] = base[:, :, :3]
    out[:, :, 3] = base[:, :, 3]
    out[edge_mask] = np.stack([glow[edge_mask, 0], glow[edge_mask, 1], glow[edge_mask, 2], glow[edge_mask, 3]], axis=-1)
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8))

def make_strip(frames):
    """Horizontal strip from list of RGBA frames of equal size."""
    w = sum(f.width for f in frames)
    h = max(f.height for f in frames)
    strip = new_img(w, h)
    x = 0
    for f in frames:
        strip.paste(f, (x, 0), f)
        x += f.width
    return strip

def save_strip(frames, rel_path):
    return save(make_strip(frames), rel_path)

# ---------- humanoid builder ----------
# Palettes: dict of role -> RGBA
DEFAULT_PAL = {
    "skin": (196, 168, 140, 255),
    "cloth": (60, 58, 78, 255),
    "cloth2": (44, 42, 60, 255),
    "metal": (128, 132, 148, 255),
    "metal_dark": (84, 88, 104, 255),
    "leather": (96, 70, 48, 255),
    "accent": (150, 60, 60, 255),
    "hair": (40, 34, 44, 255),
    "boots": (50, 44, 40, 255),
}

def draw_humanoid_body(d, cx, top, scale, pal, pose):
    """
    Draw a small humanoid. scale=1 -> ~20px tall.
    pose dict: leg_l, leg_r (offset px), arm_l, arm_r (angle offsets), bob (y offset),
               lean (x offset), crouch (px)
    Returns nothing; draws into ImageDraw d (pixel coords).
    """
    s = scale
    bob = pose.get("bob", 0)
    lean = pose.get("lean", 0)
    crouch = pose.get("crouch", 0)
    y0 = top + bob + crouch

    # dimensions in px
    head_w = max(4, int(7 * s)); head_h = max(4, int(6 * s))
    torso_w = max(6, int(9 * s)); torso_h = max(7, int(9 * s))
    leg_w = max(2, int(3 * s))
    leg_h = max(5, int(6 * s))
    arm_w = max(2, int(3 * s))
    arm_h = max(5, int(7 * s))

    hx = cx - head_w // 2 + lean
    hy = y0
    # legs (behind torso)
    leg_l_off = pose.get("leg_l", 0); leg_r_off = pose.get("leg_r", 0)
    leg_top = y0 + head_h + torso_h - 2
    px_rect(d, cx - torso_w // 2 + 1 + lean, leg_top + abs(leg_l_off) // 2, leg_w, leg_h, pal["boots"])
    px_rect(d, cx + torso_w // 2 - leg_w - 1 + lean, leg_top + abs(leg_r_off) // 2, leg_w, leg_h, pal["boots"])
    # legs skin/upper
    px_rect(d, cx - torso_w // 2 + 1 + lean, leg_top, leg_w, max(2, leg_h // 2), pal["cloth2"])
    px_rect(d, cx + torso_w // 2 - leg_w - 1 + lean, leg_top, leg_w, max(2, leg_h // 2), pal["cloth2"])
    # torso
    px_rect(d, cx - torso_w // 2 + lean, y0 + head_h, torso_w, torso_h, pal["cloth"])
    # torso shading
    px_rect(d, cx - torso_w // 2 + lean, y0 + head_h, torso_w, 1, tuple(min(255, int(c * 1.3)) for c in pal["cloth"][:3]) + (255,))
    # belt
    px_rect(d, cx - torso_w // 2 + lean, y0 + head_h + torso_h - 2, torso_w, 2, pal["leather"])
    # arms
    arm_l_off = pose.get("arm_l", 0); arm_r_off = pose.get("arm_r", 0)
    arm_top = y0 + head_h + 1
    px_rect(d, cx - torso_w // 2 - arm_w + 1 + lean + arm_l_off, arm_top + pose.get("arm_ly", 0), arm_w, arm_h, pal["cloth"])
    px_rect(d, cx + torso_w // 2 - 1 + lean + arm_r_off, arm_top + pose.get("arm_ry", 0), arm_w, arm_h, pal["cloth"])
    # hands
    px_rect(d, cx - torso_w // 2 - arm_w + 1 + lean + arm_l_off, arm_top + arm_h - 1 + pose.get("arm_ly", 0), arm_w, max(2, int(2 * s)), pal["skin"])
    px_rect(d, cx + torso_w // 2 - 1 + lean + arm_r_off, arm_top + arm_h - 1 + pose.get("arm_ry", 0), arm_w, max(2, int(2 * s)), pal["skin"])
    # head
    px_rect(d, hx, hy, head_w, head_h, pal["skin"])
    # hair/hood
    px_rect(d, hx, hy, head_w, max(2, int(3 * s)), pal["hair"])
    # eyes
    eye_y = hy + head_h // 2
    if head_w >= 6:
        d.point((hx + 1, eye_y), fill=(20, 16, 24, 255))
        d.point((hx + head_w - 2, eye_y), fill=(20, 16, 24, 255))
    return {"hand_r": (cx + torso_w // 2 + lean + arm_r_off, arm_top + arm_h - 1 + pose.get("arm_ry", 0)),
            "hand_l": (cx - torso_w // 2 - arm_w + 1 + lean + arm_l_off, arm_top + arm_h - 1 + pose.get("arm_ly", 0)),
            "head": (hx + head_w // 2, hy + head_h // 2),
            "torso": (cx + lean, y0 + head_h + torso_h // 2),
            "feet": (cx, leg_top + leg_h)}
