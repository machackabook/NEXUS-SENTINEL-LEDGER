import json
import tempfile
import unittest
from pathlib import Path
from memory_fabric.client import MemoryFabric

class MemoryFabricTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.fabric = MemoryFabric(Path(self.tmp.name) / "memory")

    def tearDown(self):
        self.tmp.cleanup()

    def ingest(self, **overrides):
        args = dict(project="NEXUS", event_type="component.status",
                    source="unit-test", author="ci",
                    payload={"component": "core", "status": "passed"})
        args.update(overrides)
        return self.fabric.ingest(**args)

    def test_append_and_verify(self):
        self.ingest()
        self.ingest(event_type="orchestration.receipt")
        result = self.fabric.verify()
        self.assertTrue(result["valid"])
        self.assertEqual(result["events_verified"], 2)

    def test_duplicate_event_id_rejected(self):
        event_id = "12345678-1234-5678-1234-567812345678"
        self.ingest(event_id=event_id)
        with self.assertRaises(ValueError):
            self.ingest(event_id=event_id)

    def test_credential_like_payload_key_rejected(self):
        with self.assertRaises(ValueError):
            self.ingest(payload={"access_token": "not-allowed"})

    def test_tampering_detected(self):
        self.ingest()
        journal = self.fabric.journal
        event = json.loads(journal.read_text(encoding="utf-8"))
        event["payload"]["status"] = "tampered"
        journal.write_text(json.dumps(event) + "\n", encoding="utf-8")
        with self.assertRaises(ValueError):
            self.fabric.verify()

    def test_truncated_line_rejected(self):
        self.ingest()
        with self.fabric.journal.open("ab") as stream:
            stream.write(b'{"partial":')
        with self.assertRaises(ValueError):
            self.fabric.verify()

if __name__ == "__main__":
    unittest.main()
