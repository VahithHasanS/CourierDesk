# Open Questions

Last updated: 2026-12-11 14:08 IST

Answers here are **not to be invented**. If a feature depends on one, build the configurable path and show a setup prompt.

## Blocking accuracy

| ID | Question | Why it matters | Default until answered |
|---|---|---|---|
| Q-01 | What is the branch commission percentage? | Every commission, settlement, P&L and "commission at risk" figure | Required onboarding field; reports show a setup prompt |
| Q-02 | Is the percentage always on the actual amount, or does it vary by courier partner/source? | Rule resolution and report accuracy | Percentage on actual; per-partner/source rules supported |
| Q-03 | What is the weekly settlement day and cut-off? | Payable period and reminders | Monday–Sunday, IST |

## Branding and documents

| ID | Question | Why it matters | Default until answered |
|---|---|---|---|
| Q-04 | Business name, branch name, address, phone, GSTIN and logo | Invoice header, onboarding, app title | CourierDesk / PC-4 Courier Desk; editable in Settings |
| Q-05 | Bill-number format and reset cycle | Bill numbering, search, invoices | `CD-YYMM-####`, monthly reset |
| Q-06 | A real redacted sample bill | Validates the composer, invoice and reports against reality | Approved field specification |
| Q-07 | Invoice terms, signature line and footer | PDF professionalism | Simple footer; editable |

## Operations

| ID | Question | Why it matters | Default until answered |
|---|---|---|---|
| Q-08 | Courier partner names and tracking URL patterns | AWB link templates and partner reports | Partners optional; manual tracking |
| Q-09 | Dad's Android phone model and version | Min SDK, performance, testing | Min SDK 24; test when connected |
| Q-10 | Will a tablet be used at the counter? | Tablet layout priority | Responsive layout built regardless |
| Q-11 | Default notification preferences (dues, follow-ups, daily summary) | Reminder behaviour | Opt-in after onboarding |
| Q-12 | Backup destination preference (local file, SD card, Google Drive later) | Backup UX | Local encrypted file + share |
| Q-13 | Tamil translation timing | Localisation scope | English now, Tamil-ready |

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
