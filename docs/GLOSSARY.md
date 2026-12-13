# Glossary

Last updated: 2026-12-11 14:08 IST

| Term | Meaning |
|---|---|
| Actual amount | The full freight charged for a bill, in paise. |
| Paid amount | Total payments recorded against a bill, in paise. |
| Balance | Amount still due: `max(paid − actual, 0)` when negative; displayed as a positive due. |
| Excess | Amount paid above actual: `max(paid − actual, 0)`. |
| Payment status | Derived state: Unpaid, Pending (partial), Paid. Never manually edited. |
| Commission | The branch's share of the actual amount, a percentage in v1. |
| Courier payable | Actual − commission; the amount the branch remits to the courier company. |
| Remittance / settlement | A recorded payment from the branch to the courier company for a period. |
| Commission at risk | Commission on bills that are not fully paid; informational. |
| Gross bookings | Sum of actual amounts for active bills in a period. |
| Collections | Sum of payments received in a period. |
| Booking source / booked by | Branch, Route, CCC, PC-4, Other — who or where the booking came from. |
| Booking account | CASH or CREDIT, default CASH. |
| AWB | Air Waybill / tracking number for a shipment. |
| RTO | Return to origin; a shipment that came back undelivered. |
| SLA | Service-level age threshold used to flag stale shipments or complaints. |
| Aging | Days since booking for an outstanding balance, bucketed 0–15, 16–30, 31–60, 61+. |
| Soft delete | Marking a record deleted without physically removing it; restorable and excluded from totals. |
| Audit event | Append-only record of a financial create/update/delete/restore. |
| Snapshot | A value copied onto a bill at creation so later profile/rate edits do not rewrite history. |
| Branch | PC-4; the single operating location in v1. |
| Paise | One hundredth of a rupee; the storage unit for all money. |
| IST | India Standard Time, Asia/Kolkata; the display timezone. |

## Desktop terms

- **Desktop shell** — custom rail + top command bar + panes; replaces the mobile bottom navigation above 900 px.
- **Command palette** — `Ctrl+K` search and action launcher across bills, customers, complaints and navigation.
- **Master–detail** — list pane plus detail pane, with selection on the left and content on the right.
- **Desktop grid** — virtualised, keyboard-navigable table with sticky header and column preferences.
- **Saved view** — named combination of filters, sort and columns, stored locally.
- **Platform port** — interface in `lib/core/platform/` that isolates a desktop-only capability.
- **Tier 1 / Tier 2** — committed v2.0.0 scope versus post-release backlog.
