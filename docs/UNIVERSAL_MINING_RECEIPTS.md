# CRYPTIC Universal Mining Receipt Contract

**Project:** CRYPTIC  
**Contract:** `cryptic.universal-mining.v1`  
**Consumer:** NEXUS-SENTINEL-LEDGER  
**Status:** schema and integration contract; no ledger writer is claimed by this change.

## Purpose

The Sentinel Ledger accepts a common observation receipt from CRYPTIC's six-domain discovery engine. This schema validates the receipt shape and prevents secret-bearing field names from entering nested payload objects.

## Domain set

`knowledge`, `repository`, `data`, `digital_asset`, `computational`, `infrastructure`.

## Admission semantics

- `observed`: a source adapter returned an observation; no independent verification is implied.
- `correlated`: exact identifiers or fields matched under a declared correlation rule; no ownership or causation is implied.
- `verified`: requires an explicit `verification` object containing verifier identity, timestamp, and evidence digest.
- `rejected`: validation or policy admission failed; preserve the receipt and rejection reason in the ledger wrapper.

The receipt schema does not itself authenticate a source, prove asset ownership, establish blockchain finality, or grant permission to operate a wallet. Those claims require separate evidence and policy checks.

## Append-only preservation

A consumer implementing this contract must:
1. validate the schema;
2. recompute the canonical payload SHA-256;
3. verify the artifact identity derivation;
4. assign an append-only sequence and previous-record hash;
5. preserve duplicate observations as separate events;
6. never overwrite earlier receipts or silently collapse branches;
7. record rejected submissions without treating them as verified.

The JSON Schema is a contract only. The existing Sentinel gate and ledger remain authoritative until a dedicated verifier and integration tests are merged.

## Digital-asset boundary

Only public/read-only discovery metadata is admissible by default: chain/network identifiers, public addresses, transaction hashes, token identifiers, balances, and source references. Private keys, mnemonics, seed phrases, passwords, API keys, access tokens, authorization values, and credentials are prohibited recursively. No wallet unlocking, signing, or transfers are authorized by a receipt.

## Braille identity

⠉⠗⠽⠏⠞⠊⠉ ⠥⠝⠊⠧⠑⠗⠎⠁⠇ ⠍⠊⠝⠊⠝⠛ ⠗⠑⠉⠑⠊⠏⠞

## Source

The canonical receipt shape is emitted by `src/mining/universal.py` in `Azazeleous/CRYPTIC`. The browser dashboard in `machackabook/Cryptic` routes only to an explicitly registered local read-only adapter. Bridge acceptance is not proof of discovery or verification.
