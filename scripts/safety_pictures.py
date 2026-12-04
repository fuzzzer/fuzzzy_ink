#!/usr/bin/env python3
"""Generates the safety-picture set the app looks pictures up in.

The core answers 4 indices (0..255) per chat (PROTOCOL.md section 5.2); the app
shows the drawing and the name of each index. This script writes
`lib/src/fuzzzy_ink/ui/widgets/safety/safety_picture_set.dart`: 256 entries in
index order, each an English name and, once the drawing exists, its asset path.

    python3 scripts/safety_pictures.py                 # placeholders only
    python3 scripts/safety_pictures.py --set <folder>  # from the design set
    python3 scripts/safety_pictures.py --set <folder> --ka <folder>/names-ka.json

`<folder>` is the design set (in HQ: work/fuzzzy-ink-pictures-acceptance-20261204/set):
- `svg/<NNN>-<name>.svg`: the drawings. NNN is the position in the fixed order,
  000..255 or 001..256 (both accepted; 001..256 is shifted down by one). Each
  file is copied to `assets/safety_pictures/<NNN index>-<name>.svg`, and the name
  comes from the file name (dashes become spaces). Every run first empties that
  folder, so a run without `--set` puts everything back to placeholders.
- `subjects-final.md`: the fixed order of names, used where no drawing exists
  yet. Numbered lines (`1. cat`, `001 cat`, `| 1 | cat |`) are read; anything
  else is ignored.

An index with neither stays a placeholder ("Picture 1" .. "Picture 256"). The
order is part of what both phones show: never reorder a published set (a new
order is a new safety-pictures version in the core).

`--ka <json>` adds the Georgian names, which come through the language room:
`{"000": "...", ..., "255": "..."}`, one name per index, all distinct, in
Georgian letters only (Mkhedruli; Georgian has no capitals, so the app shows
them exactly as given). They go into `safetyPictureNamesKa`; without `--ka`
that map is empty and every index falls back to the English name.
"""

import argparse
import json
import re
import shutil
import sys
from pathlib import Path

COUNT = 256
REPO = Path(__file__).resolve().parent.parent
OUT_DART = REPO / "lib/src/fuzzzy_ink/ui/widgets/safety/safety_picture_set.dart"
ASSET_DIR = REPO / "assets/safety_pictures"
NAME_OK = re.compile(r"^[A-Za-z][A-Za-z ]{0,30}$")
NAME_KA_OK = re.compile(r"^[\u10D0-\u10FF][\u10D0-\u10FF \-]{0,30}$")


def read_numbered(lines):
    """`{number: name}` from numbered list or table lines."""
    found = {}
    pattern = re.compile(r"^\s*\|?\s*(\d{1,3})\s*[.)|:\-]?\s*\|?\s*([A-Za-z][A-Za-z \-]*?)\s*\|?\s*$")
    for line in lines:
        match = pattern.match(line)
        if match:
            found[int(match.group(1))] = match.group(2).replace("-", " ").strip()
    return found


def to_index(numbers):
    """Maps 000..255 or 001..256 numbering onto indices 0..255."""
    if not numbers:
        return 0
    if min(numbers) >= 1 and max(numbers) == COUNT:
        return -1
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--set", type=Path, help="the design set folder")
    parser.add_argument("--ka", type=Path, help="Georgian names (names-ka.json)")
    args = parser.parse_args()

    names = [None] * COUNT
    assets = [None] * COUNT

    # Start from an empty asset folder so a renamed or removed drawing never
    # stays bundled. The folder itself stays (pubspec lists it).
    ASSET_DIR.mkdir(parents=True, exist_ok=True)
    for stale in ASSET_DIR.glob("*.svg"):
        stale.unlink()

    if args.set:
        subjects = args.set / "subjects-final.md"
        if subjects.is_file():
            numbered = read_numbered(subjects.read_text(encoding="utf-8").splitlines())
            shift = to_index(numbered.keys())
            for number, name in numbered.items():
                index = number + shift
                if 0 <= index < COUNT:
                    names[index] = name

        svg_dir = args.set / "svg"
        files = sorted(svg_dir.glob("*.svg")) if svg_dir.is_dir() else []
        parsed = {}
        for path in files:
            match = re.match(r"^(\d{3})-([a-z0-9\-]+)$", path.stem)
            if not match:
                sys.exit(f"unexpected drawing file name: {path.name}")
            parsed[int(match.group(1))] = (path, match.group(2).replace("-", " "))
        shift = to_index(parsed.keys())
        for number, (path, name) in parsed.items():
            index = number + shift
            if not 0 <= index < COUNT:
                sys.exit(f"drawing number out of range: {path.name}")
            target = ASSET_DIR / f"{index:03d}-{path.stem.split('-', 1)[1]}.svg"
            shutil.copyfile(path, target)
            assets[index] = target.relative_to(REPO).as_posix()
            names[index] = name

    for index, name in enumerate(names):
        if name is not None and not NAME_OK.match(name):
            sys.exit(f"name {index} is not a plain English word: {name!r}")
    if len({n for n in names if n is not None}) != sum(n is not None for n in names):
        sys.exit("two pictures share a name")

    names_ka = {}
    if args.ka:
        raw = json.loads(args.ka.read_text(encoding="utf-8"))
        for key, name in raw.items():
            if not re.fullmatch(r"\d{3}", key) or not 0 <= int(key) < COUNT:
                sys.exit(f"Georgian name key out of range: {key!r}")
            name = name.strip()
            if not NAME_KA_OK.match(name):
                sys.exit(f"Georgian name {key} is not plain Georgian: {name!r}")
            names_ka[int(key)] = name
        if len(names_ka) != COUNT:
            sys.exit(f"Georgian names cover {len(names_ka)} of {COUNT} pictures")
        if len(set(names_ka.values())) != COUNT:
            sys.exit("two pictures share a Georgian name")

    entries = []
    for index in range(COUNT):
        name = names[index] or f"Picture {index + 1}"
        asset = f", asset: '{assets[index]}'" if assets[index] else ""
        line = f"  SafetyPictureEntry(name: '{name}'{asset}),"
        if len(line) > 80:  # laid out the way `dart format` does (CI checks it)
            line = (
                "  SafetyPictureEntry(\n"
                f"    name: '{name}',\n"
                f"    asset: '{assets[index]}',\n"
                "  ),"
            )
        entries.append(line)

    ka_entries = [f"  {index}: '{names_ka[index]}'," for index in sorted(names_ka)]
    ka_body = ("\n" + "\n".join(ka_entries) + "\n") if ka_entries else ""

    drawn = sum(a is not None for a in assets)
    named = sum(n is not None for n in names)
    OUT_DART.write_text(
        "// Generated by scripts/safety_pictures.py — do not edit by hand.\n"
        f"// {named} of {COUNT} names from the design set, {drawn} drawings, "
        f"{len(names_ka)} Georgian names.\n"
        "\n"
        "part of 'safety_pictures.dart';\n"
        "\n"
        "/// The 256 pictures in index order (PROTOCOL.md section 5.2): index i is\n"
        "/// the drawing and English name for a core picture index i.\n"
        "const safetyPictureSet = <SafetyPictureEntry>[\n"
        + "\n".join(entries)
        + "\n];\n"
        "\n"
        "/// Georgian names by index, from the language room. Shown exactly as\n"
        "/// written: Georgian has no capitals, so never upper- or title-case them.\n"
        "/// An index missing here falls back to the English name.\n"
        f"const safetyPictureNamesKa = <int, String>{{{ka_body}}};\n",
        encoding="utf-8",
    )
    print(
        f"wrote {OUT_DART.relative_to(REPO)}: {named} names, {drawn} drawings, "
        f"{len(names_ka)} Georgian names"
    )


if __name__ == "__main__":
    main()
