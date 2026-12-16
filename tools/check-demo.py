"""Check the demo translations against the strings collected from the story."""

import csv
import re
import sys
from pathlib import Path


def table(path):
    with open(path, encoding="utf-8", newline="") as source:
        reader = csv.DictReader(source)
        rows = list(reader)
        keyed = {row["Key"]: row for row in rows}
        if not rows or len(keyed) != len(rows):
            raise SystemExit(f"{path} is empty or contains duplicate keys")
        return reader.fieldnames, keyed


fields, expected = table(sys.argv[1])
columns, translations = table("example/strings.csv")
locales = {p.stem for p in Path("plugin/core/languages").glob("*.luau")} - {"en"}
if sorted(columns) != sorted([*fields, *locales]):
    raise SystemExit("Use one column per plugin language, with English in Source")
for label in ("Talk", "Captain", "Clerk"):
    key = "ui." + label.lower()
    if key in expected:
        raise SystemExit(f"{key} is reserved for the demo interface")
    expected[key] = {"Source": label}
if expected.keys() != translations.keys():
    raise SystemExit("The demo translation keys differ from the story and interface")
for key, original in expected.items():
    row = translations[key]
    if None in row or row["Source"] != original["Source"]:
        raise SystemExit(f"Check the fields and English source for {key}")
    arguments = sorted(re.findall(r"\{[^{}]*\}", original["Source"]))
    for locale in locales:
        text = row[locale] or ""
        if not text.strip() or sorted(re.findall(r"\{[^{}]*\}", text)) != arguments:
            raise SystemExit(f"Check the text and placeholders for {key} in {locale}")
print(f"{len(expected)} demo strings in {len(locales) + 1} languages.")
