"""Generate sprites for Piano Tap (espaco_cosmico palette).

Outputs:
  tile_black.png    90x180   dark cosmic key (the one to tap)
  tile_white.png    90x180   pale starlit key (do NOT tap)
  hit_glow.png      90x180   purple/magenta hit feedback overlay
  piano_mascot.png  240x240  hero sprite for home/splash
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)

# Palette (espaco_cosmico) — kept in sync with lib/ds/app_colors.dart
PRIMARY = (115, 3, 192)        # #7303C0
SECONDARY = (236, 56, 188)     # #EC38BC
BG = (3, 0, 30)                # #03001E
BG_ALT = (26, 26, 64)          # #1A1A40
TEXT = (251, 251, 251)         # #FBFBFB
ACCENT = (253, 239, 249)       # #FDEFF9


def _lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def _vertical_gradient(size, top, bottom):
    w, h = size
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    for y in range(h):
        t = y / max(1, h - 1)
        c = _lerp(top, bottom, t)
        for x in range(w):
            px[x, y] = (*c, 255)
    return img


def _rounded_mask(size, radius):
    mask = Image.new("L", size, 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return mask


def make_tile_black():
    """Dark cosmic tile — the 'tap me' key."""
    w, h = 90, 180
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([4, 8, w - 4, h - 2], radius=10, fill=(0, 0, 0, 170))
    shadow = shadow.filter(ImageFilter.GaussianBlur(5))
    img.alpha_composite(shadow)

    body = _vertical_gradient((w - 6, h - 10), BG_ALT, BG)
    mask = _rounded_mask((w - 6, h - 10), 10)
    img.paste(body, (3, 2), mask)

    d = ImageDraw.Draw(img)
    d.rounded_rectangle([3, 2, w - 4, h - 9], radius=10,
                        outline=(*PRIMARY, 180), width=2)
    d.rectangle([12, 8, w - 13, 12], fill=(*SECONDARY, 90))
    for (sx, sy, sa) in [(20, 40, 200), (60, 70, 160), (35, 110, 180), (70, 140, 140)]:
        d.ellipse([sx - 1, sy - 1, sx + 1, sy + 1], fill=(*ACCENT, sa))

    img.save(OUT / "tile_black.png")
    print(f"wrote {OUT / 'tile_black.png'}")


def make_tile_white():
    """Pale starlit tile — DO NOT tap (decoration / negative space)."""
    w, h = 90, 180
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([4, 8, w - 4, h - 2], radius=10, fill=(0, 0, 0, 110))
    shadow = shadow.filter(ImageFilter.GaussianBlur(4))
    img.alpha_composite(shadow)

    body = _vertical_gradient((w - 6, h - 10), ACCENT, (220, 210, 235))
    mask = _rounded_mask((w - 6, h - 10), 10)
    img.paste(body, (3, 2), mask)

    d = ImageDraw.Draw(img)
    d.rounded_rectangle([3, 2, w - 4, h - 9], radius=10,
                        outline=(*PRIMARY, 100), width=1)
    d.rectangle([10, 6, w - 11, 14], fill=(255, 255, 255, 160))

    img.save(OUT / "tile_white.png")
    print(f"wrote {OUT / 'tile_white.png'}")


def make_hit_glow():
    """Purple/magenta glow shown on tap (additive overlay)."""
    w, h = 90, 180
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    cx, cy = w // 2, h // 2
    for r, alpha in [(70, 30), (50, 70), (35, 130), (22, 200)]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(*SECONDARY, alpha))

    d.ellipse([w // 2 - 14, h // 2 - 14, w // 2 + 14, h // 2 + 14],
              fill=(*ACCENT, 230))

    img = img.filter(ImageFilter.GaussianBlur(4))
    img.save(OUT / "hit_glow.png")
    print(f"wrote {OUT / 'hit_glow.png'}")


def make_mascot():
    """Stylized cosmic piano hero for home/splash."""
    w, h = 240, 240
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    d = ImageDraw.Draw(img)
    cx, cy = w // 2, h // 2
    for r, alpha in [(120, 40), (95, 70), (75, 110), (55, 150)]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(*PRIMARY, alpha))

    img = img.filter(ImageFilter.GaussianBlur(6))

    plate_box = [40, 90, 200, 200]
    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([plate_box[0] + 4, plate_box[1] + 8,
                          plate_box[2] + 4, plate_box[3] + 8],
                         radius=16, fill=(0, 0, 0, 180))
    shadow = shadow.filter(ImageFilter.GaussianBlur(8))
    img.alpha_composite(shadow)

    plate = _vertical_gradient(
        (plate_box[2] - plate_box[0], plate_box[3] - plate_box[1]),
        ACCENT, (215, 200, 230),
    )
    pmask = _rounded_mask(
        (plate_box[2] - plate_box[0], plate_box[3] - plate_box[1]), 14,
    )
    img.paste(plate, (plate_box[0], plate_box[1]), pmask)

    d = ImageDraw.Draw(img)
    for i in range(1, 7):
        x = plate_box[0] + i * (plate_box[2] - plate_box[0]) // 7
        d.line([x, plate_box[1] + 6, x, plate_box[3] - 6],
               fill=(*BG, 130), width=2)

    bk_w = 18
    bk_h = 60
    bk_y = plate_box[1] + 4
    key_w = (plate_box[2] - plate_box[0]) // 7
    for i in [0, 1, 3, 4, 5]:
        bx = plate_box[0] + (i + 1) * key_w - bk_w // 2
        by = bk_y
        bk = _vertical_gradient((bk_w, bk_h), BG_ALT, BG)
        bm = _rounded_mask((bk_w, bk_h), 4)
        img.paste(bk, (bx, by), bm)
        d = ImageDraw.Draw(img)
        d.rounded_rectangle([bx, by, bx + bk_w - 1, by + bk_h - 1],
                            radius=4, outline=(*SECONDARY, 200), width=1)

    d = ImageDraw.Draw(img)
    for (sx, sy, sr) in [(60, 50, 4), (180, 40, 5), (120, 30, 3),
                         (200, 70, 3), (40, 70, 3), (210, 110, 3)]:
        d.ellipse([sx - sr, sy - sr, sx + sr, sy + sr], fill=(*ACCENT, 240))
        d.ellipse([sx - sr - 3, sy - sr - 3, sx + sr + 3, sy + sr + 3],
                  outline=(*SECONDARY, 130), width=1)

    img.save(OUT / "piano_mascot.png")
    print(f"wrote {OUT / 'piano_mascot.png'}")


if __name__ == "__main__":
    make_tile_black()
    make_tile_white()
    make_hit_glow()
    make_mascot()
