#!/usr/bin/env python3
"""Fail if any String Catalog key lacks a translation for a supported language.

Supported languages are read from CFBundleLocalizations in App/Resources/Info.plist,
the single source of truth. Run from the repository root:  python3 scripts/check_localizations.py
"""
import json
import plistlib
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
INFO_PLIST = ROOT / "App" / "Resources" / "Info.plist"
SKIPPED_DIRS = {".build", ".swiftpm", "DerivedData", "design"}


def supported_languages() -> list[str]:
    with INFO_PLIST.open("rb") as handle:
        return plistlib.load(handle)["CFBundleLocalizations"]


def catalogs() -> list[Path]:
    return sorted(
        path for path in ROOT.rglob("*.xcstrings")
        if not SKIPPED_DIRS.intersection(path.relative_to(ROOT).parts)
    )


def is_translated(localization: dict) -> bool:
    unit = localization.get("stringUnit")
    if unit is not None:
        return unit.get("state") == "translated" and bool(unit.get("value"))
    # Plural / device variations: every variant must be translated.
    variations = localization.get("variations", {})
    variants = [v for group in variations.values() for v in group.values()]
    return bool(variants) and all(is_translated(v) for v in variants)


def missing_translations(catalog: Path, languages: list[str]) -> list[str]:
    strings = json.loads(catalog.read_text(encoding="utf-8")).get("strings", {})
    problems = []
    for key, entry in strings.items():
        if entry.get("shouldTranslate") is False:
            continue
        localizations = entry.get("localizations", {})
        for language in languages:
            if not is_translated(localizations.get(language, {})):
                problems.append(f"{catalog.relative_to(ROOT)}: '{key}' has no '{language}' translation")
    return problems


def main() -> int:
    languages = supported_languages()
    problems = [p for catalog in catalogs() for p in missing_translations(catalog, languages)]
    for problem in problems:
        print(problem, file=sys.stderr)
    if problems:
        print(f"{len(problems)} missing translation(s) for {', '.join(languages)}", file=sys.stderr)
        return 1
    print(f"All String Catalog keys are translated for: {', '.join(languages)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
