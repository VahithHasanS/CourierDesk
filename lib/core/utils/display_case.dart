import 'package:flutter/services.dart';

/// Uppercase formatter for business text entry (names, cities, addresses,
/// remarks, notes, references and tracking ids).
///
/// Applied as the user types so lowercase or mixed-case input becomes capital
/// immediately, including pasted text. Stored historical records are not
/// rewritten; [displayUpper] presents them in capitals instead.
class UpperCaseTextFormatter extends TextInputFormatter {
  const UpperCaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final upper = newValue.text.toUpperCase();
    if (upper.length != newValue.text.length) {
      // Some Unicode characters expand when uppercased (e.g. ß → SS); keep
      // the original value rather than moving the caret unexpectedly.
      return newValue;
    }
    return newValue.copyWith(text: upper);
  }
}

const List<TextInputFormatter> kUppercaseInputFormatters = [
  UpperCaseTextFormatter(),
];

/// Display-case for user-entered business text: historical rows stay as
/// stored, while the UI and printed documents show them in capitals.
String displayUpper(String? value) =>
    value == '' || value == null ? '' : value.toUpperCase();
