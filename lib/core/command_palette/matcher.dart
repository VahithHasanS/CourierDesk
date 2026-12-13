import 'command_item.dart';

/// Scores how well [query] matches [candidate]; null when it does not.
///
/// Higher is better and the bands are deliberately far apart so an exact bill
/// number always beats a vague word match:
///
/// - exact (case-insensitive)            1000
/// - prefix                             900 − length penalty
/// - word boundary (any word starts)     800 − length penalty
/// - substring                          700 − position penalty
/// - subsequence (chars in order)        500 − gap penalty
///
/// Empty query scores 0 for everything (the caller keeps its original order).
int? fuzzyScore(String query, String candidate) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return 0;
  final haystack = candidate.toLowerCase();
  if (haystack.isEmpty) return null;

  if (haystack == needle) return 1000;

  if (haystack.startsWith(needle)) {
    return 900 - (haystack.length - needle.length).clamp(0, 99);
  }

  for (var i = 0; i < haystack.length; i++) {
    final boundary = i == 0 || !_isWordChar(haystack[i - 1]);
    if (boundary && haystack.startsWith(needle, i)) {
      return 800 - (haystack.length - needle.length).clamp(0, 99);
    }
  }

  final index = haystack.indexOf(needle);
  if (index >= 0) return 700 - index.clamp(0, 99);

  // Subsequence: every query character in order, penalised by gaps.
  var cursor = 0;
  var first = -1;
  var gaps = 0;
  var last = -1;
  for (var i = 0; i < needle.length; i++) {
    final found = haystack.indexOf(needle[i], cursor);
    if (found < 0) return null;
    if (first < 0) first = found;
    if (last >= 0) gaps += found - last - 1;
    last = found;
    cursor = found + 1;
  }
  return (500 - gaps * 4 - first).clamp(1, 499);
}

bool _isWordChar(String char) => RegExp(r'[a-z0-9]').hasMatch(char);

/// Best score of a command across all its searchable fields.
///
/// The label is the primary field; identifiers and phone numbers in [keywords]
/// weigh slightly more than the subtitle so "9876543210" finds the customer
/// even when the phone is not displayed.
int? commandScore(CommandItem item, String query) {
  var best = fuzzyScore(query, item.label);
  final subtitle = fuzzyScore(query, item.subtitle ?? '');
  if (subtitle != null && (best == null || subtitle > best)) best = subtitle;

  var keywordBest = -1;
  for (final keyword in item.keywords) {
    final score = fuzzyScore(query, keyword);
    if (score != null && score > keywordBest) keywordBest = score;
  }
  if (keywordBest >= 0 && (best == null || keywordBest + 10 > best)) {
    // A keyword hit (bill no, phone, tracking id) gets a small bump so an
    // identifier beats an incidental word match in the label.
    return keywordBest + 10;
  }
  return best;
}

/// Filters and ranks [items] for [query], keeping the palette's group order.
///
/// Inside a group the best match comes first; empty groups disappear.
List<CommandItem> rankCommands(List<CommandItem> items, String query) {
  final scored = <(CommandItem, int, int)>[];
  for (var i = 0; i < items.length; i++) {
    final score = commandScore(items[i], query);
    if (score != null) scored.add((items[i], score, i));
  }
  scored.sort((a, b) {
    final group = a.$1.group.index.compareTo(b.$1.group.index);
    if (group != 0) return group;
    final score = b.$2.compareTo(a.$2);
    return score != 0 ? score : a.$3.compareTo(b.$3);
  });
  return [for (final entry in scored) entry.$1];
}

/// Moves [recentIds] to the front as [CommandGroup.recent] entries and drops
/// their duplicates from the other groups.
///
/// Used when the palette opens with an empty query, like a launcher's
/// "recently used" section.
List<CommandItem> applyRecents(
  List<CommandItem> items,
  List<String> recentIds,
) {
  if (recentIds.isEmpty) return items;
  final byId = {for (final item in items) item.id: item};
  final recent = <CommandItem>[];
  for (final id in recentIds) {
    final item = byId[id];
    if (item != null) {
      recent.add(
        CommandItem(
          id: item.id,
          label: item.label,
          subtitle: item.subtitle,
          icon: item.icon,
          group: CommandGroup.recent,
          onRun: item.onRun,
          shortcut: item.shortcut,
          keywords: item.keywords,
        ),
      );
    }
  }
  final recentSet = {for (final item in recent) item.id};
  return [
    ...recent,
    for (final item in items)
      if (!recentSet.contains(item.id)) item,
  ];
}
