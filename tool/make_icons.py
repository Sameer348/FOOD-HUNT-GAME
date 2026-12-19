"""Draws the Ant Feast app icon (original art: a pixel apple and a cute ant)
and writes every size Android and iOS need. Run from the project root:
    python3 tool/make_icons.py
"""
import json
import math
import os

from PIL import Image, ImageDraw

S = 1024
PAL = {'P': (123, 77, 255), 'K': (255, 85, 165), 'B': (56, 189, 248), 'Y': (255, 212, 71),
       'G': (69, 212, 131), 'O': (255, 150, 56), 'R': (255, 77, 94), 'N': (160, 103, 63)}
APPLE = ['....N.....', '....NGG...', '..RRNRRR..', '.RRRRRRRR.', 'RRKRRRRRRR',
         'RKRRRRRRRR', 'RRRRRRRRRR', '.RRRRRRRR.', '..RRRRRR..', '...RR.RR..']
DARK = (41, 36, 58)


def gradient(size):
    img = Image.new('RGB', (size, size))
    px = img.load()
    a, b = (123, 77, 255), (255, 85, 165)
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * size)
            px[x, y] = tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))
    return img


def shade(c, k):
    return tuple(int(v * (1 - k) + d * k) for v, d in zip(c, DARK))


def art(size, bg):
    img = gradient(size).convert('RGBA') if bg else Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if bg:  # soft glow plate
        r = size * 0.36
        d.ellipse([size / 2 - r, size * 0.46 - r, size / 2 + r, size * 0.46 + r], fill=(255, 247, 235, 255))
    cell = size * 0.052
    ox, oy = size / 2 - 5 * cell, size * 0.2
    for ry, row in enumerate(APPLE):
        for cx, ch in enumerate(row):
            if ch == '.':
                continue
            x0, y0 = ox + cx * cell, oy + ry * cell
            d.rounded_rectangle([x0 + 2, y0 + 2, x0 + cell - 2, y0 + cell - 2], radius=cell * 0.22,
                                fill=shade(PAL[ch], 0.18))
            d.rounded_rectangle([x0 + 2, y0 + 2, x0 + cell - 2, y0 + cell * 0.84], radius=cell * 0.22, fill=PAL[ch])
    # Ant, facing up-right, nibbling the apple.
    s = size * 0.42
    cx, cy = size * 0.5, size * 0.74
    col = (255, 212, 71)
    dk = shade(col, 0.45)
    w = max(3, int(s * 0.05))
    for i in range(3):
        x = cx + s * (-0.1 + i * 0.13)
        d.line([(x, cy), (x - s * 0.08, cy - s * 0.3)], fill=dk, width=w)
        d.line([(x, cy), (x - s * 0.08, cy + s * 0.28)], fill=dk, width=w)
    d.line([(cx + s * 0.3, cy - s * 0.05), (cx + s * 0.46, cy - s * 0.24)], fill=dk, width=w)
    d.line([(cx + s * 0.3, cy + s * 0.05), (cx + s * 0.48, cy + s * 0.14)], fill=dk, width=w)
    for x, rx, ry in [(-0.27, 0.2, 0.16), (0.0, 0.11, 0.09), (0.24, 0.14, 0.13)]:
        bx = cx + s * x
        d.ellipse([bx - s * rx, cy - s * ry, bx + s * rx, cy + s * ry], fill=col, outline=dk, width=w)
    d.ellipse([cx - s * 0.37, cy - s * 0.09, cx - s * 0.25, cy - s * 0.03], fill=(255, 255, 255))
    for y in (-0.055, 0.055):
        ex, ey = cx + s * 0.28, cy + s * y
        d.ellipse([ex - s * 0.045, ey - s * 0.045, ex + s * 0.045, ey + s * 0.045], fill=(255, 255, 255))
        d.ellipse([ex - s * 0.01, ey - s * 0.024, ex + s * 0.038, ey + s * 0.024], fill=DARK)
    return img


def main():
    icon = art(S, True).convert('RGB')
    os.makedirs('assets/images', exist_ok=True)
    icon.save('assets/images/icon_1024.png')
    iset = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    meta = json.load(open(f'{iset}/Contents.json'))
    for im in meta['images']:
        if 'filename' not in im:
            continue
        px = round(float(im['size'].split('x')[0]) * float(im['scale'][:-1]))
        icon.resize((px, px), Image.LANCZOS).save(f'{iset}/{im["filename"]}')
    for name, px in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
        icon.resize((px, px), Image.LANCZOS).save(f'android/app/src/main/res/mipmap-{name}/ic_launcher.png')
    fg = art(432, False)
    bg = gradient(432)
    for name, px in [('mdpi', 108), ('hdpi', 162), ('xhdpi', 216), ('xxhdpi', 324), ('xxxhdpi', 432)]:
        out = f'android/app/src/main/res/mipmap-{name}'
        canvas = Image.new('RGBA', (px, px), (0, 0, 0, 0))
        inner = int(px * 0.66)
        canvas.paste(fg.resize((inner, inner), Image.LANCZOS), ((px - inner) // 2,) * 2)
        canvas.save(f'{out}/ic_launcher_foreground.png')
        bg.resize((px, px), Image.LANCZOS).save(f'{out}/ic_launcher_background.png')
        mono = Image.new('RGBA', (px, px), (255, 255, 255, 0))
        mono.putalpha(canvas.split()[3].point(lambda v: 255 if v > 90 else 0))
        mono.save(f'{out}/ic_launcher_monochrome.png')
    anydpi = 'android/app/src/main/res/mipmap-anydpi-v26'
    os.makedirs(anydpi, exist_ok=True)
    with open(f'{anydpi}/ic_launcher.xml', 'w') as f:
        f.write('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
''')
    os.makedirs('store/android', exist_ok=True)
    os.makedirs('store/ios', exist_ok=True)
    icon.resize((512, 512), Image.LANCZOS).save('store/android/icon_512.png')
    icon.save('store/ios/app_store_icon_1024.png')


if __name__ == '__main__':
    main()
