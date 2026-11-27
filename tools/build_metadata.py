#!/usr/bin/env python3
"""Builds fastlane-style metadata from store/*.md (deliver + supply layouts)."""
import re, shutil, pathlib
R = pathlib.Path(__file__).resolve().parent.parent
S = R / 'store'
M = R / 'fastlane' / 'metadata'
A = M / 'android'

def sec(text, start, end=None):
    i = text.index(start) + len(start)
    j = text.index(end, i) if end else len(text)
    return text[i:j].strip()

def w(p, t):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(t.strip() + '\n', encoding='utf-8')

def strip_emoji(t):
    return re.sub(r'[\U0001F000-\U0001FFFF\u2600-\u27BF\uFE0F]', '', t)

play = (S / 'play_listing.md').read_text(encoding='utf-8')
apple = (S / 'app_store_listing.md').read_text(encoding='utf-8')
fr = (S / 'listing_fr.md').read_text(encoding='utf-8')
TERMS = 'Terms of Use: https://roidnet.com/links/app-terms.html'
TERMS_FR = "Conditions d'utilisation : https://roidnet.com/links/app-terms.html"

def line(t, key):
    return re.search(r'^' + re.escape(key) + r'[^:]*:\s*(.+)$', t, re.M).group(1).strip()

# en-CA
en_full = sec(play, '## Full description', "## What's new")
en_new = strip_emoji(sec(play, "## What's new", None).split('\n', 1)[1])
en_new_play = sec(play, "## What's new", None).split('\n', 1)[1]
w(A / 'en-CA' / 'title.txt', line(play, 'Title'))
w(A / 'en-CA' / 'short_description.txt', line(play, 'Short'))
w(A / 'en-CA' / 'full_description.txt', en_full)
w(A / 'en-CA' / 'changelogs' / 'default.txt', en_new_play)
ios = M / 'en-CA'
w(ios / 'name.txt', line(apple, 'Name'))
w(ios / 'subtitle.txt', line(apple, 'Subtitle'))
w(ios / 'keywords.txt', line(apple, 'Keywords'))
w(ios / 'promotional_text.txt', line(apple, 'Promotional text'))
w(ios / 'description.txt', strip_emoji(en_full) + '\n\n' + TERMS)
w(ios / 'release_notes.txt', en_new)
# fr-CA
fr_play = sec(fr, '## Google Play (fr-CA)', '## Apple App Store')
fr_full = sec(fr_play, '### Description complète')
fr_apple = sec(fr, '## Apple App Store (fr-CA)')
w(A / 'fr-CA' / 'title.txt', line(fr_play, 'Titre'))
w(A / 'fr-CA' / 'short_description.txt', line(fr_play, 'Court'))
w(A / 'fr-CA' / 'full_description.txt', fr_full)
fr_new = ("Première version.\n\n- Pratique du test de citoyenneté canadienne en 11 chapitres\n"
          "- Mode Jour du test : 20 questions, 45 minutes\n- Boîte de mémoire à révision espacée\n"
          "- Labo des provinces et chronologie\n- Thème sombre, fonctionne hors ligne")
w(A / 'fr-CA' / 'changelogs' / 'default.txt', fr_new)
ios = M / 'fr-CA'
w(ios / 'name.txt', line(fr_apple, 'Nom'))
w(ios / 'subtitle.txt', line(fr_apple, 'Sous-titre'))
w(ios / 'keywords.txt', line(fr_apple, 'Mots-clés'))
w(ios / 'promotional_text.txt', line(fr_apple, 'Texte promotionnel'))
w(ios / 'description.txt', fr_full + '\n\n' + TERMS_FR)
w(ios / 'release_notes.txt', fr_new)
# shared Apple URLs (per locale, deliver reads these)
for loc in ('en-CA', 'fr-CA'):
    w(M / loc / 'support_url.txt', 'https://roidnet.com')
    w(M / loc / 'privacy_url.txt', 'https://roidnet.com/links/app-privacy.html')
# images: en-CA from store/, fr-CA from store/fr/
for loc, base in (('en-CA', S), ('fr-CA', S / 'fr')):
    img = A / loc / 'images'
    (img / 'phoneScreenshots').mkdir(parents=True, exist_ok=True)
    for i, f in enumerate(sorted((base / 'play').glob('0*.png')), 1):
        shutil.copy(f, img / 'phoneScreenshots' / f'{i}.png')
    shutil.copy(base / 'play' / 'feature_graphic.png', img / 'featureGraphic.png')
    sd = R / 'fastlane' / 'screenshots' / loc
    sd.mkdir(parents=True, exist_ok=True)
    for f in sorted((base / 'apple').glob('*.png')):
        shutil.copy(f, sd / f.name)
print('ok')
LIM = {'title.txt': 30, 'name.txt': 30, 'subtitle.txt': 30, 'keywords.txt': 100,
       'promotional_text.txt': 170, 'short_description.txt': 80,
       'full_description.txt': 4000, 'description.txt': 4000, 'release_notes.txt': 4000,
       'default.txt': 500}
bad = 0
for f in (R / 'fastlane' / 'metadata').rglob('*.txt'):
    n = len(f.read_text(encoding='utf-8').strip())
    if f.name in LIM and n > LIM[f.name]:
        print('OVER', f, n); bad += 1
raise SystemExit(bad)
