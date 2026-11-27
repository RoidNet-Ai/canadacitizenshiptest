"""Builds assets/data/*.json from the authoring files in tools/content/.

Questions are original works written from facts in the public study guide.
Run: python3 tools/build_content.py
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
OUT = ROOT.parent / 'assets' / 'data'
CHAPTERS = ['apply', 'rights', 'who', 'history', 'modern', 'gov', 'elect',
            'justice', 'symbols', 'economy', 'regions']

# (name, capital, region, year joined, tile column, tile row, code)
PROVINCES = [
    ('Yukon', 'Whitehorse', 'north', 1898, 0, 0, 'YT'),
    ('Northwest Territories', 'Yellowknife', 'north', 1870, 1, 0, 'NT'),
    ('Nunavut', 'Iqaluit', 'north', 1999, 3, 0, 'NU'),
    ('British Columbia', 'Victoria', 'west', 1871, 0, 1, 'BC'),
    ('Alberta', 'Edmonton', 'prairies', 1905, 1, 1, 'AB'),
    ('Saskatchewan', 'Regina', 'prairies', 1905, 2, 1, 'SK'),
    ('Manitoba', 'Winnipeg', 'prairies', 1870, 3, 1, 'MB'),
    ('Ontario', 'Toronto', 'central', 1867, 4, 1, 'ON'),
    ('Quebec', 'Québec City', 'central', 1867, 5, 1, 'QC'),
    ('Newfoundland and Labrador', "St. John's", 'atlantic', 1949, 6, 1, 'NL'),
    ('New Brunswick', 'Fredericton', 'atlantic', 1867, 5, 2, 'NB'),
    ('Prince Edward Island', 'Charlottetown', 'atlantic', 1873, 6, 2, 'PE'),
    ('Nova Scotia', 'Halifax', 'atlantic', 1867, 6, 3, 'NS'),
]


def rows(name):
    for n, line in enumerate((ROOT / 'content' / name).read_text().splitlines(), 1):
        if line.strip() and not line.startswith('#'):
            yield n, name, [p.strip() for p in line.split('|')]


def fail(name, n, msg):
    sys.exit(f'{name}:{n}: {msg}')


def questions():
    out, seen = [], set()
    counters = {c: 0 for c in CHAPTERS}
    for name in sorted(p.name for p in (ROOT / 'content').glob('questions_*.txt')):
        for n, _, f in rows(name):
            kind, chapter = f[0], f[1]
            if chapter not in CHAPTERS:
                fail(name, n, f'unknown chapter {chapter}')
            counters[chapter] += 1
            item = {'id': f'{chapter}-{counters[chapter]:02d}', 'c': chapter,
                    'l': int(f[2]), 't': kind, 'q': f[3]}
            if kind == 'mc':
                if len(f) != 9:
                    fail(name, n, f'expected 9 fields, got {len(f)}')
                options = f[4:8]
                if len(set(options)) != 4:
                    fail(name, n, 'duplicate options')
                item.update(a=f[4], d=options[1:], e=f[8])
            elif kind == 'tf':
                if len(f) != 6 or f[4] not in ('T', 'F'):
                    fail(name, n, 'bad true/false row')
                item.update(a=f[4] == 'T', e=f[5])
            else:
                fail(name, n, f'unknown type {kind}')
            item['v'] = item['e'].endswith('~')
            item['e'] = item['e'].rstrip('~')
            if item['q'] in seen:
                fail(name, n, 'duplicate question')
            seen.add(item['q'])
            out.append(item)
    return out


def facts():
    return [{'c': f[0], 'title': f[1], 'body': f[2]} for _, _, f in rows('facts.txt')]


def timeline():
    return [{'year': int(f[0]), 'title': f[1], 'detail': f[2], 'c': f[3]}
            for _, _, f in rows('timeline.txt')]


def provinces():
    return [dict(zip(('name', 'capital', 'region', 'year', 'col', 'row', 'code'), p))
            for p in PROVINCES]


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    data = {'questions': questions(), 'facts': facts(),
            'timeline': timeline(), 'provinces': provinces()}
    for key, value in data.items():
        (OUT / f'{key}.json').write_text(
            json.dumps(value, ensure_ascii=False, separators=(',', ':')))
    per = {c: sum(q['c'] == c for q in data['questions']) for c in CHAPTERS}
    print(len(data['questions']), 'questions', per)


if __name__ == '__main__':
    main()
