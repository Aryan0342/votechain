# -*- coding: utf-8 -*-
"""Writes lib/l10n/app_en.arb and app_ur.arb from the translation tables.

Run from the mobile/ folder:  python tool/build_arb.py
Then:                          flutter gen-l10n

The tables live in tool/arb_part*.py so that English and Urdu are always
edited side by side and the two ARB files can never drift apart.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))

from arb_part1 import PLACEHOLDERS, T1  # noqa: E402
from arb_part2 import PLACEHOLDERS2, T2  # noqa: E402

BASE = os.path.join(os.path.dirname(__file__), '..', 'lib', 'l10n')


def load(name):
    with open(os.path.join(BASE, name), encoding='utf-8') as f:
        data = json.load(f)
    return {k: v for k, v in data.items() if not k.startswith('@')}


def main():
    en = load('app_en.arb')
    ur = load('app_ur.arb')
    placeholders = {**PLACEHOLDERS, **PLACEHOLDERS2}

    for table in (T1, T2):
        for key, (english, urdu) in table.items():
            en[key] = english
            ur[key] = urdu

    assert set(en) == set(ur), set(en) ^ set(ur)

    out_en = {'@@locale': 'en'}
    out_ur = {'@@locale': 'ur'}
    for key in en:
        if key == '@@locale':
            continue
        out_en[key] = en[key]
        out_ur[key] = ur[key]
        if key in placeholders:
            out_en['@' + key] = {
                'placeholders': {
                    name: {'type': kind} for name, kind in placeholders[key].items()
                }
            }

    for name, data in (('app_en.arb', out_en), ('app_ur.arb', out_ur)):
        with open(os.path.join(BASE, name), 'w', encoding='utf-8') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
            f.write('\n')
    print(f'{len(en) - 1} messages written')


if __name__ == '__main__':
    main()
