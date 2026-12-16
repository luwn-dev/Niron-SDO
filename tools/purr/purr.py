#!/usr/bin/env python3
"""Offline reference data CLI, not a production compiler dependency."""
import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("card", "anchors", "anchor", "examples"))
    parser.add_argument("topic", nargs="?")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    if args.command == "card":
        if args.topic:
            parser.error("card does not accept a topic")
        card = (ROOT / "card.txt").read_text(encoding="utf-8")
        if not args.json:
            print(card, end="")
            return 0
        items = [{"card": card}]
    elif args.command in ("anchors", "anchor"):
        items = json.loads((ROOT / "anchors.json").read_text(encoding="utf-8"))["items"]
        if args.command == "anchor":
            if not args.topic:
                parser.error("anchor requires a topic")
            items = [x for x in items if x["from"] == args.topic]
        elif args.topic:
            parser.error("anchors does not accept a topic")
    else:
        items = json.loads((ROOT / "examples.json").read_text(encoding="utf-8"))["items"]
        if args.topic:
            items = [x for x in items if x["id"] == args.topic]
    ok = bool(items)
    print(json.dumps({"tool":"niron-purr","version":"0.1","ok":ok,
                      "summary":"reference data only" if ok else "unknown topic","items":items},ensure_ascii=False))
    return 0 if ok else 2

if __name__ == "__main__":
    raise SystemExit(main())
