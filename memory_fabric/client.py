#!/usr/bin/env python3
"""GAIA Memory Fabric local event journal; Python standard library only."""
from __future__ import annotations
import argparse, hashlib, json, os, uuid
from contextlib import contextmanager
from datetime import datetime, timezone
from pathlib import Path

GENESIS = "0" * 64
SCHEMA = "GAIA_MEMORY_EVENT_V1"

def utc_now():
    return datetime.now(timezone.utc).isoformat(timespec="microseconds").replace("+00:00", "Z")

def canonical(value):
    return json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode("utf-8")

def sha256(value):
    return hashlib.sha256(canonical(value)).hexdigest()

@contextmanager
def exclusive_lock(lock_path: Path):
    lock_path.parent.mkdir(parents=True, exist_ok=True)
    with lock_path.open("a+b") as handle:
        if os.name == "nt":
            import msvcrt
            if os.fstat(handle.fileno()).st_size == 0:
                handle.write(b"0")
                handle.flush()
                os.fsync(handle.fileno())
            handle.seek(0)
            msvcrt.locking(handle.fileno(), msvcrt.LK_LOCK, 1)
            try:
                yield
            finally:
                handle.seek(0)
                msvcrt.locking(handle.fileno(), msvcrt.LK_UNLCK, 1)
        else:
            import fcntl
            fcntl.flock(handle.fileno(), fcntl.LOCK_EX)
            try:
                yield
            finally:
                fcntl.flock(handle.fileno(), fcntl.LOCK_UN)

class MemoryFabric:
    def __init__(self, root):
        self.root = Path(root)
        self.root.mkdir(parents=True, exist_ok=True)
        self.journal = self.root / "events.jsonl"
        self.lock = self.root / ".events.lock"
        self.journal.touch(exist_ok=True)

    def _verify_unlocked(self):
        previous, count, seen = GENESIS, 0, set()
        with self.journal.open("rb") as stream:
            for line_no, raw in enumerate(stream, 1):
                if not raw.endswith(b"\n"):
                    raise ValueError(f"line {line_no}: incomplete journal line")
                event = json.loads(raw)
                stored = event.pop("event_hash", None)
                if event.get("schema") != SCHEMA:
                    raise ValueError(f"line {line_no}: schema mismatch")
                if event.get("sequence") != count + 1:
                    raise ValueError(f"line {line_no}: sequence mismatch")
                if event.get("previous_hash") != previous:
                    raise ValueError(f"line {line_no}: previous hash mismatch")
                if event.get("event_id") in seen:
                    raise ValueError(f"line {line_no}: duplicate event_id")
                if sha256(event) != stored:
                    raise ValueError(f"line {line_no}: event hash mismatch")
                previous, count = stored, count + 1
                seen.add(event["event_id"])
        return {"valid": True, "events_verified": count, "last_hash": previous}

    def verify(self):
        # Serialize readers with writers so verification never observes a partial append.
        with exclusive_lock(self.lock):
            return self._verify_unlocked()

    def query(self, project=None, event_type=None, source=None, event_id=None, since=None, limit=100):
        """Return verified matching events, newest first within the selected limit."""
        if not isinstance(limit, int) or isinstance(limit, bool) or limit < 1:
            raise ValueError("limit must be a positive integer")
        for label, value in (("project", project), ("event_type", event_type),
                             ("source", source), ("event_id", event_id), ("since", since)):
            if value is not None and (not isinstance(value, str) or not value.strip()):
                raise ValueError(f"{label} must be a non-empty string when supplied")
        with exclusive_lock(self.lock):
            self._verify_unlocked()
            matches = []
            with self.journal.open("rb") as stream:
                for raw in stream:
                    event = json.loads(raw)
                    if project is not None and event["project"] != project:
                        continue
                    if event_type is not None and event["event_type"] != event_type:
                        continue
                    if source is not None and event["source"] != source:
                        continue
                    if event_id is not None and event["event_id"] != event_id:
                        continue
                    if since is not None and event["timestamp"] < since:
                        continue
                    matches.append(event)
            return list(reversed(matches[-limit:]))

    def ingest(self, project, event_type, source, author, payload, event_id=None):
        for label, value in (("project", project), ("event_type", event_type),
                             ("source", source), ("author", author)):
            if not isinstance(value, str) or not value.strip():
                raise ValueError(f"{label} must be a non-empty string")
        if not isinstance(payload, dict):
            raise TypeError("payload must be a JSON object")
        # Avoid common credential leakage; this is a guardrail, not a DLP system.
        forbidden = ("password", "secret", "token", "authorization", "private_key",
                     "cookie", "api_key", "apikey", "credential")
        def contains_credential_key(value):
            if isinstance(value, dict):
                for key, child in value.items():
                    lowered = str(key).lower()
                    if any(term in lowered for term in forbidden):
                        return True
                    if contains_credential_key(child):
                        return True
            elif isinstance(value, list):
                return any(contains_credential_key(child) for child in value)
            return False
        if contains_credential_key(payload):
            raise ValueError("payload contains a prohibited credential-like field")
        with exclusive_lock(self.lock):
            state = self._verify_unlocked()
            if event_id is not None:
                event_id = str(uuid.UUID(event_id))
            else:
                event_id = str(uuid.uuid4())
            with self.journal.open("rb") as stream:
                for raw in stream:
                    if json.loads(raw).get("event_id") == event_id:
                        raise ValueError(f"duplicate event_id: {event_id}")
            event = {
                "schema": SCHEMA, "event_id": event_id,
                "sequence": state["events_verified"] + 1,
                "timestamp": utc_now(), "project": project,
                "event_type": event_type, "source": source,
                "author": author, "payload": payload,
                "previous_hash": state["last_hash"]
            }
            event["event_hash"] = sha256(event)
            encoded = canonical(event) + b"\n"
            with self.journal.open("ab") as stream:
                stream.write(encoded)
                stream.flush()
                os.fsync(stream.fileno())
            return {k: event[k] for k in ("event_id", "sequence", "timestamp", "event_hash")}

def main():
    parser = argparse.ArgumentParser(description="GAIA Memory Fabric local journal")
    parser.add_argument("--root", default="./var/memory")
    commands = parser.add_subparsers(dest="command", required=True)
    ingest = commands.add_parser("ingest")
    for arg in ("project", "event-type", "source", "author", "payload"):
        ingest.add_argument("--" + arg, required=True)
    ingest.add_argument("--event-id")
    commands.add_parser("verify")
    query = commands.add_parser("query")
    query.add_argument("--project")
    query.add_argument("--event-type")
    query.add_argument("--source")
    query.add_argument("--event-id")
    query.add_argument("--since", help="UTC ISO-8601 lower bound")
    query.add_argument("--limit", type=int, default=100)
    args = parser.parse_args()
    fabric = MemoryFabric(args.root)
    if args.command == "verify":
        result = fabric.verify()
    elif args.command == "query":
        result = fabric.query(project=args.project, event_type=args.event_type,
                              source=args.source, event_id=args.event_id,
                              since=args.since, limit=args.limit)
    else:
        result = fabric.ingest(args.project, args.event_type, args.source,
                               args.author, json.loads(args.payload), args.event_id)
    print(json.dumps(result, indent=2))

if __name__ == "__main__":
    main()
