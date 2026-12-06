"""Sync the three cross-floor films and their cut sheet into the Godot project."""

import argparse
import filecmp
import json
import os
import shutil
import sys
import tempfile
from pathlib import Path


PROJECT = Path(__file__).resolve().parents[1]
SOURCE = PROJECT.parent / "art/cutscenes/shorts"
DESTINATION = PROJECT / "assets/narrative/shorts"


def sync(check=False):
    board = Path("storyboard.json")
    files = []
    for reel in json.loads((SOURCE / board).read_text(encoding="utf-8"))["reels"]:
        path = Path(reel["video"])
        if path.parent != Path("films") or path.suffix != ".ogv":
            raise ValueError(f"Invalid cutscene video path: {path}")
        if not (SOURCE / path).is_file():
            raise FileNotFoundError(SOURCE / path)
        files.append(path)
    files.append(board)

    changed = 0
    for path in files:
        source, target = SOURCE / path, DESTINATION / path
        if target.is_file() and filecmp.cmp(source, target, shallow=False):
            continue
        changed += 1
        if check:
            print(f"Missing or different: {target.relative_to(PROJECT)}", file=sys.stderr)
            continue
        target.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=target.parent, suffix=".tmp", delete=False) as temp:
            temporary = Path(temp.name)
        try:
            shutil.copyfile(source, temporary)
            os.replace(temporary, target)
        finally:
            temporary.unlink(missing_ok=True)
    print(f"{len(files)} cutscene files; {changed} {'out of sync' if check else 'updated'}.")
    return changed


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="report differences without writing")
    args = parser.parse_args()
    try:
        changed = sync(args.check)
    except (OSError, ValueError, KeyError) as error:
        parser.exit(1, f"{error}\n")
    sys.exit(1 if args.check and changed else 0)
