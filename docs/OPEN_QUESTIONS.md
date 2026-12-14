# Open Questions

Last updated: 2026-12-15 IST (D5.7 audit)

Answers here are **not to be invented**. If a feature depends on one, build the configurable path and show a setup prompt.

## Blocking accuracy

| ID | Question | Why it matters | Default until answered |
|---|---|---|---|
| Q-02 | Is the percentage always on the actual amount, or does it vary by courier partner/source? | Rule resolution and report accuracy | Percentage on actual; per-partner/source rules supported |
| Q-03 | What is the weekly settlement day and cut-off? | Payable period and reminders | Monday–Sunday, IST |

## Branding and documents

| ID | Question | Why it matters | Default until answered |
|---|---|---|---|
| Q-04 | Business logo image | PDF header branding | Name/address/phone/GSTIN are editable in Settings → Business profile and printed on bills/PDFs (`pdfBranchLine`); a logo image field exists in prefs but is not yet rendered on PDFs |
| Q-05 | Bill-number format and reset cycle | Bill numbering, search, invoices | `CD-YYMM-####`, monthly reset |
| Q-06 | A real redacted sample bill | Validates the composer, invoice and reports against reality | Approved field specification |
| Q-07 | Invoice terms, signature line and footer | PDF professionalism | Simple footer; editable |

## Operations

| ID | Question | Why it matters | Default until answered |
|---|---|---|---|
| Q-08 | Courier partner names and tracking URL patterns | AWB link templates and partner reports | Partners optional; manual tracking |
| Q-10 | Will a tablet be used at the counter? | Tablet layout priority | Responsive layout built regardless |
| Q-11 | Default notification preferences (dues, follow-ups, daily summary) | Reminder behaviour | Opt-in after onboarding |
| Q-13 | Tamil translation timing | Localisation scope | English now, Tamil-ready |

## Desktop edition

- **Windows runtime QA date:** the owner's Windows PC is the only runtime
  verification path; CI compiles/packages only. Still pending after the
  `v2.0.0` tag (waived for release in the D5.5 QA matrix) — install, launch,
  uninstall and Windows Hello remain to be exercised there.
- **Code-signing certificate:** not available in v2.0.0 (unsigned binaries,
  documented SmartScreen warning). Needed later for clean installs.
- **Printer:** A5 output should be confirmed on the branch's actual printer
  (also outstanding for mobile).
- **Desktop branding:** the new parcel icon (`assets/icons/icon-1024.png`) is
  used for the Linux packages, the Windows installer/exe and the regenerated
  Android mipmaps. A real *business* logo for PDFs is still missing (see Q-04).

## Resolved

- Money flow: branch collects, keeps a percentage, remits weekly. (2026-12-11)
- Source payouts: none in v1. (2026-12-11)
- Extra charges/COD: none in v1. (2026-12-11)
- Tracking: manual status timeline. (2026-12-11)
- Existing data: start fresh. (2026-12-11)
- App name: CourierDesk. (2026-12-11)
- Language: English now, Tamil-ready. (2026-12-11)
- Testing: physical phone + Chrome. (2026-12-11)
- Release: signed APK sideload. (2026-12-11)
- Commission: 25% of actual (2500 bp), editable in Settings, snapshotted per bill. (2026-12-11, ADR-014) — Q-02 (varies by partner?) still open; flat until told otherwise.
- Backup: plain local file, no password encryption; user picks location. (2026-12-11, ADR-016)
- Phone: Samsung SM A146B, Android 15 — the v1.0 test/target device. (2026-12-11)
- Documents: A5 portrait PDF bills/statements with amount in words; office printer, no thermal. (2026-12-11, ADR-015)
- Form factor: phone now, tablet in future. (2026-12-11, ADR-016)
- Cloud hosting: owner's instabox VM, published URL pilot; stack
  Fastify + PostgreSQL + Caddy via Docker Compose. (2026-12-13, ADR-022)
- Accounts: one owner login across devices, closed signup, per-device
  rotating refresh tokens. (2026-12-13, ADR-023)
- Free-plan instabox limits (idle pause ~30 min, runtime caps with
  cooldowns) accepted for the pilot; external 25-min watchdog +
  wake-on-request keep sync working. Revisit paid always-on if gaps hurt.
  (2026-12-13)
- Attachments (complaint photos): deferred to a MinIO phase; not in sync v1.
  (2026-12-13)
- Real-time push (SSE/WebSocket): deferred; sync-on-events + 2-min
  periodic while open is enough for the branch workflow. (2026-12-13)
