import 'package:url_launcher/url_launcher.dart';

import '../demo/models.dart';
import 'display_case.dart';

/// Messaging helpers for bill acknowledgements (WhatsApp and SMS).
///
/// Numbers are normalised to international format for `wa.me` and `sms:`:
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

String _brand(String businessName, {required bool bold}) {
  final name = displayUpper(businessName);
  return bold ? '*$name*' : name;
}

String _statusPhrase(ShipmentStatus status) => switch (status) {
  ShipmentStatus.booked => 'your parcel has been booked',
  ShipmentStatus.pickedUp => 'your parcel has been picked up',
  ShipmentStatus.inTransit => 'your parcel is in transit',
  ShipmentStatus.outForDelivery => 'your parcel is out for delivery',
  ShipmentStatus.delivered => 'your parcel has been delivered',
  ShipmentStatus.rto => 'your parcel is on its way back to origin (RTO)',
  ShipmentStatus.cancelled => 'your booking has been cancelled',
};

String _documentStatusPhrase(ShipmentStatus status) => switch (status) {
  ShipmentStatus.booked => 'your document has been booked',
  ShipmentStatus.pickedUp => 'your document has been picked up',
  ShipmentStatus.inTransit => 'your document is in transit',
  ShipmentStatus.outForDelivery => 'your document is out for delivery',
  ShipmentStatus.delivered => 'your document has been delivered',
  ShipmentStatus.rto => 'your document is on its way back to origin (RTO)',
  ShipmentStatus.cancelled => 'your booking has been cancelled',
};

/// Shared customer acknowledgement for WhatsApp (`bold: true`) and SMS
/// (`bold: false`). Deliberately omits bill number and amount; the branch
/// Tracking ID is the only identifier on the message.
String customerMessageForBill(
  Bill bill, {
  required String businessName,
  bool bold = true,
}) {
  final brand = _brand(businessName, bold: bold);
  final toName = displayUpper(bill.toName);
  final status = bill.trackingStatus.label.toUpperCase();
  final tracking = bill.trackingId?.trim() ?? '';
  return [
    'Hello Sir/Madam, $toName, ${_statusPhrase(bill.trackingStatus)}.',
    brand,
    'From ${displayUpper(bill.fromName)} ${displayUpper(bill.fromCity)} '
        'to $toName ${displayUpper(bill.toCity)}',
    'Status: $status',
    if (tracking.isNotEmpty) 'Tracking ID: ${displayUpper(tracking)}',
    'Thank you for booking with $brand.',
  ].join('\n');
}

/// Acknowledgement for one completed document inside a bulk bill,
/// addressed to that document's consignee on their own number.
String customerMessageForDocument(
  Bill bill,
  BulkDocument document, {
  required String businessName,
  bool bold = true,
}) {
  final brand = _brand(businessName, bold: bold);
  final toName = displayUpper(document.toName);
  final status = document.status.label.toUpperCase();
  final tracking = document.trackingId?.trim() ?? '';
  return [
    'Hello Sir/Madam, $toName, '
        '${_documentStatusPhrase(document.status)}.',
    brand,
    'From ${displayUpper(bill.fromName)} ${displayUpper(bill.fromCity)} '
        'to $toName ${displayUpper(document.toCity)}',
    'Status: $status',
    if (tracking.isNotEmpty) 'Tracking ID: ${displayUpper(tracking)}',
    'Thank you for booking with $brand.',
  ].join('\n');
}

/// Greeting for a customer profile (no bill in context), shared by WhatsApp
/// and SMS. Same salutation, bold branding and thank-you line as bill updates.
String customerGreetingMessage(
  String customerName, {
  required String businessName,
  bool bold = true,
}) {
  final brand = _brand(businessName, bold: bold);
  return [
    'Hello Sir/Madam, ${displayUpper(customerName)}.',
    brand,
    'Thank you for booking with $brand.',
  ].join('\n');
}

/// WhatsApp versions of the shared message (bold branding markdown).
String whatsappMessageForBill(Bill bill, {required String businessName}) =>
    customerMessageForBill(bill, businessName: businessName, bold: true);

String whatsappMessageForDocument(
  Bill bill,
  BulkDocument document, {
  required String businessName,
}) => customerMessageForDocument(
  bill,
  document,
  businessName: businessName,
  bold: true,
);

/// Plain-text SMS versions (no WhatsApp markdown).
String smsMessageForBill(Bill bill, {required String businessName}) =>
    customerMessageForBill(bill, businessName: businessName, bold: false);

String smsMessageForDocument(
  Bill bill,
  BulkDocument document, {
  required String businessName,
}) => customerMessageForDocument(
  bill,
  document,
  businessName: businessName,
  bold: false,
);

Uri whatsappUri(String intlNumber, String message) {
  return Uri.parse('https://wa.me/$intlNumber')
      .replace(queryParameters: {'text': message});
}

Uri smsUri(String intlNumber, String message) {
  return Uri.parse('sms:$intlNumber')
      .replace(queryParameters: {'body': message});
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

/// Opens the device's default SMS app with the message pre-filled.
Future<bool> openSms(String intlNumber, String message) async {
  try {
    return await launchUrl(
      smsUri(intlNumber, message),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}
