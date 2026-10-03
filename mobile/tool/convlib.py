# -*- coding: utf-8 -*-
"""Small helpers for the one-off string migration scripts."""
import os
import re

LIB = 'C:/VoteChain/votechain/mobile/lib/'


def read(path):
    with open(LIB + path, encoding='utf-8') as f:
        return f.read()


def write(path, text):
    with open(LIB + path, 'w', encoding='utf-8') as f:
        f.write(text)


def sub(text, old, new, count=1):
    """Replace `old` with `new`; fail loudly if `old` is not there."""
    if old not in text:
        raise SystemExit('NOT FOUND: ' + old[:90].replace('\n', '\\n'))
    return text.replace(old, new, count)


def ensure_import(text, path, target):
    """Add `import '<relative path to lib/target>';` once, after the imports."""
    here = os.path.dirname(path)
    rel = os.path.relpath(target, here or '.').replace('\\', '/')
    line = f"import '{rel}';"
    if line in text:
        return text
    imports = list(re.finditer(r"^import [^\n]+;\n", text, re.M))
    if not imports:
        return line + '\n' + text
    last = imports[-1]
    return text[: last.end()] + line + '\n' + text[last.end():]


L10N = 'l10n/l10n.dart'
ERRORS = 'l10n/error_messages.dart'
