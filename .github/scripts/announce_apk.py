#!/usr/bin/env python3
"""Announce the freshly built APK to Telegram.

The words below are this app's, and they live here rather than in a workflow
file so the release workflow can stay shared. The shared workflow runs this
script after a successful build (input: success_script).

Never fails the release: a missing APK or a missing Telegram credential prints
a line and exits 0, because a green build should not go red over an
announcement.
"""

import glob
import os
import subprocess
import sys

CAPTION = """Canadian Citizenship Test Prep
الحجم ٢٥٫١ ميغابايت
الأسئلة بالإنجليزية والفرنسية
افتح اختبار وكمّله وشوف شاشة النتيجة"""


def find_apk():
    preferred = 'build/app/outputs/flutter-apk/app-release.apk'
    if os.path.exists(preferred):
        return preferred
    found = glob.glob('build/app/outputs/**/*.apk', recursive=True)
    return found[0] if found else None


def main():
    apk = find_apk()
    if not apk:
        print('No APK in build/; nothing to announce.')
        return 0
    sender = '.github/scripts/send_to_telegram.py'
    if not os.path.exists(sender):
        print('No .github/scripts/send_to_telegram.py in this repo; nothing to announce.')
        return 0
    if not os.environ.get('TELEGRAM_SESSION'):
        print('No TELEGRAM_SESSION set; skipping the announcement.')
        return 0
    subprocess.run([sys.executable, '-m', 'pip', 'install', '--quiet', 'telethon'], check=False)
    r = subprocess.run([sys.executable, sender, apk, CAPTION])
    if r.returncode != 0:
        print('send_to_telegram.py exited %d; the release itself is unaffected.' % r.returncode)
    return 0


if __name__ == '__main__':
    sys.exit(main())
