# Requirements

Last updated: 2026-12-15 IST (D5.7 audit)

Requirement IDs are stable. Acceptance criteria are written as observable behaviour. When a requirement changes, update this file and `docs/STATE.md`.

## Functional requirements

### Onboarding and setup

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-ONB-01 | First-run onboarding explains the app and collects the business profile. | A new install can finish onboarding and land on Home; skipping keeps editable defaults. |
| FR-ONB-02 | Commission setup collects the branch percentage and shows a live example. | Entering 20% shows "keep ₹20, remit ₹80" on ₹100; the value persists; reports do not invent a rate. |
| FR-ONB-03 | Theme and language preferences can be chosen during onboarding. | Light/dark/system and a palette can be selected before Home. |
| FR-ONB-04 | Optional demo data can be loaded and cleared. | Demo customers/bills appear clearly marked and can be removed in one action. |

### Dashboard

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-DASH-01 | Home shows today's collected, booked and outstanding amounts. | Values match the ledger and update after a payment or bill save. |
| FR-DASH-02 | Quick actions create a bill, record a payment, update tracking, log a complaint or add an expense. | Each action reaches the correct screen in one tap. |
| FR-DASH-03 | "Needs attention" surfaces overdue balances, stale shipments and open complaints. | Tapping an item opens a filtered list. |
| FR-DASH-04 | A 7-day trend and recent activity are visible. | Charts render from aggregated data, not per-row loops. |
| FR-DASH-05 | Dashboard cards can be reordered or hidden. | Layout persists across restarts. |

### Customers

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-CUST-01 | Create, edit, archive and restore a customer. | Duplicate phone or name produces a warning, not a hard block. |
| FR-CUST-02 | Search customers by name, phone or city. | Results update live and are keyboard accessible. |
| FR-CUST-03 | Customer detail shows bills, payments, dues, complaints, notes and stats. | Figures reconcile with the underlying records. |
| FR-CUST-04 | Selecting a customer in the bill composer fills the From segment and booking account. | Only non-empty saved fields overwrite defaults; the user can edit afterwards. |
| FR-CUST-05 | Merge duplicate customers. | Bills are reassigned, the source is archived, and an audit entry is written. |

### Bills

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-BILL-01 | Create a bill with booking date, From/To segments, booked by, actual, paid, account, weight, method, remarks and submitted timestamp. | All required fields validate; optional fields can be blank; submitted is automatic. |
| FR-BILL-02 | From city defaults to NAMAKKAL and pin to 637001 under the documented conditions. | Empty city becomes NAMAKKAL; empty pin becomes 637001 only when the city was empty/auto-filled. |
| FR-BILL-03 | To city is mandatory. | Save is blocked with an inline message until a city is entered. |
| FR-BILL-04 | Balance/excess and payment status update live. | paid − actual is shown; status is Unpaid/Pending/Paid exactly as defined. |
| FR-BILL-05 | Bill numbers are automatic and sequential. | Concurrent saves never duplicate a number; format is configurable. |
| FR-BILL-06 | A paid amount at booking creates a payment record. | The ledger, not a mutable field, is the source of truth. |
| FR-BILL-07 | Duplicate detection warns when destination and amount match a recent bill. | The user can continue; the warning names the candidate. |
| FR-BILL-08 | Drafts autosave and unsaved changes are guarded. | Leaving with a dirty form asks for confirmation; a restored draft is offered after a crash. |
| FR-BILL-09 | Bill detail shows route, money, payments, tracking, complaint link and metadata. | Every action works from the detail screen. |
| FR-BILL-10 | Soft-delete and restore a bill. | Deleted bills leave lists and reports but can be restored from an archive; audit is preserved. |
| FR-BILL-11 | Share and print a branded invoice. | PDF opens, shares and prints; A5 portrait bill and statement layouts are available (A4 report export). |
| FR-BILL-12 | Duplicate an existing bill into a new draft. | Customer, route and charges copy; dates and identifiers reset. |
| FR-BILL-13 | Small/Bulk tab segmentation. | Top tabs "Small bills" and "Bulk bills" filter the list; Small shows Bookings/Shipments segments; Bulk shows filter by All/In progress/Completed/Amount pending. |
| FR-BILL-14 | Small bill Tracking ID. | Optional string field (e.g. NKL637001); renders Code128 barcode on screen and in PDF. |
| FR-BILL-15 | Bulk bill no of documents. | "No of documents" field 1–5000; each = one booking; no tracking on creation; complete each document later. |
| FR-BILL-16 | Bulk document completion. | Per-document: To name/city/phone/address, tracking ID, shipment status; progress tile shows completed vs total. |
| FR-BILL-17 | CREDIT amount pending. | When actualKnown is false, status is "Amount pending"; excluded from gross/commission until priced; "Set amount" action later. |
| FR-BILL-19 | Edit and delete bills. | Edit reuses the composer prefilled (bulk quantity floor = completed documents; paid totals stay ledger-derived); delete confirms, cascades locally and tombstones on sync. Both small and bulk. |
| FR-BILL-20 | Bill activity history. | Created/edited/amount/payment/tracking/document/delete events are stored per bill, synced append-only, and shown as a timeline on small and bulk detail. |
| FR-BILL-18 | WhatsApp acknowledgement. | Every bill can message its consignee on WhatsApp via a wa.me deep link when a mobile number exists: small bills use the To number; bulk bills message per completed document. Message carries booking acknowledgement, tracking status and references; delivered bills get the delivery acknowledgment wording. Disabled with guidance when no usable number exists. |

### Payments and money

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-PAY-01 | Record full or partial payments against a bill. | Amount, method, date, reference and note are stored; balance recalculates. |
| FR-PAY-02 | Excess payment is allowed and shown separately. | Paid above actual produces an excess amount, not a negative due. |
| FR-PAY-03 | Dues are grouped by aging buckets. | 0–15, 16–30, 31–60 and 60+ day buckets reconcile to outstanding. |
| FR-PAY-04 | Payment history and receipts can be shared. | Receipt PDF matches the payment and bill. |
| FR-PAY-05 | Daily cash book shows cash, UPI, bank and credit movements. | Totals reconcile with payments, remittances and expenses. |

### Settlements and commission

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-MON-01 | Each bill snapshots commission rate, commission amount and courier payable. | Changing a rate later does not alter old bills. |
| FR-MON-02 | Commission rules are configurable per partner and/or source with effective dates. | Rates can be percentage or fixed; overlapping rules resolve deterministically. |
| FR-MON-03 | Record a weekly remittance with date, partner, period, amount, method and reference. | Payable, remitted and outstanding update immediately. (v2.0.0 remittance *statements* snapshot the payable per period and are not proof of payment — dispatching money stays outside the app; see `BUSINESS_RULES.md`.) |
| FR-MON-04 | The app shows courier payable and commission at risk. | Unpaid bills with commission are flagged; no figures are fabricated when the rate is unset. |

### Tracking

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-TRK-01 | Manual shipment statuses form a timeline. | Booked, Picked up, In transit, Out for delivery, Delivered, RTO and Cancelled are recorded with time, location and note. |
| FR-TRK-02 | Shipment list supports search and filters. | Search by AWB, customer, phone or bill; filter by status and age. |
| FR-TRK-03 | AWB can be copied, shared and opened in a partner URL template. | Templates are configurable; missing templates show a helpful message. |
| FR-TRK-04 | Stale shipments are flagged. | Age thresholds are configurable and surface on Home. |

### Reports

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-REP-01 | Reports support today, week, month and custom ranges. | All cards, charts and tables use the selected range. |
| FR-REP-02 | Revenue, commission, expenses, net profit and gross bookings are shown. | Definitions match `BUSINESS_RULES.md`; the period comparison is correct. |
| FR-REP-03 | Reports cover payment mix, booking sources, top customers, top cities, aging and shipment performance. | Each report has an empty state and a data state. |
| FR-REP-04 | Reports export to CSV and PDF. | Files open in a spreadsheet or viewer and are shareable. |

### Complaints

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-CMP-01 | Create a complaint linked to a customer and/or bill. | Priority, category, description and attachments are stored. |
| FR-CMP-02 | Complaint status and follow-ups are tracked. | Open/In progress/Resolved/Closed transitions are timestamped. |
| FR-CMP-03 | Follow-up reminders fire locally. | A due follow-up produces a notification and appears on Home. |
| FR-CMP-04 | Complaint board and list views are available. | Tablet board groups by status; phone uses a list. |

### Settings, data and security

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-SET-01 | Edit business profile, sources, categories and commission rules. | Changes apply to new records; history is preserved. |
| FR-SET-02 | Theme studio: mode, palette, dynamic colour, AMOLED, text scale, density, reduced motion. | Every option previews live and persists. |
| FR-SET-03 | Backup and restore. | A plain JSON backup (ADR-016) can be exported, validated, previewed and restored. |
| FR-SET-04 | Import customers/bills from CSV/Excel with mapping and dry-run. | Invalid rows are reported; duplicates are detected; nothing is written until confirmed. |
| FR-SET-05 | App lock with PIN and biometric. | Optional, with auto-lock timeout and screenshot protection. |
| FR-SET-06 | Local notifications for dues, follow-ups, backup and daily summary. | Permission is requested contextually; reminders can be disabled. |
| FR-SET-07 | Global search across customers, bills, AWB and complaints. | Results are grouped and ranked; tapping opens the record. |

### Cloud sync (FR-SYNC)

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-SYNC-01 | Offline-first outbox: every mutation syncs later without loss. | Airplane-mode edits appear on the server after reconnect; outbox drains to zero. |
| FR-SYNC-02 | Delta push/pull with idempotent mutations. | Replayed batches produce identical results; pull is cursor-based. |
| FR-SYNC-03 | Conflict surfacing (never silent overwrite). | Stale-version push returns the server copy; user resolves Keep mine / Use server in Settings. |
| FR-SYNC-04 | Server-derived money. | Bill paid totals on the server equal ledger sums regardless of client-sent values. |
| FR-SYNC-05 | Owner sign-in with per-device rotating refresh tokens. | Login/refresh/logout/change-password work; token reuse revokes the device; closed signup. |
| FR-SYNC-06 | Sync status visibility. | Settings shows account, last sync, pending count, conflicts; Home header icon reflects state. |
| FR-SYNC-07 | Reset epoch. | Typed RESET on one device clears the account everywhere without resurrection. |

### Desktop edition (FR-DESK, v2.0.0)

Full specification: [`DESKTOP.md`](DESKTOP.md). Desktop must not change any
FR above; it adds a second way to use the same data.

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-DESK-01 | Desktop shell with custom rail, top command bar and master–detail panes. | Clean at 900–2560 px; rail extends ≥1400 and collapses below; mobile shell untouched. |
| FR-DESK-02 | Remembered window (size, position, maximised) with clamped safe bounds. | Relaunch restores geometry; monitor loss cannot hide the window; reset action works. |
| FR-DESK-03 | Keyboard-first operation: `Ctrl+K` palette, `Ctrl+/` help, documented shortcut map. | Every frequent action has a shortcut; shortcuts are text-field safe; help matches behaviour. |
| FR-DESK-04 | Virtualised data grid with sort, resize, reorder, hide, sticky header, keyboard navigation. | 10,000 bills scroll smoothly; column preferences persist; no overflow at 900 px / 200 % text. |
| FR-DESK-05 | Bills workspace: small/bulk tabs, filters, saved views, multi-select, batch print/export/WhatsApp/copy. | Batch actions affect only the selection; no batch money edits; disabled actions explain why. |
| FR-DESK-06 | Bill detail with Overview/Payments/Documents/Activity tabs and sticky actions. | Ledger remains the authority; mobile detail renders identically; deep links select the row. |
| FR-DESK-07 | Composer sheet with sticky totals, `Ctrl+Enter` save, Save & new, draft autosave, dirty-close confirm. | Create/edit fully keyboard-operable; validation inline; paid amount read-only in edit mode. |
| FR-DESK-08 | Customers, complaints, shipments, money and reports as desktop workspaces with drill-down. | Numbers match Insights exactly; exports/prints work; charts responsive. |
| FR-DESK-09 | Dashboard with KPIs, period comparison, attention list, sync/backup health. | Widget visibility persists; no overflow at any matrix size. |
| FR-DESK-10 | Desktop settings: appearance, business, sync, data/backup, notifications, lock, diagnostics. | "Open data folder", reset layout, copy diagnostics; every existing setting reachable. |
| FR-DESK-11 | Auto-backup with retention and restore preview. | Runs while the app is open; retention honoured; restore via file picker validates before replacing. Drag-and-drop restore is blocked by a dependency conflict (D4.3) and is not claimed. |
| FR-DESK-12 | Notifications: Windows native scheduling; Linux in-app scheduler + notification centre. | Reminders fire as documented; quiet hours honoured; Linux limitation stated in UI. |
| FR-DESK-13 | App lock: PBKDF2 PIN, failed-attempt backoff, idle auto-lock, optional Windows Hello. | Lock on launch and idle; cannot be bypassed; Linux offers PIN only. |
| FR-DESK-14 | Packaging: Linux `.deb` + AppImage; Windows portable zip + Inno Setup installer. | Install, run, upgrade and uninstall on a clean machine; SHA-256 published. |
| FR-DESK-15 | Same codebase and sync wire machinery as Android. | Drift schema v8 + backup v5 + server migrations 0003–0005 deployed (ADR-036/Phase 4 — ADR-035 superseded in part); Android tests green. |
| FR-DESK-16 | Remittance + Invoices destinations (Phase 3), mirrored on mobile (Money Remit segment, Bills Invoices segment). | Period previews exclude amount-pending bills (counted, never estimated); statements/invoices freeze figures/lines at creation; both sync as ordinary records. |
| FR-DESK-17 | Phase 2 per-screen analytics parity (Bills/Customers/Complaints/Shipments stats strips, Money tab analytics + breakdowns, Reports trend/aging/top-owing, Dashboard banner/deltas/activity feed). | Figures come from the same Insights/metrics providers as mobile; strip scopes are search-independent where documented. |
| FR-SYNC-08 | Roles: owner (admin) manages users; staff are locked out of user management and business-profile editing; admin-approved forgot-password codes. | Server-enforced (`requireAdmin`); 6-digit codes single-use, 15 minutes; session role persisted client-side with `/me` backfill. |

## Non-functional requirements

| ID | Requirement |
|---|---|
| NFR-UX-01 | No overflow at 320 px width, text scale 2.0, either orientation, on any screen. |
| NFR-UX-D01 | No overflow or clipped controls at 900 px width, text scale 2.0, desktop. |
| NFR-A11Y-D01 | Every desktop action is reachable by keyboard; focus is always visible; WCAG AA contrast. |
| NFR-PERF-D01 | Desktop cold start < 2 s; 10k-row filter < 100 ms; smooth scroll; charts repaint-isolated. |
| NFR-UX-02 | Primary actions reachable with one thumb; 48 dp minimum targets. |
| NFR-UX-03 | Every list/form has empty, loading, error, success and offline states. |
| NFR-PERF-01 | Cold start under 3 seconds on a mid-range Android phone; lists scroll at 60 fps. |
| NFR-PERF-02 | 10,000 bills and 2,000 customers remain usable; queries are indexed and paginated. |
| NFR-DATA-01 | All money in integer paise; all weights in integer grams; no floating-point money. |
| NFR-DATA-02 | Financial writes are transactional; bill numbers are concurrency-safe. |
| NFR-DATA-03 | Soft delete and audit trail for financial records. |
| NFR-SEC-01 | Offline by default; no telemetry; no network unless the user shares/exports. |
| NFR-SEC-02 | Optional app lock, plain local backups kept safe by the user (ADR-016), no secrets in the repository. |
| NFR-A11Y-01 | Semantics labels, contrast AA, keyboard/focus support, reduced motion. |
| NFR-I18N-01 | All strings externalised; English and Tamil-ready; INR and en_IN formatting. |
| NFR-FUTURE-01 | Domain and data layers platform-agnostic; Android-only APIs behind interfaces. |
| NFR-DOC-01 | Documentation updated in the same commit as the change; docs check passes. |

## Traceability

| Requirement group | Primary screens | Primary tests |
|---|---|---|
| FR-BILL | Bill composer, bill detail, invoice | Business-rule unit tests, widget tests, goldens |
| FR-PAY / FR-SET | Money, bill detail, settlements | Ledger unit tests, DAO tests |
| FR-DASH / FR-REP | Home, Reports | Aggregation tests, golden tests |
| FR-CUST | Customers | Widget and DAO tests |
| FR-TRK / FR-CMP | Tracking, Complaints | Widget and integration tests |
| FR-SET / NFR | Settings, onboarding | Widget tests, responsive matrix |

## Out of scope for v1

Multi-branch tenancy UI, attachment sync (MinIO phase), courier API tracking, OCR, COD/extra charges, Play Store publishing. (Superseded for v2.0.0: Windows/Linux desktop builds and the staff-role management UI shipped — see FR-DESK and FR-SYNC-08.)
