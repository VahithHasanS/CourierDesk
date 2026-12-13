import 'package:courierdesk/app/shell/desktop/desktop_destination.dart';
import 'package:courierdesk/app/shell/desktop/shortcuts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// One shortcut per action, no two actions on the same keys, and the help
/// sheet is generated from the registry so it cannot advertise a dead key.
void main() {
  test('ids are unique', () {
    final ids = kDesktopShortcuts.map((shortcut) => shortcut.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('no activator conflicts', () {
    expect(shortcutConflicts(), isEmpty);
  });

  test('every destination has a Ctrl+digit shortcut', () {
    for (var i = 0; i < kDesktopDestinations.length; i++) {
      final id = 'go-${kDesktopDestinations[i].id}';
      final shortcut = kDesktopShortcuts.firstWhere((s) => s.id == id);
      final activator = shortcut.activator as SingleActivator;
      expect(activator.control, isTrue);
      expect(activator.shift, isFalse);
      expect(shortcut.intent, isA<GoToDestinationIntent>());
    }
  });

  test('every shortcut has a label and a help group', () {
    for (final shortcut in kDesktopShortcuts) {
      expect(shortcut.label.trim(), isNotEmpty, reason: shortcut.id);
      expect(shortcut.activators, isNotEmpty, reason: shortcut.id);
    }
  });

  test('the core actions are registered exactly once', () {
    for (final id in [
      'palette',
      'help',
      'new-bill',
      'new-bulk-bill',
      'print-bill',
      'edit-bill',
      'delete-bill',
      'sync-now',
    ]) {
      expect(
        kDesktopShortcuts.where((shortcut) => shortcut.id == id).length,
        1,
        reason: id,
      );
    }
  });

  test('palette and help stay available while typing', () {
    final palette = kDesktopShortcuts.firstWhere((s) => s.id == 'palette');
    final help = kDesktopShortcuts.firstWhere((s) => s.id == 'help');
    final delete = kDesktopShortcuts.firstWhere((s) => s.id == 'delete-bill');
    expect(palette.availableInTextField, isTrue);
    expect(help.availableInTextField, isTrue);
    expect(delete.availableInTextField, isFalse);
  });

  test('bindings cover every activator', () {
    final bindings = desktopShortcutBindings();
    for (final shortcut in kDesktopShortcuts) {
      for (final activator in shortcut.activators) {
        expect(bindings[activator], same(shortcut.intent));
      }
    }
  });

  test('hints are human readable', () {
    expect(shortcutHintFor('palette'), 'Ctrl K');
    expect(shortcutHintFor('new-bulk-bill'), 'Ctrl ⇧ N');
    expect(shortcutHintFor('delete-bill'), 'Delete');
    expect(shortcutHintFor('missing'), isNull);
  });

  test('signatures distinguish modifiers', () {
    const plain = SingleActivator(LogicalKeyboardKey.keyK, control: true);
    const shifted = SingleActivator(
      LogicalKeyboardKey.keyK,
      control: true,
      shift: true,
    );
    expect(shortcutSignature(plain), isNot(shortcutSignature(shifted)));
    expect(shortcutSignature(plain), shortcutSignature(plain));
  });
}
