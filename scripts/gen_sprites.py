"""Generate sprites for Piano Tap (palette: espaco_cosmico).

Outputs PNGs to assets/sprites/. Re-run any time AppColors changes.

Sprites:
  - tile_black.png   — falling tile to tap (deep purple gradient + glow rim)
  - tile_white.png   — decorative idle tile (cool white-blue)
  - hit_glow.png     — burst overlay shown on a successful tap
  - piano_mascot.png — splash/home/game-over hero (cosmic vinyl + halo)
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)

# espaco_cosmico palette (mirrors lib/ds/app_colors.dart)
PRIMARY = (0x73, 0x03, 0xC0)
SECONDARY = (0xEC, 0x38, 0xBC)
BG_DARK = (0x03, 0x00, 0x1E)
BG_ALT = (0x1A, 0x1A, 0x40)
ACCENT = (0xFD, 0xEF, 0xF9)


def _vlinear(size, top, bottom):
    w, h = size
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    px = img.load()
    for y in range(h):
        t = y / max(1, h - 1)
        r = int(top[0] * (1 - t) + bottom[0] * t)
        g = int(top[1] * (1 - t) + bottom[1] * t)
        b = int(top[2] * (1 - t) + bottom[2] * t)
        for x in range(w):
            px[x, y] = (r, g, b, 255)
    return img


def _round_mask(size, radius):
    mask = Image.new("L", size, 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return mask


def gen_tile_black():
    w, h = 90, 180
    grad = _vlinear((w, h), (0x2A, 0x00, 0x55), (0x05, 0x00, 0x1F))
    mask = _round_mask((w, h), 14)
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    img.paste(grad, (0, 0), mask)
    rim = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rim)
    rd.rounded_rectangle([1, 1, w - 2, h - 2], radius=14,
                         outline=(*SECONDARY, 180), width=2)
    rim = rim.filter(ImageFilter.GaussianBlur(1.2))
    img.alpha_composite(rim)
    spec = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(spec)
    sd.rounded_rectangle([6, 6, w - 6, h // 2], radius=10,
                         fill=(255, 255, 255, 30))
    spec = spec.filter(ImageFilter.GaussianBlur(3))
    img.alpha_composite(spec)
    img.save(OUT / "tile_black.png")


def gen_tile_white():
    w, h = 90, 180
    grad = _vlinear((w, h), (240, 235, 255), (200, 200, 230))
    mask = _round_mask((w, h), 14)
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    img.paste(grad, (0, 0), mask)
    rim = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rim)
    rd.rounded_rectangle([1, 1, w - 2, h - 2], radius=14,
                         outline=(180, 170, 220, 200), width=2)
    img.alpha_composite(rim)
    img.save(OUT / "tile_white.png")


def gen_hit_glow():
    w, h = 90, 180
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx, cy = w // 2, h // 2
    for r, alpha in ((60, 70), (45, 110), (30, 160), (16, 220)):
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(*SECONDARY, alpha))
    img = img.filter(ImageFilter.GaussianBlur(6))
    core = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    cd = ImageDraw.Draw(core)
    cd.ellipse([cx - 12, cy - 12, cx + 12, cy + 12],
               fill=(255, 255, 255, 230))
    core = core.filter(ImageFilter.GaussianBlur(2))
    img.alpha_composite(core)
    img.save(OUT / "hit_glow.png")


def gen_mascot():
    s = 256
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    cx, cy = s // 2, s // 2

    halo = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    for r, alpha in ((118, 50), (108, 90), (98, 130)):
        hd.ellipse([cx - r, cy - r, cx + r, cy + r],
                   outline=(*SECONDARY, alpha), width=4)
    halo = halo.filter(ImageFilter.GaussianBlur(8))
    img.alpha_composite(halo)

    R = 92
    for r in range(R, 0, -1):
        t = r / R
        rr = int(BG_ALT[0] * (1 - t) + 0x05 * t)
        gg = int(BG_ALT[1] * (1 - t) + 0x00 * t)
        bb = int(BG_ALT[2] * (1 - t) + 0x2C * t)
        d = ImageDraw.Draw(img)
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(rr, gg, bb, 255))

    rd = ImageDraw.Draw(img)
    for ring_r, alpha in ((84, 70), (74, 50), (64, 40), (54, 30)):
        rd.ellipse([cx - ring_r, cy - ring_r, cx + ring_r, cy + ring_r],
                   outline=(*ACCENT, alpha), width=1)

    LR = 32
    rd.ellipse([cx - LR, cy - LR, cx + LR, cy + LR],
               fill=(*SECONDARY, 255))
    rd.ellipse([cx - LR + 6, cy - LR + 4, cx - 4, cy - 4],
               fill=(255, 255, 255, 60))
    rd.ellipse([cx - 6, cy - 6, cx + 6, cy + 6], fill=(*BG_DARK, 255))

    face_y = cy - 50
    rd.ellipse([cx - 22, face_y - 5, cx - 14, face_y + 5],
               fill=(*ACCENT, 255))
    rd.ellipse([cx + 14, face_y - 5, cx + 22, face_y + 5],
               fill=(*ACCENT, 255))
    rd.ellipse([cx - 20, face_y - 3, cx - 16, face_y + 1],
               fill=(*BG_DARK, 255))
    rd.ellipse([cx + 16, face_y - 3, cx + 20, face_y + 1],
               fill=(*BG_DARK, 255))
    rd.arc([cx - 14, face_y + 2, cx + 14, face_y + 22],
           start=0, end=180, fill=(*ACCENT, 220), width=3)

    sheen = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sheen)
    sd.pieslice([cx - R, cy - R, cx + R, cy + R],
                start=200, end=260, fill=(255, 255, 255, 60))
    sheen = sheen.filter(ImageFilter.GaussianBlur(5))
    img.alpha_composite(sheen)

    shadow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.ellipse([cx - R + 4, cy - R + 12, cx + R + 4, cy + R + 12],
               fill=(0, 0, 0, 120))
    shadow = shadow.filter(ImageFilter.GaussianBlur(8))
    img = Image.alpha_composite(shadow, img)

    img.save(OUT / "piano_mascot.png")


if __name__ == "__main__":
    gen_tile_black()
    gen_tile_white()
    gen_hit_glow()
    gen_mascot()
    for f in sorted(OUT.glob("*.png")):
        print(f"  {f.name}  {f.stat().st_size} bytes")
