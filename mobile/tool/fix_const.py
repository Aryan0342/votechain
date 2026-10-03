"""Removes `const` keywords that stop compiling once a widget gets a runtime
value (for example a translated string).

Usage: python tool/fix_const.py   (run from the mobile/ folder)

It runs `flutter analyze`, finds const-related errors, removes the nearest
enclosing `const` keyword for each one, and repeats until none are left.
"""
import re
import subprocess
import sys

ERROR_CODES = (
    'const_with_non_constant_argument',
    'invalid_constant',
    'non_constant_list_element',
    'non_constant_map_element',
    'const_initialized_with_non_constant_value',
    'const_eval_method_invocation',
    'const_eval_type_bool_int_string',
    'non_constant_default_value',
    'invalid_use_of_visible_for_testing_member',
)
LINE = re.compile(r'^\s*error\s+[-•]\s+.*\s+[-•]\s+(lib[/\\][^:]+):(\d+):(\d+)\s+[-•]\s+(\w+)\s*$')
OPEN = '([{'
CLOSE = ')]}'


def matching_close(text, open_index):
    depth = 0
    i = open_index
    in_str = None
    while i < len(text):
        ch = text[i]
        if in_str:
            if ch == '\\':
                i += 2
                continue
            if ch == in_str:
                in_str = None
        else:
            if ch in '\'"':
                in_str = ch
            elif ch in OPEN:
                depth += 1
            elif ch in CLOSE:
                depth -= 1
                if depth == 0:
                    return i
        i += 1
    return len(text)


def enclosing_const(text, offset):
    """Index of the nearest `const` whose expression contains `offset`."""
    for match in reversed(list(re.finditer(r'\bconst\b', text[:offset]))):
        start = match.start()
        opener = re.search(r'[(\[{]', text[match.end():])
        if not opener:
            continue
        open_index = match.end() + opener.start()
        if matching_close(text, open_index) >= offset:
            return start
    return None


def analyze():
    result = subprocess.run(
        ['flutter', 'analyze', '--no-pub', 'lib'],
        capture_output=True,
        text=True,
        shell=sys.platform == 'win32',
    )
    return result.stdout + result.stderr


def main():
    for round_number in range(1, 40):
        output = analyze()
        fixes = {}
        for raw in output.splitlines():
            m = LINE.match(raw)
            if m and m.group(4) in ERROR_CODES:
                path = m.group(1).replace(chr(92), '/')
                line, col = int(m.group(2)), int(m.group(3))
                fixes.setdefault(path, []).append((line, col))

        if not fixes:
            print(f'round {round_number}: no const errors left')
            print('\n'.join(l for l in output.splitlines() if ' error ' in l)[:3000])
            return

        for path, positions in fixes.items():
            with open(path, encoding='utf-8') as f:
                text = f.read()
            lines = text.split('\n')
            starts = [0]
            for l in lines:
                starts.append(starts[-1] + len(l) + 1)

            removals = set()
            for line, col in positions:
                offset = starts[line - 1] + col - 1
                index = enclosing_const(text, offset)
                if index is not None:
                    removals.add(index)

            for index in sorted(removals, reverse=True):
                end = index + len('const')
                while end < len(text) and text[end] == ' ':
                    end += 1
                text = text[:index] + text[end:]

            with open(path, 'w', encoding='utf-8') as f:
                f.write(text)
            print(f'round {round_number}: {path}: removed {len(removals)} const')


if __name__ == '__main__':
    main()
