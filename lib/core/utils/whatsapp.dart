import 'package:url_launcher/url_launcher.dart';

import '../demo/models.dart';
import 'money.dart';

/// WhatsApp deep-link helpers for bill acknowledgements.
///
/// Numbers are normalised to international format for `wa.me`:
/// 10-digit Indian mobiles gain the `91` country code, a leading `0` is
/// dropped, 12-digit `91…` numbers pass through, and other international
/// numbers (11–15 digits) are used as given. Anything else returns null —
/// the feature simply does not apply without a usable mobile number.
String? normalizeWhatsAppNumber(String? raw) {
  if (raw == null) return null;
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return null;
  if (digits.length == 10) return '91$digits';
  if (digits.length == 11 && digits.startsWith('0')) {
    return '91${digits.substring(1)}';
  }
  if (digits.length == 12 && digits.startsWith('91')) return digits;
  if (digits.length >= 11 && digits.length <= 15) return digits;
  return null;
}

bool hasWhatsAppNumber(String? raw) => normalizeWhatsAppNumber(raw) != null;

/// Booking acknowledgement + current tracking status for a small bill.
/// Delivered bills get the delivery acknowledgment wording instead.
String whatsappMessageForBill(Bill bill, {required String businessName}) {
  final refs = <String>[
    if (bill.trackingId != null && bill.trackingId!.isNotEmpty)
      'Tracking ID: ${bill.trackingId}',
    if (bill.awb != null && bill.awb!.isNotEmpty) 'AWB: ${bill.awb}',
  ];
  if (bill.trackingStatus == ShipmentStatus.delivered) {
    return [
      'Hello ${bill.toName}, your parcel has been delivered.',
      'Bill No: ${bill.billNo} · ${bill.fromCity} to ${bill.toCity}',
      ...refs,
      'Thank you for booking with $businessName.',
    ].join('\n');
  }
  final moneyLine = bill.actualKnown
      ? 'Amount: ${Money.format(bill.actualPaise)}'
            '${bill.duePaise > 0 ? ' · ${Money.format(bill.duePaise)} due' : ' · Paid'}'
      : 'Amount: to be confirmed';
  return [
    'Hello ${bill.toName}, thank you for booking with $businessName.',
    'Your parcel is booked from ${bill.fromCity} to ${bill.toCity}.',
    'Bill No: ${bill.billNo}',
    'Status: ${bill.trackingStatus.label}',
    ...refs,
    moneyLine,
  ].join('\n');
}

/// Acknowledgement for one completed document inside a bulk bill,
/// addressed to that document's consignee on their own number.
String whatsappMessageForDocument(
  Bill bill,
  BulkDocument document, {
  required String businessName,
}) {
  final refs = <String>[
    if (document.trackingId != null && document.trackingId!.isNotEmpty)
      'Tracking ID: ${document.trackingId}',
  ];
  if (document.status == ShipmentStatus.delivered) {
    return [
      'Hello ${document.toName}, your document has been delivered.',
      'Bill No: ${bill.billNo} · ${bill.fromName} to ${document.toCity}',
      ...refs,
      'Thank you for booking with $businessName.',
    ].join('\n');
  }
  return [
    'Hello ${document.toName}, thank you for booking with $businessName.',
    'Your document is booked from ${bill.fromCity} to ${document.toCity}.',
    'Bill No: ${bill.billNo}',
    'Status: ${document.status.label}',
    ...refs,
  ].join('\n');
}

Uri whatsappUri(String intlNumber, String message) {
  return Uri.parse('https://wa.me/$intlNumber')
      .replace(queryParameters: {'text': message});
}

/// Opens WhatsApp (app on phones that have it, browser elsewhere) with the
/// message pre-filled. Returns false when nothing can handle the link —
/// the caller shows a snackbar instead of failing silently.
Future<bool> openWhatsApp(String intlNumber, String message) async {
  try {
    return await launchUrl(
      whatsappUri(intlNumber, message),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}
