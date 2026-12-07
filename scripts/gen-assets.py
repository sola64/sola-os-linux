#!/usr/bin/env python3
"""Génère les images de Sola OS (fond d'écran, logos, Plymouth, menu de démarrage).

Outil de développement : les fichiers produits sont commités dans archiso/airootfs,
la CI n'a donc pas besoin de ce script. À relancer après un changement de couleurs.

    py -m pip install pillow numpy
    py scripts/gen-assets.py
"""
from __future__ import annotations

import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
AIR = ROOT / "archiso" / "airootfs"
BRAND = ROOT / "branding"

# Couleurs reprises du projet Windows (themes/sola-nuit.json, assets/logo.svg).
BG_TOP = (28, 24, 32)        # #1c1820
BG_BOTTOM = (10, 9, 13)      # #0a090d
SUN_IN = (255, 224, 138)     # #ffe08a
SUN_MID = (255, 166, 70)     # #ffa646
SUN_OUT = (255, 122, 46)     # #ff7a2e
ACCENT = (255, 159, 67)      # #ff9f43
CREAM = (245, 243, 239)      # #f5f3ef


def lerp(a, b, t):
    return a + (b - a) * t


def gradient3(t, c0, c1, c2, mid=0.55):
    """Dégradé à trois arrêts, t en tableau numpy dans [0, 1]."""
    t = np.clip(t, 0, 1)[..., None]
    c0, c1, c2 = (np.array(c, dtype=np.float32) for c in (c0, c1, c2))
    lo = lerp(c0, c1, np.clip(t / mid, 0, 1))
    hi = lerp(c1, c2, np.clip((t - mid) / (1 - mid), 0, 1))
    return np.where(t <= mid, lo, hi)


def dither(arr, rng, amount=1.2):
    return np.clip(arr + rng.normal(0, amount, arr.shape), 0, 255).astype(np.uint8)


def logo(size: int) -> Image.Image:
    """Logo Sola (carré arrondi, soleil, barre crème) dessiné comme assets/logo.svg."""
    s = 4  # suréchantillonnage pour des bords lisses
    n = size * s
    k = n / 1024
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)

    # Fond : dégradé vertical.
    bg = gradient3((yy - 32 * k) / (960 * k), BG_TOP, BG_TOP, BG_BOTTOM, mid=0.0001)
    img = bg.copy()

    # Halo orange (rayon 330, opacité 0,55 -> 0).
    cx, cy = 512 * k, 470 * k
    d = np.hypot(xx - cx, yy - cy) / (330 * k)
    a = np.clip(1 - d, 0, 1) * 0.55
    img = lerp(img, np.array(ACCENT, np.float32), a[..., None])

    # Soleil : gradient radial centré à (0,4 ; 0,38) du cercle de rayon 200.
    r = 200 * k
    gx, gy = cx - r + 0.4 * 2 * r, cy - r + 0.38 * 2 * r
    t = np.hypot(xx - gx, yy - gy) / (0.7 * 2 * r)
    sun = gradient3(t, SUN_IN, SUN_MID, SUN_OUT, mid=0.55)
    inside = np.hypot(xx - cx, yy - cy) <= r
    img = np.where(inside[..., None], sun, img)

    out = Image.fromarray(img.astype(np.uint8), "RGB").convert("RGBA")
    draw = ImageDraw.Draw(out)
    # Barre crème et point orange.
    bar = Image.new("RGBA", out.size, (0, 0, 0, 0))
    ImageDraw.Draw(bar).rounded_rectangle(
        [262 * k, 700 * k, 762 * k, 796 * k], radius=48 * k, fill=CREAM + (240,))
    out = Image.alpha_composite(out, bar)
    draw = ImageDraw.Draw(out)
    draw.ellipse([310 * k, 728 * k, 350 * k, 768 * k], fill=ACCENT + (255,))

    # Masque : carré arrondi (x=32, w=960, rx=230).
    mask = Image.new("L", out.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([32 * k, 32 * k, 992 * k, 992 * k], radius=230 * k, fill=255)
    out.putalpha(mask)
    return out.resize((size, size), Image.LANCZOS)


def sun_mark(size: int) -> Image.Image:
    """Soleil seul (sans le carré), pour Plymouth et l'écran de démarrage."""
    s = 4
    n = size * s
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
    c = n / 2
    halo = np.clip(1 - np.hypot(xx - c, yy - c) / (n / 2), 0, 1) ** 1.6 * 0.6
    r = n * 0.3
    gx, gy = c - r + 0.8 * r, c - r + 0.76 * r
    sun = gradient3(np.hypot(xx - gx, yy - gy) / (1.4 * r), SUN_IN, SUN_MID, SUN_OUT)
    inside = np.hypot(xx - c, yy - c) <= r
    rgb = np.where(inside[..., None], sun, np.array(ACCENT, np.float32))
    alpha = np.where(inside, 255, halo * 255)
    arr = np.dstack([rgb, alpha]).astype(np.uint8)
    return Image.fromarray(arr, "RGBA").resize((size, size), Image.LANCZOS)


def wallpaper(w: int, h: int, seed: int = 7) -> Image.Image:
    """Fond d'écran : nuit douce, soleil couchant et collines en couches."""
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    u, v = xx / w, yy / h

    sky = gradient3(v, (36, 26, 44), (22, 18, 30), BG_BOTTOM, mid=0.5)
    # Lueur du soleil derrière les collines.
    sx, sy = 0.62, 0.64
    dist = np.hypot((u - sx) * w / h, v - sy)
    glow = np.exp(-(dist / 0.42) ** 2)
    sky = lerp(sky, np.array((255, 140, 60), np.float32), (glow * 0.55)[..., None])
    sky = lerp(sky, np.array((255, 205, 120), np.float32), (np.exp(-(dist / 0.12) ** 2) * 0.9)[..., None])
    # Disque du soleil.
    disc = np.clip((0.085 - dist) / 0.004, 0, 1)
    sun = gradient3(dist / 0.085, SUN_IN, SUN_MID, SUN_OUT, mid=0.6)
    img = lerp(sky, sun, disc[..., None])

    # Collines : trois couches, de la plus lointaine à la plus proche.
    layers = [
        (0.70, 0.035, 2.1, 0.3, (58, 36, 52)),
        (0.78, 0.045, 1.4, 1.7, (34, 24, 36)),
        (0.88, 0.040, 0.9, 4.2, (16, 13, 20)),
    ]
    for base, amp, freq, phase, col in layers:
        ridge = base + amp * (np.sin(u * np.pi * 2 * freq + phase) * 0.6
                              + np.sin(u * np.pi * 2 * freq * 2.3 + phase * 1.7) * 0.4)
        edge = np.clip((v - ridge) * h / 2.0, 0, 1)
        # Léger reflet orange sur l'arête.
        rim = np.exp(-((v - ridge) * h / (h * 0.006)) ** 2) * glow * 0.35
        img = lerp(img, np.array(col, np.float32), edge[..., None])
        img = lerp(img, np.array(ACCENT, np.float32), rim[..., None])

    return Image.fromarray(dither(img, rng), "RGB")


def font(size: int):
    for name in ("seguisb.ttf", "segoeui.ttf", "arial.ttf", "DejaVuSans.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return ImageFont.load_default()


def save(img: Image.Image, path: Path, **kw):
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, **kw)
    print(f"  {path.relative_to(ROOT)}  ({path.stat().st_size // 1024} Kio)")


def main():
    print("Génération des images Sola OS :")
    wp = AIR / "usr/share/wallpapers/Sola"
    big = wallpaper(3840, 2160)
    for w, h in ((3840, 2160), (2560, 1440), (1920, 1080)):
        img = big if w == 3840 else big.resize((w, h), Image.LANCZOS)
        save(img, wp / f"contents/images/{w}x{h}.jpg", quality=92, optimize=True, subsampling=0)
    save(big.resize((400, 225), Image.LANCZOS), wp / "contents/screenshot.png", optimize=True)
    meta = {
        "KPlugin": {
            "Id": "Sola",
            "Name": "Sola",
            "Authors": [{"Name": "Sola OS"}],
            "License": "CC-BY-SA-4.0",
        }
    }
    (wp / "metadata.json").write_text(json.dumps(meta, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    # Logos.
    save(logo(256), AIR / "usr/share/calamares/branding/sola/logo.png", optimize=True)
    save(logo(512), AIR / "usr/share/icons/hicolor/512x512/apps/sola-logo.png", optimize=True)
    welcome = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    welcome.alpha_composite(logo(220), (210, 40))
    d = ImageDraw.Draw(welcome)
    d.text((320, 300), "Sola OS", font=font(46), fill=CREAM + (255,), anchor="mm")
    save(welcome, AIR / "usr/share/calamares/branding/sola/welcome.png", optimize=True)

    # Plymouth : soleil + barre de progression.
    ply = AIR / "usr/share/plymouth/themes/sola"
    save(sun_mark(220), ply / "sun.png", optimize=True)
    title = Image.new("RGBA", (360, 70), (0, 0, 0, 0))
    ImageDraw.Draw(title).text((180, 35), "Sola OS", font=font(44), fill=CREAM + (255,), anchor="mm")
    save(title, ply / "title.png", optimize=True)
    bar_bg = Image.new("RGBA", (240, 6), (0, 0, 0, 0))
    ImageDraw.Draw(bar_bg).rounded_rectangle([0, 0, 239, 5], radius=3, fill=(255, 255, 255, 40))
    save(bar_bg, ply / "bar-bg.png")
    save(Image.new("RGBA", (4, 6), ACCENT + (255,)), ply / "bar.png")
    save(Image.new("RGBA", (12, 12), (0, 0, 0, 0)), ply / "bullet-empty.png")
    bullet = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
    ImageDraw.Draw(bullet).ellipse([4, 4, 44, 44], fill=CREAM + (255,))
    save(bullet.resize((12, 12), Image.LANCZOS), ply / "bullet.png")
    box = Image.new("RGBA", (300, 44), (0, 0, 0, 0))
    ImageDraw.Draw(box).rounded_rectangle([0, 0, 299, 43], radius=12, fill=(255, 255, 255, 30),
                                          outline=(255, 159, 67, 160), width=2)
    save(box, ply / "entry.png")

    # Menu de démarrage BIOS (syslinux) : 640x480.
    splash = wallpaper(640, 480, seed=3).convert("RGBA")
    shade = Image.new("RGBA", splash.size, (0, 0, 0, 90))
    splash = Image.alpha_composite(splash, shade)
    splash.alpha_composite(logo(72), (284, 40))
    save(splash.convert("RGB"), ROOT / "archiso/syslinux/splash.png", optimize=True)

    # Aperçu pour le README.
    save(big.resize((1280, 720), Image.LANCZOS), BRAND / "apercu-fond.jpg", quality=85)


if __name__ == "__main__":
    main()
