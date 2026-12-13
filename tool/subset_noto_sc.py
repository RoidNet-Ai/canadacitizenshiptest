#!/usr/bin/env python3
"""Cut the committed Chinese font down to the glyphs the app can print.

The Chinese capture needs Noto Sans SC. The full face is 17.7 MB, which is more
than ten times anything else in this repository and cannot be reviewed by
anyone. This script rebuilds a subset from the full face and the app's own
Chinese string table, so the committed file is small and can be regenerated:

    python3 tool/subset_noto_sc.py path/to/NotoSansSC.ttf

The glyph set is every character in lib/core/i18n/l_zh.dart plus printable
ASCII, so any string added to the table is one run away from being included.
"""
import pathlib
import sys

from fontTools import subset

ROOT = pathlib.Path(__file__).resolve().parent.parent
ZH = ROOT / 'lib/core/i18n/l_zh.dart'
OUT = ROOT / 'test/fonts/noto/NotoSansSC.ttf'


def glyphs() -> str:
    chars = set()
    for ch in ZH.read_text(encoding='utf-8'):
        if ord(ch) > 0x7F:
            chars.add(ch)
    chars.update(chr(c) for c in range(0x20, 0x7F))
    return ''.join(sorted(chars))


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    src = pathlib.Path(sys.argv[1])
    text = glyphs()
    args = [
        str(src),
        '--text=' + text,
        '--layout-features=*',
        '--no-hinting',
        '--desubroutinize',
        '--output-file=' + str(OUT),
    ]
    subset.main(args)
    print(f'{OUT.relative_to(ROOT)}: {OUT.stat().st_size} bytes, '
          f'{len(text)} characters from {ZH.relative_to(ROOT)}')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
