import csv
import io
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import generate_learning_resources as generator


class StudyResourceTests(unittest.TestCase):
    def test_exports_cover_canonical_ids(self):
        catalog = generator.load(generator.CATALOG)
        expected = [entry["id"] for entry in catalog["vocabulary"]]
        files = generator.generate()
        rows = list(csv.DictReader(io.StringIO(files["downloads/wortopia-a1-vocabulary.csv"])))
        flashcards = list(csv.reader(io.StringIO(files["downloads/wortopia-a1-flashcards.tsv"]), delimiter="\t"))
        self.assertEqual([row["id"] for row in rows], expected)
        self.assertEqual([row[2] for row in flashcards], expected)
        self.assertTrue(any("Ä" in row["display_german"] or "ä" in row["display_german"] for row in rows))
        self.assertEqual(len([name for name in files if name.startswith("vocabulary/")]), 26)
        self.assertEqual(len([name for name in files if name.startswith("chapters/")]), 10)

    def test_invalid_catalogs_fail(self):
        for field, value in [("id", "a1-01-001"), ("english", ""), ("topic", "unknown")]:
            with self.subTest(field=field), tempfile.TemporaryDirectory() as folder:
                catalog = generator.load(generator.CATALOG)
                catalog["vocabulary"][1][field] = value
                source = Path(folder) / "catalog.json"
                source.write_text(json.dumps(catalog), encoding="utf-8")
                with patch.object(generator, "CATALOG", source):
                    with self.assertRaises(ValueError):
                        generator.generate()

    def test_generated_links(self):
        import re
        files = generator.generate()
        links = re.findall(r"\]\(([^)]+)\)", files["README.md"])
        self.assertTrue(links)
        self.assertTrue(all(link in files for link in links))


if __name__ == "__main__":
    unittest.main()
