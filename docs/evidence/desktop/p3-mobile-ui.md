# Phase 3 (mobile UI + complaints) — mobile tabs and raise-from-bill

Date: 2026-12-14 · Branch `feat/desktop` · ADR-036. Completes Phase 3.

## What shipped

- **Money → Remit segment**: period chips (Today/Week/Month/Custom),
  preview card (booked/commission/payable/bills/excluded) via the shared
  `Statements` builders, Create (blocked when no priced bills), saved
  statement cards with Print (A5 statement PDF) and Delete (confirm).
- **Bills → Invoices segment**: customer picker sheet (searchable,
  billable customers only), period presets, preview card, Create issuing
  `INV-<year>-<seq>`, issued-invoice cards opening a detail sheet with
  frozen lines, **Print** and **Share PDF** (`Printing.sharePdf`, the
  mobile bill pattern) and Delete. Bills search/filters/stats strip hide
  on this segment; the segment scrolls horizontally at 320 px.
- **Complaint sheet upgrades**:
  - Customer-name **autocomplete** from the customer book (name/phone
    match, avatar + phone/city rows); free text still allowed.
  - **Raise-from-bill** (`showComplaintSheetForBill`): prefills customer
    (consignee), bill number and a description seed (route summary,
    account type, tracking ID, AWB). Entry points: mobile small + bulk
    bill details ("Raise complaint" button) and the desktop detail pane
    (support-agent action).
- Desktop complaint log button reuses the same sheet, so autocomplete
  applies there too.

## Tests

- `test/mobile_phase3_test.dart` (5): remittance preview→create freeze,
  invoices pick→preview→issue numbering, complaint prefill +
  autocomplete pick saves the right customer/billNo, and 320 px @2.0
  overflow for both new views.
- Existing overflow/widget suites green (4-segment Money, 3-segment Bills
  at 320 px); desktop complaints suite green after the sheet change.

## Honest limits

- Mobile views were verified by widget tests at phone sizes, not on the
  physical phone (USB device check still pending owner-side, same as the
  Phase 0 sync check).
- Desktop pane raise-complaint button is compile-verified and shares the
  tested sheet flow; it has no dedicated widget test.
