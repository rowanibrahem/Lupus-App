import 'package:flutter/material.dart';
import 'package:lupus_app/features/diary/data/models/diary_entry_model.dart';
import 'package:uuid/uuid.dart';

class DiaryViewModel extends ChangeNotifier {
  DiaryViewModel._();

  static final DiaryViewModel instance = DiaryViewModel._();

  final Uuid _uuid = const Uuid();
  final List<DiaryEntryModel> _entries = [];

  DiaryMood? _moodFilter;
  String _query = '';

  bool get isEmpty => _entries.isEmpty;
  DiaryMood? get moodFilter => _moodFilter;
  String get query => _query;

  List<DiaryEntryModel> get entries {
    final sorted = List<DiaryEntryModel>.from(_entries)
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return List.unmodifiable(sorted);
  }

  /// Entries after applying the mood filter and search query.
  List<DiaryEntryModel> get filteredEntries {
    final q = _query.trim().toLowerCase();
    return entries.where((e) {
      if (_moodFilter != null && e.mood != _moodFilter) return false;
      if (q.isEmpty) return true;
      return e.content.toLowerCase().contains(q) ||
          (e.title ?? '').toLowerCase().contains(q);
    }).toList();
  }

  int get totalCount => _entries.length;

  int get thisMonthCount {
    final now = DateTime.now();
    return _entries
        .where((e) =>
            e.dateTime.year == now.year && e.dateTime.month == now.month)
        .length;
  }

  /// Consecutive days (ending today or yesterday) with at least one entry.
  int get streak {
    if (_entries.isEmpty) return 0;
    final days = _entries.map((e) => e.normalizedDate).toSet();
    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (days.contains(cursor)) {
      count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  /// Most frequent mood across all entries.
  DiaryMood? get dominantMood {
    if (_entries.isEmpty) return null;
    final counts = <DiaryMood, int>{};
    for (final e in _entries) {
      counts[e.mood] = (counts[e.mood] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  DiaryEntryModel? getById(String id) {
    for (final e in _entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  void setMoodFilter(DiaryMood? mood) {
    _moodFilter = _moodFilter == mood ? null : mood;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  DiaryEntryModel addEntry({
    required DateTime dateTime,
    required DiaryMood mood,
    required String content,
    String? title,
  }) {
    final entry = DiaryEntryModel(
      id: _uuid.v4(),
      dateTime: dateTime,
      mood: mood,
      content: content.trim(),
      title: (title == null || title.trim().isEmpty) ? null : title.trim(),
    );
    _entries.add(entry);
    notifyListeners();
    return entry;
  }

  void updateEntry(DiaryEntryModel updated) {
    final i = _entries.indexWhere((e) => e.id == updated.id);
    if (i == -1) return;
    _entries[i] = updated;
    notifyListeners();
  }

  DiaryEntryModel? deleteEntry(String id) {
    final i = _entries.indexWhere((e) => e.id == id);
    if (i == -1) return null;
    final removed = _entries.removeAt(i);
    notifyListeners();
    return removed;
  }

  void restoreEntry(DiaryEntryModel entry) {
    _entries.add(entry);
    notifyListeners();
  }
}
