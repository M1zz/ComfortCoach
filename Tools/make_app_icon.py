"""Generate the 1024x1024 app icons (light / dark / tinted) into AppIcon.appiconset.

    python3 Tools/make_app_icon.py

Requires Pillow. Drawn at 4x and downsampled for clean edges.
"""

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024
SS = 4
S = SIZE * SS
OUT = Path(__file__).resolve().parent.parent / "ComfortCoach/Assets.xcassets/AppIcon.appiconset"


def rgb(r, g, b):
    return (round(r * 255), round(g * 255), round(b * 255))


def gradient(top, bottom):
    """Diagonal gradient, top-left -> bottom-right."""
    v = Image.linear_gradient("L").resize((S, S))  # 0 at top, 255 at bottom
    h = v.rotate(90)  # 0 at left, 255 at right
    mask = Image.blend(v, h, 0.5)
    return Image.composite(Image.new("RGB", (S, S), bottom), Image.new("RGB", (S, S), top), mask)


def heart_polygon(cx, cy, scale):
    pts = []
    for i in range(720):
        t = 2 * math.pi * i / 720
        x = 16 * math.sin(t) ** 3
        y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        pts.append((cx + x * scale, cy - y * scale))
    return pts


def bubble(draw, box, radius, tail, fill):
    draw.rounded_rectangle(box, radius=radius, fill=fill)
    draw.polygon(tail, fill=fill)


def render(bg_top, bg_bottom, back_fill, front_fill, heart_fill, shadow_alpha):
    base = gradient(bg_top, bg_bottom).convert("RGBA")
    u = S / 1024  # design units in 1024 space

    # Back bubble (the other person), upper right.
    back = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    bd = ImageDraw.Draw(back)
    bubble(
        bd,
        (452 * u, 196 * u, 824 * u, 470 * u),
        120 * u,
        [(700 * u, 440 * u), (792 * u, 440 * u), (818 * u, 540 * u)],
        back_fill,
    )
    base = Image.alpha_composite(base, back)

    # Front bubble (you), lower left, with soft shadow.
    front_box = (190 * u, 330 * u, 760 * u, 760 * u)
    front_tail = [(270 * u, 700 * u), (400 * u, 720 * u), (228 * u, 846 * u)]

    if shadow_alpha:
        sh = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        sd = ImageDraw.Draw(sh)
        off = 18 * u
        sd.rounded_rectangle(tuple(v + off for v in front_box), radius=170 * u, fill=(80, 20, 10, shadow_alpha))
        sd.polygon([(x, y + off) for x, y in front_tail], fill=(80, 20, 10, shadow_alpha))
        sh = sh.filter(ImageFilter.GaussianBlur(36 * u))
        base = Image.alpha_composite(base, sh)

    fr = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fr)
    bubble(fd, front_box, 170 * u, front_tail, front_fill)
    fd.polygon(heart_polygon(475 * u, 535 * u, 8.6 * u), fill=heart_fill)
    base = Image.alpha_composite(base, fr)

    return base.convert("RGB").resize((SIZE, SIZE), Image.LANCZOS)


def main():
    coral_top = rgb(0.97, 0.62, 0.50)
    coral_bottom = rgb(0.85, 0.38, 0.36)
    cream = (255, 250, 244, 255)
    heart = rgb(0.91, 0.45, 0.38) + (255,)

    light = render(coral_top, coral_bottom, (255, 255, 255, 110), cream, heart, 70)

    dark = render(
        rgb(0.17, 0.14, 0.14),
        rgb(0.09, 0.08, 0.08),
        rgb(0.91, 0.45, 0.38) + (90,),
        rgb(0.93, 0.50, 0.42) + (255,),
        (255, 244, 236, 255),
        0,
    )

    tinted = render(
        (0, 0, 0),
        (0, 0, 0),
        (255, 255, 255, 80),
        (235, 235, 235, 255),
        (90, 90, 90, 255),
        0,
    ).convert("L")

    light.save(OUT / "AppIcon.png")
    dark.save(OUT / "AppIcon-Dark.png")
    tinted.save(OUT / "AppIcon-Tinted.png")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
