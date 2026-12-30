#!/usr/bin/env python3
"""Confere a versão da API, do web e do changelog e extrai as notas da release."""

from __future__ import annotations

import argparse
import json
import re
import sys
import tomllib
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CATEGORIES = r"^### (Added|Changed|Deprecated|Removed|Fixed|Security)\s*$"


def extract(version: str, root: Path = ROOT) -> str:
    if not re.fullmatch(r"v(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)", version):
        raise ValueError("Versão inválida. Use vMAJOR.MINOR.PATCH, por exemplo v0.1.0.")
    plain = version[1:]

    pyproject = tomllib.loads((root / "apps/api/pyproject.toml").read_text(encoding="utf-8"))
    package = json.loads((root / "apps/web/package.json").read_text(encoding="utf-8"))
    declared = {
        "apps/api/pyproject.toml": pyproject["project"]["version"],
        "apps/web/package.json": package["version"],
    }
    for file, found in declared.items():
        if found != plain:
            raise ValueError(f"{file} informa {found}; esperado {plain}.")

    changelog = (root / "CHANGELOG.md").read_text(encoding="utf-8")
    changelog = re.sub(r"^\[[^\]]+\]: \S+\s*$", "", changelog, flags=re.M)
    sections = re.split(r"^## ", changelog, flags=re.M)[1:]
    matching = [section for section in sections if section.startswith(f"[{plain}]")]
    if len(matching) != 1:
        raise ValueError(f"CHANGELOG.md precisa de uma seção única ## [{plain}] - AAAA-MM-DD.")

    header, _, body = matching[0].partition("\n")
    released = re.fullmatch(rf"\[{re.escape(plain)}\] - (\d{{4}}-\d{{2}}-\d{{2}})\s*", header)
    if not released:
        raise ValueError("A seção da versão precisa de uma data no formato AAAA-MM-DD.")
    date.fromisoformat(released.group(1))
    if not re.search(CATEGORIES, body, re.M) or not re.search(r"^- \S", body, re.M):
        raise ValueError("A seção da versão precisa de uma categoria com pelo menos um item.")
    return body.strip() + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", required=True, help="Ex.: v0.1.0")
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    try:
        args.output.write_text(extract(args.version), encoding="utf-8")
    except (ValueError, KeyError, FileNotFoundError) as error:
        print(f"ERRO: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
