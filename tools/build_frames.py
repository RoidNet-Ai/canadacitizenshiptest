#!/usr/bin/env python3
"""Marketing frames from golden screenshots in /tmp/storeshots.
Play 1080x1920 (8 frames), Apple 1290x2796 (10 frames), feature graphic 1024x500.
Design: deep spruce, snow-cream headline in Fraunces, maple-red eyebrow."""
import os
import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter

SHOTS = '/tmp/storeshots'
FRAUNCES = 'assets/fonts/Fraunces.ttf'
INTER = 'test/fonts/InterVariable.ttf'
SPRUCE = (10, 55, 51)
SPRUCE_LIGHT = (24, 96, 88)
CREAM = (246, 242, 234)
MAPLE = (255, 138, 151)
SUB = (196, 218, 212)

FRAMES = [
    ('home', 'YOUR DAILY PLAN', ['Know when you', 'are ready'], 'Daily goal, streak and readiness score'),
    ('path', 'ELEVEN CHAPTERS', ['Study chapter', 'by chapter'], 'Follow the trail through the study guide'),
    ('quiz', 'INSTANT FEEDBACK', ['Learn from', 'every answer'], 'Clear explanations after each question'),
    ('results', 'TEST DAY MODE', ['Practice the', 'real format'], '20 questions, 45 minutes, pass at 15'),
    ('maplab', 'PROVINCE LAB', ['Provinces and', 'capitals, solved'], 'Tap the map, then match the capital'),
    ('oath', 'OATH PRACTICE', ['Say the Oath', 'from memory'], 'Hide more words as you improve'),
    ('stats', 'YOUR PROGRESS', ['Watch your', 'mastery grow'], 'Chapter by chapter, answer by answer'),
    ('timeline', 'CANADIAN HISTORY', ['Walk through', 'key dates'], 'Browse the timeline, then order the events'),
    ('cards', 'QUICK REVIEW', ['Flip through', 'key facts'], 'Flashcards for every chapter'),
    ('home_dark', 'DARK MODE', ['Study day', 'or night'], 'Works offline, no account needed'),
]


def fraunces(size, weight=700):
    f = ImageFont.truetype(FRAUNCES, size)
    f.set_variation_by_axes([min(144, max(9, size // 3)), weight, 0, 0])
    return f


def inter(size, weight=600):
    f = ImageFont.truetype(INTER, size)
    try:
        f.set_variation_by_axes([weight])
    except Exception:
        pass
    return f


def bg(w, h):
    img = Image.new('RGB', (w, h), SPRUCE)
    glow = Image.new('RGB', (w, h), SPRUCE)
    d = ImageDraw.Draw(glow)
    d.ellipse((-w * 0.2, h * 0.35, w * 1.2, h * 1.1), fill=SPRUCE_LIGHT)
    glow = glow.filter(ImageFilter.GaussianBlur(w * 0.18))
    return Image.blend(img, glow, 0.85)


def phone(shot, width):
    im = Image.open(os.path.join(SHOTS, shot + '.png')).convert('RGB')
    h = int(im.height * width / im.width)
    im = im.resize((width, h), Image.LANCZOS)
    r = int(width * 0.085)
    mask = Image.new('L', (width, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, width, h), r, fill=255)
    bez = int(width * 0.02)
    out = Image.new('RGBA', (width + 2 * bez, h + 2 * bez), (0, 0, 0, 0))
    d = ImageDraw.Draw(out)
    d.rounded_rectangle((0, 0, out.width, out.height), r + bez, fill=(8, 22, 21, 255))
    out.paste(im, (bez, bez), mask)
    return out


def frame(w, h, spec, path):
    shot, eyebrow, lines, sub = spec
    s = w / 1080
    img = bg(w, h).convert('RGBA')
    d = ImageDraw.Draw(img)
    cx = w // 2
    d.text((cx, int(105 * s)), eyebrow, font=inter(int(34 * s), 700), fill=MAPLE, anchor='mm')
    y = int(200 * s)
    for ln in lines:
        d.text((cx, y), ln, font=fraunces(int(104 * s), 800), fill=CREAM, anchor='mm')
        y += int(118 * s)
    d.text((cx, y + int(30 * s)), sub, font=inter(int(36 * s), 500), fill=SUB, anchor='mm')
    pw = int(780 * s)
    p = phone(shot, pw)
    shadow = Image.new('RGBA', img.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        (cx - p.width // 2, int(520 * s), cx + p.width // 2, h + 200), int(80 * s), fill=(0, 0, 0, 120))
    img.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(int(30 * s))))
    img.alpha_composite(p, (cx - p.width // 2, int(520 * s)))
    img.convert('RGB').save(path)


def feature_graphic(path):
    w, h = 1024, 500
    img = bg(w, h).convert('RGBA')
    d = ImageDraw.Draw(img)
    d.text((60, 120), 'CANADIAN', font=inter(30, 700), fill=MAPLE, anchor='lm')
    d.text((60, 205), 'Citizenship Test', font=fraunces(66, 800), fill=CREAM, anchor='lm')
    d.text((60, 285), 'Prep', font=fraunces(66, 800), fill=CREAM, anchor='lm')
    d.text((60, 370), 'Mock tests  |  Memory Box  |  Province Lab', font=inter(22, 500), fill=SUB, anchor='lm')
    p = phone('home', 210)
    img.alpha_composite(p, (610, 60))
    p2 = phone('quiz', 210)
    img.alpha_composite(p2, (790, 130))
    img.convert('RGB').save(path)


if __name__ == '__main__':
    os.makedirs('store/play', exist_ok=True)
    os.makedirs('store/apple', exist_ok=True)
    play = [f for f in FRAMES if f[0] != 'cards' and f[0] != 'home_dark']
    for i, spec in enumerate(play[:8], 1):
        frame(1080, 1920, spec, f'store/play/{i:02d}_{spec[0]}.png')
    for i, spec in enumerate(FRAMES, 1):
        frame(1290, 2796, spec, f'store/apple/{i:02d}_{spec[0]}.png')
    feature_graphic('store/play/feature_graphic.png')
    print('ok')
