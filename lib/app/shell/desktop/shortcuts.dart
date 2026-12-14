import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'desktop_destination.dart';

/// Sections of the shortcut help sheet.
enum ShortcutGroup {
  navigation('Navigation'),
  bills('Bills'),
  data('Data'),
  general('General');

  const ShortcutGroup(this.label);

  final String label;
}

// ---------------------------------------------------------------------------
// Intents: what a shortcut asks the focused part of the app to do.
// ---------------------------------------------------------------------------

/// Switch the shell to the destination at [index].
class GoToDestinationIntent extends Intent {
  const GoToDestinationIntent(this.index);

  final int index;
}

class OpenPaletteIntent extends Intent {
  const OpenPaletteIntent();
}

class OpenShortcutHelpIntent extends Intent {
  const OpenShortcutHelpIntent();
}

/// Open the composer; [bulk] picks the bulk bill form.
class NewBillIntent extends Intent {
  const NewBillIntent({this.bulk = false});

  final bool bulk;
}

/// Push local changes and pull the server's now.
class SyncNowIntent extends Intent {
  const SyncNowIntent();
}

/// Print / edit / delete the bill currently selected in the Bills workspace.
class PrintSelectedBillIntent extends Intent {
  const PrintSelectedBillIntent();
}

class EditSelectedBillIntent extends Intent {
  const EditSelectedBillIntent();
}

class DeleteSelectedBillIntent extends Intent {
  const DeleteSelectedBillIntent();
}

// ---------------------------------------------------------------------------
// Registry
// ---------------------------------------------------------------------------

/// One documented shortcut. The help sheet is generated from this list, so a
/// shortcut that is not here is not advertised, and one that is here is wired.
@immutable
class DesktopShortcut {
  const DesktopShortcut({
    required this.id,
    required this.group,
    required this.label,
    required this.activators,
    required this.intent,
    this.description,
    this.availableInTextField = false,
  });

  final String id;
  final ShortcutGroup group;
  final String label;
  final String? description;
  final List<ShortcutActivator> activators;
  final Intent intent;

  /// Whether the shortcut may fire while a text field has focus (the palette
  /// and help are safe; Delete is not).
  final bool availableInTextField;

  /// Primary activator, for compact hints like the palette footer.
  ShortcutActivator get activator => activators.first;
}

/// Human label for an activator: `Ctrl K`, `Ctrl ⇧ N`, `Ctrl /`, `Delete`.
String describeActivator(ShortcutActivator activator) {
  if (activator is! SingleActivator) return activator.toString();
  final parts = <String>[
    if (activator.control) 'Ctrl',
    if (activator.alt) 'Alt',
    if (activator.shift) '⇧',
    if (activator.meta) 'Meta',
    _keyLabel(activator.trigger),
  ];
  return parts.join(' ');
}

String _keyLabel(LogicalKeyboardKey key) {
  final label = key.keyLabel;
  if (label.isNotEmpty) return label;
  return key.debugName ?? '?';
}

/// Canonical identity of an activator, used for conflict detection.
String shortcutSignature(ShortcutActivator activator) {
  if (activator is! SingleActivator) return activator.toString();
  return [
    activator.trigger.keyId,
    activator.control,
    activator.shift,
    activator.alt,
    activator.meta,
  ].join('|');
}

const List<LogicalKeyboardKey> _destinationKeys = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8,
  LogicalKeyboardKey.digit9,
  LogicalKeyboardKey.digit0,
];

/// Every desktop shortcut, grouped for the help sheet.
///
/// Destination shortcuts are generated from [kDesktopDestinations] so the
/// number always matches the rail.
final List<DesktopShortcut> kDesktopShortcuts = [
  for (var i = 0; i < kDesktopDestinations.length; i++)
    DesktopShortcut(
      id: 'go-${kDesktopDestinations[i].id}',
      group: ShortcutGroup.navigation,
      label: 'Go to ${kDesktopDestinations[i].label}',
      activators: [SingleActivator(_destinationKeys[i], control: true)],
      intent: GoToDestinationIntent(i),
    ),
  DesktopShortcut(
    id: 'palette',
    group: ShortcutGroup.navigation,
    label: 'Search and commands',
    description: 'Bills, customers, complaints, expenses and actions',
    activators: const [
      SingleActivator(LogicalKeyboardKey.keyK, control: true),
      SingleActivator(LogicalKeyboardKey.keyK, meta: true),
    ],
    intent: const OpenPaletteIntent(),
    availableInTextField: true,
  ),
  DesktopShortcut(
    id: 'help',
    group: ShortcutGroup.navigation,
    label: 'Keyboard shortcuts',
    activators: const [
      SingleActivator(LogicalKeyboardKey.slash, control: true),
    ],
    intent: const OpenShortcutHelpIntent(),
    availableInTextField: true,
  ),
  DesktopShortcut(
    id: 'new-bill',
    group: ShortcutGroup.bills,
    label: 'New bill',
    activators: const [SingleActivator(LogicalKeyboardKey.keyN, control: true)],
    intent: const NewBillIntent(),
  ),
  DesktopShortcut(
    id: 'new-bulk-bill',
    group: ShortcutGroup.bills,
    label: 'New bulk bill',
    activators: const [
      SingleActivator(LogicalKeyboardKey.keyN, control: true, shift: true),
    ],
    intent: const NewBillIntent(bulk: true),
  ),
  DesktopShortcut(
    id: 'print-bill',
    group: ShortcutGroup.bills,
    label: 'Print selected bill',
    description: 'Bills workspace: the bill selected in the list',
    activators: const [SingleActivator(LogicalKeyboardKey.keyP, control: true)],
    intent: const PrintSelectedBillIntent(),
  ),
  DesktopShortcut(
    id: 'edit-bill',
    group: ShortcutGroup.bills,
    label: 'Edit selected bill',
    activators: const [SingleActivator(LogicalKeyboardKey.keyE, control: true)],
    intent: const EditSelectedBillIntent(),
  ),
  DesktopShortcut(
    id: 'delete-bill',
    group: ShortcutGroup.bills,
    label: 'Delete selected bill',
    description: 'Asks for confirmation',
    activators: const [SingleActivator(LogicalKeyboardKey.delete)],
    intent: const DeleteSelectedBillIntent(),
  ),
  DesktopShortcut(
    id: 'sync-now',
    group: ShortcutGroup.data,
    label: 'Sync now',
    activators: const [SingleActivator(LogicalKeyboardKey.keyR, control: true)],
    intent: const SyncNowIntent(),
  ),
];

/// The `Shortcuts` map for the shell.
Map<ShortcutActivator, Intent> desktopShortcutBindings() => {
  for (final shortcut in kDesktopShortcuts)
    for (final activator in shortcut.activators) activator: shortcut.intent,
};

/// Ids whose activators collide (empty when the registry is healthy).
///
/// Two shortcuts on the same keys would make one of them unreachable and the
/// help sheet dishonest, so the test suite fails on any conflict.
List<String> shortcutConflicts() {
  final seen = <String, String>{};
  final conflicts = <String>[];
  for (final shortcut in kDesktopShortcuts) {
    for (final activator in shortcut.activators) {
      final signature = shortcutSignature(activator);
      final other = seen[signature];
      if (other != null && other != shortcut.id) {
        conflicts.add(
          '$other ↔ ${shortcut.id} (${describeActivator(activator)})',
        );
      } else {
        seen[signature] = shortcut.id;
      }
    }
  }
  return conflicts;
}

/// Shortcut hint for a command id, or null.
String? shortcutHintFor(String id) {
  for (final shortcut in kDesktopShortcuts) {
    if (shortcut.id == id) return describeActivator(shortcut.activator);
  }
  return null;
}
