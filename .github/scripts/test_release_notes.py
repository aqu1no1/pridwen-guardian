import json
import tempfile
import unittest
from pathlib import Path

from release_notes import extract

SECTION = "## [0.1.0] - 2027-01-10\n\n### Added\n\n- Primeira versão.\n"


class ExtractTest(unittest.TestCase):
    def setUp(self) -> None:
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        (self.root / "apps/api").mkdir(parents=True)
        (self.root / "apps/web").mkdir(parents=True)
        self.write(SECTION)

    def write(self, changelog: str, api: str = "0.1.0", web: str = "0.1.0") -> None:
        (self.root / "apps/api/pyproject.toml").write_text(f'[project]\nversion = "{api}"\n')
        (self.root / "apps/web/package.json").write_text(json.dumps({"version": web}))
        (self.root / "CHANGELOG.md").write_text(f"# Changelog\n\n{changelog}")

    def test_returns_only_the_requested_section(self) -> None:
        self.write(f"## [Unreleased]\n\n- Futuro.\n\n{SECTION}\n[0.1.0]: https://example.com\n")
        self.assertEqual(extract("v0.1.0", self.root), "### Added\n\n- Primeira versão.\n")

    def test_rejects_invalid_releases(self) -> None:
        cases = {
            "sem data": (SECTION.replace(" - 2027-01-10", ""), "0.1.0", "0.1.0"),
            "data inexistente": (SECTION.replace("01-10", "13-40"), "0.1.0", "0.1.0"),
            "sem itens": (SECTION.replace("- Primeira versão.", ""), "0.1.0", "0.1.0"),
            "só unreleased": ("## [Unreleased]\n", "0.1.0", "0.1.0"),
            "api diferente": (SECTION, "0.2.0", "0.1.0"),
            "web diferente": (SECTION, "0.1.0", "0.2.0"),
        }
        for name, (changelog, api, web) in cases.items():
            with self.subTest(name):
                self.write(changelog, api, web)
                with self.assertRaises(ValueError):
                    extract("v0.1.0", self.root)

    def test_rejects_invalid_version(self) -> None:
        for version in ("0.1.0", "v0.1", "v01.0.0"):
            with self.subTest(version), self.assertRaises(ValueError):
                extract(version, self.root)


if __name__ == "__main__":
    unittest.main()
