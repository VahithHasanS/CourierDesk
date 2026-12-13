import 'package:courierdesk/core/command_palette/command_item.dart';
import 'package:courierdesk/core/command_palette/matcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The palette matcher decides what Enter runs, so its ranking is pinned:
/// an exact identifier must beat a vague word match.
void main() {
  group('fuzzyScore', () {
    test('an empty query matches everything with score 0', () {
      expect(fuzzyScore('', 'Bills'), 0);
      expect(fuzzyScore('   ', 'Bills'), 0);
    });

    test('is case-insensitive', () {
      expect(fuzzyScore('BILLS', 'bills'), fuzzyScore('bills', 'Bills'));
    });

    test('ranks exact > prefix > word boundary > substring', () {
      final exact = fuzzyScore('bills', 'bills')!;
      final prefix = fuzzyScore('bil', 'bills')!;
      final boundary = fuzzyScore('cust', 'Selected customers')!;
      final substring = fuzzyScore('ust', 'customers')!;
      expect(exact, greaterThan(prefix));
      expect(prefix, greaterThan(boundary));
      expect(boundary, greaterThan(substring));
    });

    test('a subsequence still matches but ranks below a substring', () {
      final subsequence = fuzzyScore('nbl', 'New bill')!;
      expect(subsequence, greaterThan(0));
      expect(subsequence, lessThan(fuzzyScore('bill', 'New bill')!));
    });

    test('returns null when a character is missing', () {
      expect(fuzzyScore('xyz', 'Bills'), isNull);
      expect(fuzzyScore('billz', 'Bills'), isNull);
    });

    test('never divides by an empty candidate', () {
      expect(fuzzyScore('a', ''), isNull);
    });
  });

  CommandItem item(
    String label, {
    String id = 'x',
    String? subtitle,
    List<String> keywords = const [],
    CommandGroup group = CommandGroup.bills,
  }) => CommandItem(
    id: id,
    label: label,
    subtitle: subtitle,
    keywords: keywords,
    icon: Icons.circle,
    group: group,
    onRun: () {},
  );

  test('a keyword hit outranks an incidental label hit', () {
    final phoneHit = commandScore(
      item('Ravi', keywords: ['9876543210']),
      '9876543210',
    )!;
    final labelHit = commandScore(item('Ravi Kumar'), 'ravi')!;
    expect(phoneHit, greaterThan(labelHit));
  });

  test('commandScore uses the best field', () {
    final value = commandScore(
      item(
        'CD-2612-0001',
        subtitle: 'Ravi · to Chennai',
        keywords: ['NKL637001'],
      ),
      'chennai',
    );
    expect(value, isNotNull);
  });

  group('rankCommands', () {
    test('empty query keeps the input order', () {
      final items = [
        item('Bills', id: 'a', group: CommandGroup.goTo),
        item('Customers', id: 'b', group: CommandGroup.goTo),
      ];
      expect(rankCommands(items, '').map((item) => item.id), ['a', 'b']);
    });

    test('groups keep their palette order', () {
      final items = [
        item('New bill', id: 'action', group: CommandGroup.actions),
        item('Bills', id: 'go', group: CommandGroup.goTo),
        item('Bill CD-2612-0001', id: 'bill', group: CommandGroup.bills),
      ];
      expect(rankCommands(items, 'bill').map((item) => item.id), [
        'bill',
        'go',
        'action',
      ]);
    });

    test('inside a group the best match comes first', () {
      final items = [
        item('Ravi Kumar', id: 'weak', group: CommandGroup.customers),
        item('Ravi', id: 'exact', group: CommandGroup.customers),
      ];
      expect(rankCommands(items, 'ravi').first.id, 'exact');
    });

    test('non-matching items disappear', () {
      final items = [item('Bills', id: 'a'), item('Customers', id: 'b')];
      expect(rankCommands(items, 'zzz'), isEmpty);
    });
  });

  group('applyRecents', () {
    test('moves recents to the front in recent order', () {
      final items = [
        item('Bills', id: 'a', group: CommandGroup.goTo),
        item('Customers', id: 'b', group: CommandGroup.goTo),
        item('Money', id: 'c', group: CommandGroup.goTo),
      ];
      final result = applyRecents(items, ['c', 'a']);
      expect(result.map((item) => item.id), ['c', 'a', 'b']);
      expect(result.first.group, CommandGroup.recent);
    });

    test('unknown ids are ignored', () {
      final items = [item('Bills', id: 'a')];
      expect(applyRecents(items, ['gone']).single.id, 'a');
    });

    test('an empty recent list changes nothing', () {
      final items = [item('Bills', id: 'a')];
      expect(applyRecents(items, const []), same(items));
    });
  });
}
