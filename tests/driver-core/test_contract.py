#!/usr/bin/env python3
"""Guard the Linux 7.5 Driver Core integration safety/evidence contract."""
from pathlib import Path
import unittest

DOC = Path(__file__).resolve().parents[2] / "docs/integrations/driver-core.md"


class DriverCoreContractTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.text = DOC.read_text(encoding="utf-8")
        cls.normalized = cls.text.casefold()

    def test_evidence_provenance_is_explicit(self):
        for phrase in ("source commit", "config digest", "artifact sha-256"):
            with self.subTest(phrase=phrase):
                self.assertIn(phrase, self.normalized)

    def test_override_taint_and_unknown_states_are_distinct(self):
        for phrase in ("driver_override", "allow_driver_override", "taint", "indeterminate"):
            with self.subTest(phrase=phrase):
                self.assertIn(phrase, self.normalized)

    def test_device_mutation_is_prohibited(self):
        for phrase in ("sriov_numvfs", "vfio", "bdfs", "independent review"):
            with self.subTest(phrase=phrase):
                self.assertIn(phrase, self.normalized)


if __name__ == "__main__":
    unittest.main(verbosity=2)
