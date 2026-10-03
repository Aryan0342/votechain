# -*- coding: utf-8 -*-
"""Writes docs/URDU_TRANSLATIONS.md: every message in English and Urdu side by
side, so a native Urdu speaker can review the wording.

Run from the mobile/ folder:  python tool/translation_review.py
"""
import json
import os

BASE = os.path.join(os.path.dirname(__file__), '..', 'lib', 'l10n')
OUT = os.path.join(
    os.path.dirname(__file__), '..', '..', 'docs', 'URDU_TRANSLATIONS.md'
)
PIPE = chr(92) + '|'  # an escaped pipe, so it does not end a table cell


def load(name):
    with open(os.path.join(BASE, name), encoding='utf-8') as f:
        return json.load(f)


en, ur = load('app_en.arb'), load('app_ur.arb')
groups = [
    ('Splash, language and onboarding', ('splash', 'common', 'language', 'onboarding', 'app')),
    ('Login, register, forgot password', ('login', 'identifier', 'password', 'remember', 'forgot', 'noAccount', 'register', 'fullName', 'email', 'phone', 'confirmPassword', 'haveAccount', 'send', 'backTo', 'reset', 'securityFooter', 'step')),
    ('Error messages', ('err',)),
    ('Home', ('home',)),
    ('Elections, ballot, receipt, results', ('elections', 'filter', 'phase', 'badge', 'election', 'duration', 'action', 'details', 'rule', 'candidate', 'ballot', 'confirm', 'recording', 'receipt', 'results')),
    ('Identity verification', ('verify', 'upload', 'card', 'scan', 'review', 'field', 'pending', 'tl')),
    ('Face registration and liveness', ('face', 'live')),
]


def group_of(key):
    for title, prefixes in groups:
        if any(key.startswith(prefix) for prefix in prefixes):
            return title
    return 'Other'


def cell(text):
    return text.replace('|', PIPE).replace(chr(10), ' ')


rows = {}
for key, value in en.items():
    if key.startswith('@'):
        continue
    rows.setdefault(group_of(key), []).append((key, value, ur[key]))

lines = [
    '# Urdu translations for review',
    '',
    'Generated from `mobile/lib/l10n/app_en.arb` and `app_ur.arb` by',
    '`mobile/tool/translation_review.py`. To change a wording, edit the Urdu text in',
    '`mobile/tool/arb_part1.py` / `arb_part2.py` and run `python tool/build_arb.py`.',
    '',
    '`{name}`-style words are filled in by the app (a name, a number or a date).',
    '',
]
for title, _ in groups + [('Other', ())]:
    if title not in rows:
        continue
    lines += ['## ' + title, '', '| Key | English | اردو |', '|---|---|---|']
    for key, english, urdu in rows[title]:
        lines.append('| `' + key + '` | ' + cell(english) + ' | ' + cell(urdu) + ' |')
    lines.append('')

os.makedirs(os.path.dirname(OUT), exist_ok=True)
with open(OUT, 'w', encoding='utf-8') as f:
    f.write(chr(10).join(lines))
print('wrote', os.path.normpath(OUT), sum(len(v) for v in rows.values()), 'messages')
