# -*- coding: utf-8 -*-
"""Replaces plain English string literals with `context.l10n.<key>`.

A literal (or several adjacent literals that Dart joins together) is replaced
when its text equals an English message in the translation tables. Strings with
`$` interpolation are never touched; they are listed for manual migration.

Usage (from mobile/):
    python tool/migrate_strings.py --dry     # report only
    python tool/migrate_strings.py           # rewrite files
"""
import glob
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
from arb_part1 import T1  # noqa: E402
from arb_part2 import T2  # noqa: E402
from convlib import L10N, LIB, ensure_import  # noqa: E402

DRY = '--dry' in sys.argv

# English text -> keys. When several keys share the same English text, the
# first one wins unless a file-specific preference says otherwise.
BY_ENGLISH = {}
for table in (T1, T2):
    for key, (english, _urdu) in table.items():
        if '{' in english:
            continue
        BY_ENGLISH.setdefault(english, []).append(key)

# Phase A keys already in the ARB (not part of the tables above).
import json
with open(os.path.join(os.path.dirname(__file__), '..', 'lib', 'l10n', 'app_en.arb'), encoding='utf-8') as _f:
    for _key, _value in json.load(_f).items():
        if not _key.startswith('@') and '{' not in _value and _key in (
            'commonSkip', 'commonNext', 'commonGetStarted', 'commonContinue',
        ):
            BY_ENGLISH.setdefault(_value, []).append(_key)

# Original wording that the translation tables improved on.
ALIASES = {
    'Securely tunnelled': 'scanUploadSub',
    'CNIC Front recognized': 'scanDetectSub',
    'Scanning biometric data...': 'scanExtractSub',
    'Once your vote is submitted, it cannot be changed. It will be permanently recorded on the tamper-evident VoteChain ledger.': 'confirmWarning',
    'Please wait while your vote is securely recorded on the tamper-evident VoteChain ledger.': 'recordingBody',
    'Recording on the VoteChain ledger': 'recordingStepLedger',
    'Chaining your ballot to the previous receipt…': 'recordingCaption',
    'Click to capture or upload': 'cardTap',
    'Supported: JPG, PNG (Max 5MB)': 'cardSupported',
    'Our agents are validating your data integrity': 'tlWaitingSub',
    'Support: support@votechain.app (mock)': 'pendingSupportMail',
    'Uploading documents...': 'faceDoneUploading',
    'Submitting...': 'faceDoneSubmitting',
    'Liveness check in progress...': 'liveInProgress',
    'Capturing...': 'liveCapturing',
    'Ledger': 'confirmStepLedger',
    'CURRENT PROGRESS': 'faceProgressLabel',
    'Your CNIC photos and selfie are compressed on your device and sent over a secure connection for administrator review. They are never written to the blockchain.': 'facePrivacyNote',
    'Live Link Active': 'faceLiveLink',
}
for _english, _key in ALIASES.items():
    BY_ENGLISH.setdefault(_english, []).insert(0, _key)

PREFER = {
    'features/elections/presentation/pages/elections_list_page.dart': {
        'Elections': 'electionsTitle',
    },
    'features/elections/presentation/widgets/election_card.dart': {},
}

TARGETS = [
    'features/elections/presentation/pages/*.dart',
    'features/elections/presentation/widgets/*.dart',
    'features/verification/presentation/pages/*.dart',
    'features/verification/presentation/widgets/*.dart',
    'features/face_registration/presentation/pages/*.dart',
    'features/face_registration/presentation/widgets/*.dart',
    'shared/widgets/*.dart',
]
SKIP = {
    'shared/widgets/votechain_language_sheet.dart',
}


def lex_strings(text):
    """Yield (start, end, content, raw_ok) for every string literal."""
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if text.startswith('//', i):
            j = text.find('\n', i)
            i = n if j == -1 else j
            continue
        if text.startswith('/*', i):
            j = text.find('*/', i)
            i = n if j == -1 else j + 2
            continue
        if ch in '\'"':
            # raw / triple-quoted strings are left alone
            if text.startswith(ch * 3, i):
                j = text.find(ch * 3, i + 3)
                i = n if j == -1 else j + 3
                continue
            raw = i > 0 and text[i - 1] == 'r'
            j = i + 1
            buf = []
            while j < n and text[j] != ch:
                if text[j] == '\\' and not raw and j + 1 < n:
                    nxt = text[j + 1]
                    buf.append({'n': '\n', 't': '\t'}.get(nxt, nxt))
                    j += 2
                    continue
                buf.append(text[j])
                j += 1
            content = ''.join(buf)
            yield i, j + 1, content, ('$' not in content and not raw)
            i = j + 1
            continue
        i += 1


def group_adjacent(text, literals):
    """Merge literals separated only by whitespace into one concatenation."""
    groups = []
    for lit in literals:
        if groups:
            prev = groups[-1]
            between = text[prev[-1][1]:lit[0]]
            if between.strip() == '' and prev[-1][3] and lit[3]:
                prev.append(lit)
                continue
        groups.append([lit])
    return groups


def migrate(path):
    with open(LIB + path, encoding='utf-8') as f:
        text = f.read()

    literals = list(lex_strings(text))
    groups = group_adjacent(text, literals)
    prefer = PREFER.get(path, {})
    edits = []
    leftovers = []

    for group in groups:
        if not all(item[3] for item in group):
            joined = ''.join(item[2] for item in group)
            if re.search(r'[A-Za-z]{3,}', joined) and ' ' in joined:
                leftovers.append(joined)
            continue
        joined = ''.join(item[2] for item in group)
        keys = BY_ENGLISH.get(joined)
        if not keys:
            if re.search(r'[A-Za-z]{3,}', joined) and ' ' in joined and not joined.startswith('package:'):
                leftovers.append(joined)
            elif joined[:1].isupper() and len(joined) > 3 and joined.isalpha():
                leftovers.append(joined)
            continue
        key = prefer.get(joined, keys[0])
        edits.append((group[0][0], group[-1][1], f'context.l10n.{key}'))

    if not edits:
        return 0, leftovers

    for start, end, replacement in sorted(edits, reverse=True):
        text = text[:start] + replacement + text[end:]
    text = ensure_import(text, path, L10N)

    if not DRY:
        with open(LIB + path, 'w', encoding='utf-8') as f:
            f.write(text)
    return len(edits), leftovers


def main():
    total = 0
    for pattern in TARGETS:
        for full in sorted(glob.glob(LIB + pattern)):
            path = os.path.relpath(full, LIB).replace('\\', '/')
            if path in SKIP:
                continue
            count, leftovers = migrate(path)
            total += count
            if count or leftovers:
                print(f'{path}: {count} replaced')
                for item in leftovers:
                    print('    TODO:', item[:100].replace('\n', ' '))
    print('total replaced:', total, '(dry run)' if DRY else '')


if __name__ == '__main__':
    main()
