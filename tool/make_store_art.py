"""Frames the raw screenshots (tool/store_shots/raw) with captions for the
stores and draws the Play feature graphic. Run from the project root:
    python3 tool/make_store_art.py
"""
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONT = os.path.expanduser('~/Documents/Flutter/flutter/bin/cache/artifacts/material_fonts/Roboto-Black.ttf')
CAPTIONS = {
    '1_home': 'Feed the hungry\nant colonies!',
    '2_play': 'Tap a colony and\nwatch them march',
    '3_win': 'Clear every pixel,\nearn 3 stars',
    '4_levels': '120 levels of\ntasty puzzles',
    '5_daily': 'A fresh treat\nevery day',
    '6_tutorial': 'Easy to learn,\nfun to master',
}
OUT = {  # name: (raw prefix, size, output folder)
    'android': ('android', (1080, 1920), 'store/android/screenshots'),
    'iphone': ('ios', (1320, 2868), 'store/ios/screenshots_6.9'),
    'ipad': ('ipad', (2064, 2752), 'store/ios/screenshots_ipad_13'),
}
TOP, BOT = (123, 77, 255), (255, 85, 165)


def gradient(w, h):
    img = Image.new('RGB', (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / h
        d.line([(0, y), (w, y)], fill=tuple(int(TOP[i] + (BOT[i] - TOP[i]) * t) for i in range(3)))
    return img


def frame(raw, size, caption):
    w, h = size
    img = gradient(w, h)
    d = ImageDraw.Draw(img)
    font = ImageFont.truetype(FONT, int(w * 0.075))
    d.multiline_text((w / 2, h * 0.085), caption, font=font, fill='white', anchor='ma', align='center',
                     spacing=int(w * 0.02))
    shot = Image.open(raw).convert('RGB')
    avail_h, avail_w = h * 0.72, w * (0.84 if h / w > 1.5 else 0.88)
    k = min(avail_h / shot.height, avail_w / shot.width)
    shot = shot.resize((int(shot.width * k), int(shot.height * k)), Image.LANCZOS)
    x, y = (w - shot.width) // 2, int(h * 0.245)
    r = int(shot.width * 0.07)
    mask = Image.new('L', shot.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, *shot.size], radius=r, fill=255)
    shadow = Image.new('L', (w, h), 0)
    ImageDraw.Draw(shadow).rounded_rectangle([x, y + 20, x + shot.width, y + shot.height + 20], radius=r, fill=110)
    img.paste((41, 36, 58), (0, 0), shadow.filter(ImageFilter.GaussianBlur(30)))
    border = int(w * 0.012)
    ImageDraw.Draw(img).rounded_rectangle([x - border, y - border, x + shot.width + border, y + shot.height + border],
                                          radius=r + border, fill=(41, 36, 58))
    img.paste(shot, (x, y), mask)
    return img


def feature():
    w, h = 1024, 500
    img = Image.new('RGB', (w, h))
    d = ImageDraw.Draw(img)
    for x in range(w):
        t = x / w
        d.line([(x, 0), (x, h)], fill=tuple(int(TOP[i] + (BOT[i] - TOP[i]) * t) for i in range(3)))
    # Scattered food pixels.
    cols = [(255, 212, 71), (69, 212, 131), (56, 189, 248), (255, 150, 56), (255, 77, 94)]
    for i in range(46):
        px, py = (i * 197) % w, (i * 131) % h
        if 300 < px < 760 and 120 < py < 380:
            continue
        s = 22 + (i % 3) * 8
        d.rounded_rectangle([px, py, px + s, py + s], radius=6, fill=cols[i % len(cols)])
    icon = Image.open('assets/images/icon_1024.png').resize((230, 230), Image.LANCZOS)
    m = Image.new('L', icon.size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, 230, 230], radius=52, fill=255)
    img.paste(icon, (90, 135), m)
    big = ImageFont.truetype(FONT, 96)
    small = ImageFont.truetype(FONT, 34)
    d.text((360, 150), 'Ant Feast', font=big, fill='white')
    d.text((364, 265), 'Pixel Food Puzzle', font=small, fill=(255, 247, 235))
    d.text((364, 315), 'Free  •  Offline  •  No ads', font=small, fill=(255, 212, 71))
    img.save('store/android/feature_graphic_1024x500.png')


def main():
    for _, (prefix, size, out) in OUT.items():
        os.makedirs(out, exist_ok=True)
        for i, (name, cap) in enumerate(CAPTIONS.items(), 1):
            frame(f'tool/store_shots/raw/{prefix}_{name}.png', size, cap).save(f'{out}/{i:02d}_{name[2:]}.png')
    feature()


if __name__ == '__main__':
    main()
