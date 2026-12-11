#!/usr/bin/env python3
"""Reject copies that iCloud Drive / Finder create next to an existing tracked file.

iCloud and Finder name a conflicting copy "<name> <n><ext>" (e.g. "ci 2.yml") in the
same folder as the original. A tracked path is reported only when the path without
the " <n>" suffix is also tracked, so intentional names such as "パス 4.png" pass.
Folders are checked the same way ("Foo 2/" next to "Foo/").
"""
from pathlib import PurePosixPath
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[3]
COPY_SUFFIX = re.compile(r'^(?P<stem>.+) (?P<number>[2-9]|[1-9]\d+)$')


def original_name(name):
    """Return the name without an iCloud/Finder copy number, or None."""
    path = PurePosixPath(name)
    # Folders and files without an extension keep the number at the end of the name.
    stem, suffix = (path.stem, path.suffix) if path.suffix else (name, '')
    match = COPY_SUFFIX.match(stem)
    return match['stem'] + suffix if match else None


def find_duplicates(paths):
    """Return (copy, original) pairs whose original sits in the same folder."""
    entries = set()
    for path in paths:
        parts = PurePosixPath(path).parts
        entries.update(PurePosixPath(*parts[:index]).as_posix() for index in range(1, len(parts) + 1))
    duplicates = []
    for entry in sorted(entries):
        path = PurePosixPath(entry)
        original = original_name(path.name)
        if original and (path.parent / original).as_posix() in entries:
            duplicates.append((entry, (path.parent / original).as_posix()))
    # A duplicated folder already explains every file inside it.
    return [pair for pair in duplicates if not any(pair[0].startswith(other + '/') for other, _ in duplicates)]


def tracked_paths():
    output = subprocess.run(
        ['git', 'ls-files', '-z', '--cached', '--others', '--exclude-standard'],
        cwd=ROOT,
        check=True,
        capture_output=True,
    ).stdout
    return [path for path in output.decode().split('\0') if path and (ROOT / path).exists()]


def main():
    duplicates = find_duplicates(tracked_paths())
    for copy, original in duplicates:
        print(f'{copy}: duplicate of {original} (iCloud/Finder copy?)')
    if duplicates:
        print('Remove the copies or rename them if they are intentional.')
        return 1
    print('No duplicate copies found.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
