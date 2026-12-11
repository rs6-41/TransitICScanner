#!/usr/bin/env python3
"""Regression tests for check_duplicate_files.py using synthetic paths only."""
from pathlib import Path
import importlib.util

script = Path(__file__).resolve().with_name('check_duplicate_files.py')
spec = importlib.util.spec_from_file_location('check_duplicate_files', script)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

# The copy that reached PR #179.
assert module.find_duplicates(['.github/workflows/ci.yml', '.github/workflows/ci 2.yml']) == [
    ('.github/workflows/ci 2.yml', '.github/workflows/ci.yml')
]
# Numbered names without an original next to them are intentional.
assert module.find_duplicates(['Assets/パス 4.png', 'Assets/グループ化.png', 'README 2.md']) == []
# The original must be in the same folder.
assert module.find_duplicates(['a/ci.yml', 'b/ci 2.yml']) == []
# Files without an extension and multi-digit copy numbers.
assert module.find_duplicates(['Makefile', 'Makefile 12']) == [('Makefile 12', 'Makefile')]
# "1" is not a copy number Finder/iCloud use, and a missing space is not a copy.
assert module.find_duplicates(['ci.yml', 'ci 1.yml', 'ci2.yml']) == []
# A duplicated folder is reported once, not per file inside it.
assert module.find_duplicates(['Docs/a.md', 'Docs 2/a.md', 'Docs 2/b.md']) == [('Docs 2', 'Docs')]
# Only the final extension is split off.
assert module.find_duplicates(['data.tar.gz', 'data.tar 2.gz']) == [('data.tar 2.gz', 'data.tar.gz')]

print('check_duplicate_files tests passed')
