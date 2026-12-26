import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Builds a `tel:` URI for a saved phone number. Digits are kept (with a
/// leading `+` for international numbers); anything else is stripped.
Uri phoneCallUri(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  final international = raw.trim().startsWith('+') && digits.isNotEmpty;
  return Uri.parse('tel:${international ? '+' : ''}$digits');
}

/// Hands the number to the platform dialer. Returns false when no dialer can
/// handle the link so the caller can show a message instead of failing quietly.
Future<bool> openPhoneDialer(String raw) async {
  if (raw.replaceAll(RegExp(r'\D'), '').isEmpty) return false;
  try {
    return await launchUrl(
      phoneCallUri(raw),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}

/// True on platforms with a phone dialer / SMS app (Android phones).
bool get canUsePhoneApps =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
