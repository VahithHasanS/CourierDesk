# Phase 3 (foundations) — schema v7, backup v5, sync + server entities

Date: 2026-12-14 · Branch `feat/desktop` · ADR-036 (supersedes ADR-035 for these features).

## What shipped (data layer; UI follows in the next slice)

- **Client schema v7**: `remittances_table` + `invoices_table` (sync
  columns included), migration `from < 7`, DAO load/upsert/delete/
  replaceAll, both tables in RESET wipe, epoch-reset wipe and restore.
- **Models**: `Remittance`, `Invoice`, `InvoiceLine` with copyWith.
- **Controllers**: `RemittancesController` / `InvoicesController`
  (add/remove/replaceAll/clearAll/reload) + initial providers + main
  hydration. Remove hard-deletes locally and tombstones via sync (bills
  pattern).
- **Backup v5**: codec mappers for both (+ invoice line shape shared with
  DB storage), payload v5, tolerant parse (v1–v4 files restore with empty
  lists), apply-on-restore. Invoice codec accepts both the backup list
  shape and the sync `linesJson` string shape.
- **Sync client**: `remittances`/`invoices` drafts, apply/delete cases,
  UTC date keys, entity labels (incl. the previously missing
  `bill_activity`).
- **Server**: migration `0003_remittances_invoices.sql`, ENTITIES +
  config + zod schemas + SNAKE/BIGINT fields for both entities.

## Verification

- Dart: migration v6→v7 test, codec round-trips (incl. sync-string lines),
  DAO/controller persistence test. Full suite **427/427**,
  `flutter analyze` clean.
- Server local smoke (temp PostgreSQL 16 on :5433, built `dist/`):
  migrations 0001–0003 applied; login 200; push remittance + invoice →
  both `accepted`; pull returns paise as numbers and `linesJson` intact;
  delete with correct baseSeq → `accepted` + tombstone change on next pull.

## Honest limits

- No UI yet (next slice): rail destinations, mobile tabs, statement/invoice
  PDFs, complaint autocomplete + raise-from-bill.
- Production deployed 2026-12-14 21:52 IST: files pushed to box-663e0b
  (previous `sync.ts` kept as `sync.ts.bak-pre0003`), `infra-api` rebuilt,
  migration 0003 applied at startup, and a live push/pull/delete round-trip
  verified through the published URL (test row tombstoned).
