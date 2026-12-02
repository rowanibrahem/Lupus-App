import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lupus_app/features/religion/data/models/religion_models.dart';
import 'package:lupus_app/features/religion/data/seed/religion_seed_data.dart';
import 'package:lupus_app/features/religion/data/services/hijri_calendar_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReligionViewModel extends ChangeNotifier {
  ReligionViewModel._() {
    _loadPrefs();
  }

  static final ReligionViewModel instance = ReligionViewModel._();

  // ── Search & Custom Talks ────────────────────────────────────────────────
  String _adhkarSearchQuery = '';
  final List<ScholarTalkModel> _talks = [
    ...ReligionSeedData.scholarTalks,
  ];

  String get adhkarSearchQuery => _adhkarSearchQuery;
  List<AdhkarCategoryModel> get allCategories => ReligionSeedData.adhkarCategories;
  List<ScholarTalkModel> get talks => List.unmodifiable(_talks);

  void setAdhkarSearchQuery(String query) {
    if (_adhkarSearchQuery == query) return;
    _adhkarSearchQuery = query;
    notifyListeners();
  }

  List<AdhkarCategoryModel> get filteredCategories {
    final q = _adhkarSearchQuery.trim().toLowerCase();
    if (q.isEmpty) return allCategories;
    return allCategories.where((cat) {
      if (cat.titleAr.toLowerCase().contains(q) ||
          cat.titleEn.toLowerCase().contains(q)) {
        return true;
      }
      return cat.items.any(
        (d) =>
            d.textAr.toLowerCase().contains(q) ||
            d.translationEn.toLowerCase().contains(q),
      );
    }).toList();
  }

  AdhkarCategoryModel? getCategoryById(String id) {
    for (final c in allCategories) {
      if (c.id == id) return c;
    }
    return null;
  }

  void addCustomTalk({
    required String scholar,
    required String title,
    required String youtubeUrl,
    bool isPodcast = false,
  }) {
    _talks.insert(
      0,
      ScholarTalkModel(
        id: 'custom_talk_${DateTime.now().millisecondsSinceEpoch}',
        scholarAr: scholar.trim(),
        scholarEn: scholar.trim(),
        titleAr: title.trim(),
        titleEn: title.trim(),
        topicAr: isPodcast ? 'بودكاست مضاف' : 'فيديو مضاف',
        topicEn: isPodcast ? 'Added Podcast' : 'Added Video',
        youtubeUrl: youtubeUrl.trim(),
        isPodcast: isPodcast,
        accentColor: const Color(0xFF7C3AED),
      ),
    );
    notifyListeners();
  }

  // ── Adhkar Counters (per dhikr item) ─────────────────────────────────────
  final Map<String, int> _dhikrProgress = {};

  int progressFor(String dhikrId) => _dhikrProgress[dhikrId] ?? 0;

  void incrementDhikr(DhikrItemModel item) {
    final current = progressFor(item.id);
    if (current >= item.repeatCount) return;
    _dhikrProgress[item.id] = current + 1;
    HapticFeedback.lightImpact();
    notifyListeners();
  }

  void resetCategory(AdhkarCategoryModel category) {
    for (final item in category.items) {
      _dhikrProgress.remove(item.id);
    }
    notifyListeners();
  }

  // ── Floating Electronic Tasbih State ─────────────────────────────────────
  int _selectedTasbihIndex = 0;
  int _currentTasbihCount = 0;
  int _totalTasbihCount = 0;
  bool _floatingTasbihEnabled = false;
  Color _tasbihColor = const Color(0xFF2E6B4E);
  double _tasbihScale = 1.0; // 0.75 .. 1.25
  double _tasbihOpacity = 0.95; // 0.45 .. 1.0

  int get selectedTasbihIndex => _selectedTasbihIndex;
  int get currentTasbihCount => _currentTasbihCount;
  int get totalTasbihCount => _totalTasbihCount;
  bool get floatingTasbihEnabled => _floatingTasbihEnabled;
  Color get tasbihColor => _tasbihColor;
  double get tasbihScale => _tasbihScale;
  double get tasbihOpacity => _tasbihOpacity;

  ({String ar, String en}) get currentTasbihPhrase =>
      ReligionSeedData.tasbihPhrases[_selectedTasbihIndex];

  void nextTasbihPhrase() {
    _selectedTasbihIndex =
        (_selectedTasbihIndex + 1) % ReligionSeedData.tasbihPhrases.length;
    _currentTasbihCount = 0;
    _savePrefs();
    notifyListeners();
  }

  void previousTasbihPhrase() {
    _selectedTasbihIndex = (_selectedTasbihIndex - 1 +
            ReligionSeedData.tasbihPhrases.length) %
        ReligionSeedData.tasbihPhrases.length;
    _currentTasbihCount = 0;
    _savePrefs();
    notifyListeners();
  }

  void incrementTasbih() {
    _currentTasbihCount++;
    _totalTasbihCount++;
    HapticFeedback.selectionClick();
    _savePrefs();
    notifyListeners();
  }

  void resetCurrentTasbih() {
    _currentTasbihCount = 0;
    _savePrefs();
    notifyListeners();
  }

  void setFloatingTasbihEnabled(bool enabled) {
    _floatingTasbihEnabled = enabled;
    _savePrefs();
    notifyListeners();
  }

  void setTasbihColor(Color color) {
    _tasbihColor = color;
    _savePrefs();
    notifyListeners();
  }

  void setTasbihScale(double scale) {
    _tasbihScale = scale.clamp(0.75, 1.25);
    _savePrefs();
    notifyListeners();
  }

  void setTasbihOpacity(double opacity) {
    _tasbihOpacity = opacity.clamp(0.45, 1.0);
    _savePrefs();
    notifyListeners();
  }

  // ── Popup Adhkar on Screen State ─────────────────────────────────────────
  bool _popupAdhkarEnabled = false;
  Color _popupColor = const Color(0xFF0E2346); // Royal Navy default
  double _popupOpacity = 0.96; // 0.4 .. 1.0
  int _popupIntervalSeconds = 120; // 30, 120, 300, 900
  int _popupSequenceIndex = 0;
  Timer? _popupTimer;

  ({String ar, String en, int repeat})? _activePopupDhikr;

  bool get popupAdhkarEnabled => _popupAdhkarEnabled;
  Color get popupColor => _popupColor;
  double get popupOpacity => _popupOpacity;
  int get popupIntervalSeconds => _popupIntervalSeconds;
  ({String ar, String en, int repeat})? get activePopupDhikr =>
      _activePopupDhikr;

  void setPopupAdhkarEnabled(bool enabled) {
    _popupAdhkarEnabled = enabled;
    _restartPopupTimer();
    _savePrefs();
    notifyListeners();
  }

  void setPopupColor(Color color) {
    _popupColor = color;
    _savePrefs();
    notifyListeners();
  }

  void setPopupOpacity(double opacity) {
    _popupOpacity = opacity.clamp(0.4, 1.0);
    _savePrefs();
    notifyListeners();
  }

  void setPopupIntervalSeconds(int seconds) {
    _popupIntervalSeconds = seconds;
    _restartPopupTimer();
    _savePrefs();
    notifyListeners();
  }

  void showPopupNow() {
    final pool = ReligionSeedData.popupDhikrPool;
    _activePopupDhikr = pool[_popupSequenceIndex % pool.length];
    _popupSequenceIndex++;
    notifyListeners();
  }

  void dismissActivePopup() {
    if (_activePopupDhikr == null) return;
    _activePopupDhikr = null;
    notifyListeners();
  }

  void _restartPopupTimer() {
    _popupTimer?.cancel();
    _popupTimer = null;
    if (!_popupAdhkarEnabled) return;
    _popupTimer = Timer.periodic(
      Duration(seconds: _popupIntervalSeconds),
      (_) => showPopupNow(),
    );
  }

  // ── Hijri Today & Events ─────────────────────────────────────────────────
  HijriDate get todayHijri => HijriDate.fromGregorian(DateTime.now());

  HijriEventModel get todayHighlightedEvent {
    final hijri = todayHijri;
    for (final ev in ReligionSeedData.hijriEvents) {
      if (ev.hijriMonth == hijri.month) return ev;
    }
    return ReligionSeedData.hijriEvents.first;
  }

  List<HijriEventModel> eventsForMonth(int month) {
    return ReligionSeedData.hijriEvents
        .where((e) => e.hijriMonth == month)
        .toList();
  }

  ({String ar, String en}) get todayBenefit {
    final idx = DateTime.now().day % ReligionSeedData.dailyBenefits.length;
    return ReligionSeedData.dailyBenefits[idx];
  }

  // ── SharedPreferences Persistence ────────────────────────────────────────
  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _selectedTasbihIndex = prefs.getInt('rel_tasbih_idx') ?? 0;
      _currentTasbihCount = prefs.getInt('rel_tasbih_curr') ?? 0;
      _totalTasbihCount = prefs.getInt('rel_tasbih_total') ?? 0;
      _floatingTasbihEnabled = prefs.getBool('rel_tasbih_float') ?? false;
      final tColor = prefs.getInt('rel_tasbih_color');
      if (tColor != null) _tasbihColor = Color(tColor);
      _tasbihScale = prefs.getDouble('rel_tasbih_scale') ?? 1.0;
      _tasbihOpacity = prefs.getDouble('rel_tasbih_opacity') ?? 0.95;

      _popupAdhkarEnabled = prefs.getBool('rel_popup_enabled') ?? false;
      final pColor = prefs.getInt('rel_popup_color');
      if (pColor != null) _popupColor = Color(pColor);
      _popupOpacity = prefs.getDouble('rel_popup_opacity') ?? 0.96;
      _popupIntervalSeconds = prefs.getInt('rel_popup_interval') ?? 120;

      if (_popupAdhkarEnabled) {
        _restartPopupTimer();
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _savePrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('rel_tasbih_idx', _selectedTasbihIndex);
      await prefs.setInt('rel_tasbih_curr', _currentTasbihCount);
      await prefs.setInt('rel_tasbih_total', _totalTasbihCount);
      await prefs.setBool('rel_tasbih_float', _floatingTasbihEnabled);
      await prefs.setInt('rel_tasbih_color', _tasbihColor.toARGB32());
      await prefs.setDouble('rel_tasbih_scale', _tasbihScale);
      await prefs.setDouble('rel_tasbih_opacity', _tasbihOpacity);

      await prefs.setBool('rel_popup_enabled', _popupAdhkarEnabled);
      await prefs.setInt('rel_popup_color', _popupColor.toARGB32());
      await prefs.setDouble('rel_popup_opacity', _popupOpacity);
      await prefs.setInt('rel_popup_interval', _popupIntervalSeconds);
    } catch (_) {}
  }
}
