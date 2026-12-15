import json
from concurrent.futures import ThreadPoolExecutor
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

    def test_concurrent_appends_remain_verifiable(self):
        def write_one(index):
            return self.fabric.ingest(
                project="NEXUS", event_type="component.status", source="unit-test",
                author=f"worker-{index}", payload={"worker": index, "status": "passed"}
            )
        with ThreadPoolExecutor(max_workers=8) as pool:
            receipts = list(pool.map(write_one, range(24)))
        self.assertEqual(len({r["event_id"] for r in receipts}), 24)
        result = self.fabric.verify()
        self.assertTrue(result["valid"])
        self.assertEqual(result["events_verified"], 24)

    def test_query_filters_and_returns_newest_first(self):
        self.ingest(event_type="component.status", payload={"status": "one"})
        self.ingest(project="SCRIPTURES", event_type="archive.snapshot",
                    payload={"status": "two"})
        self.ingest(event_type="orchestration.receipt", payload={"status": "three"})
        result = self.fabric.query(project="NEXUS", limit=1)
        self.assertEqual(len(result), 1)
        self.assertEqual(result[0]["event_type"], "orchestration.receipt")
        self.assertEqual(result[0]["payload"]["status"], "three")

    def test_query_rejects_nonpositive_limit(self):
        with self.assertRaises(ValueError):
            self.fabric.query(limit=0)

if __name__ == "__main__":
    unittest.main()
