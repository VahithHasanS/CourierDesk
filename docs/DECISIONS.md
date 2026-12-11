# Decisions

Last updated: 2026-12-11 14:08 IST

Architecture Decision Records. New decisions are appended, never rewritten. Format: context, decision, consequences.

## ADR-001 — Offline-first local database

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The branch is a single phone, unreliable connectivity, and private customer data. Cloud sync adds accounts, servers, cost and failure modes.

**Decision:** Store everything locally in SQLite via Drift. Provide encrypted export/import and automatic local snapshots. Cloud sync is a future, opt-in repository layer.

**Consequences:** Works offline, no recurring cost, data ownership. The user must back up. Schema must be sync-ready (UUIDs, timestamps, soft delete, branch id).

## ADR-002 — Flutter, Riverpod, go_router, Drift

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** Need a premium Android phone/tablet app now and Windows/Linux later, with strong testability.

**Decision:** Flutter + Material 3; Riverpod for state; go_router for navigation; Drift for typed SQL and reactive queries; Freezed for models.

**Consequences:** One codebase, good desktop path, strong typing. Requires code generation and discipline. Avoid Android-only APIs in domain/data layers.

## ADR-003 — Money in integer paise, weight in grams

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** Floating-point money causes reconciliation bugs; courier weights are fractional.

**Decision:** Store all money as integer paise and weight as integer grams. Format at the edge.

**Consequences:** Exact arithmetic and safe aggregation. Every input parser and report must respect the unit.

## ADR-004 — Payment status is derived

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** An editable "paid" dropdown would drift from the actual payments and destroy trust.

**Decision:** Derive status from the payment ledger: 0 = Unpaid, partial = Pending, paid ≥ actual = Paid. Corrections use adjustment payments with audit notes.

**Consequences:** Always consistent. Slightly more UI for corrections. Payment edits are traceable.

## ADR-005 — Branch collects and remits; settlement module

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The branch collects the full amount from customers and remits the courier share weekly. Without a settlement ledger, cash and payable are unknowable.

**Decision:** Snapshot commission and courier payable per bill; add weekly remittances, payable, remitted and outstanding. Remittances are pass-through, not expenses.

**Consequences:** Accurate cash and profit. v1 reconciles at period/partner level, not per-bill; allocation can be added later.

## ADR-006 — Commission is configurable; never invented

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The exact branch percentage is not yet known and may vary by partner or source.

**Decision:** Commission rules are data (percentage or fixed, effective dates, partner/source, priority). The onboarding requires the rate. If unset, show a setup prompt and flag reports; never display a fabricated rate.

**Consequences:** Honest reports. Requires a short setup step and rule resolution tests.

## ADR-007 — English now, Tamil-ready

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The branch operates in Tamil Nadu, but the user chose English at launch.

**Decision:** Externalise every string with ARB; use `en_IN` formatting; bundle fonts that support Tamil for future enablement.

**Consequences:** No rewrite for Tamil. Slightly more discipline in widgets.

## ADR-008 — Physical phone + Chrome testing

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** No emulator is installed; the user can connect an Android phone.

**Decision:** Use Chrome for fast visual iteration and a physical Android phone for real rendering, haptics, PDF, sharing and performance. Use widget/golden tests for tablet widths until a tablet is available.

**Consequences:** Real-device confidence. Tablet layout must be verified structurally, not only visually.

## ADR-009 — Signed APK sideload for v1

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The app is for one branch; Play Store review and account setup add delay.

**Decision:** Build and sign an APK, install directly, keep the keystore safe. Prepare for Play Store later.

**Consequences:** Fast delivery. The user must retain the keystore for updates.

## ADR-010 — Documentation as durable memory

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** Chat history is lost; the project spans many sessions and future agents.

**Decision:** Root `AGENTS.md` is the auto-loaded contract. `docs/` is the source of truth. A docs-sync subagent and `tool/docs_check.sh` enforce freshness. Docs are committed with code.

**Consequences:** Fresh starts are safe. Documentation is part of definition of done.

## ADR-011 — No COD or extra charges in v1

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The bill specification contains only actual and paid amounts.

**Decision:** Do not add COD, service charge or GST now. Keep the schema additive for later.

**Consequences:** Simpler forms and reports. A future migration will add charge lines.

## ADR-012 — Future desktop without a rewrite

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** Windows and Linux are future targets.

**Decision:** Keep domain/data layers platform-agnostic; put haptics, notifications, biometrics, sharing and file pickers behind interfaces; use responsive layouts.

**Consequences:** Slightly more upfront abstraction. Desktop later is packaging and platform services, not a rewrite.
