import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';

enum DiaryMood { great, good, okay, sad, bad }

extension DiaryMoodX on DiaryMood {
  String get emoji {
    switch (this) {
      case DiaryMood.great:
        return '😄';
      case DiaryMood.good:
        return '🙂';
      case DiaryMood.okay:
        return '😐';
      case DiaryMood.sad:
        return '😔';
      case DiaryMood.bad:
        return '😣';
    }
  }

  Color get color {
    switch (this) {
      case DiaryMood.great:
        return const Color(0xFF16A34A);
      case DiaryMood.good:
        return const Color(0xFF6518C8);
      case DiaryMood.okay:
        return const Color(0xFF0284C7);
      case DiaryMood.sad:
        return const Color(0xFFF59E0B);
      case DiaryMood.bad:
        return const Color(0xFFEB5757);
    }
  }

  String label(AppLocalizations l10n) {
    switch (this) {
      case DiaryMood.great:
        return l10n.tr('سعيد', 'Happy');
      case DiaryMood.good:
        return l10n.tr('كويس', 'Good');
      case DiaryMood.okay:
        return l10n.tr('عادي', 'Okay');
      case DiaryMood.sad:
        return l10n.tr('حزين', 'Sad');
      case DiaryMood.bad:
        return l10n.tr('تعبان', 'Unwell');
    }
  }
}

class DiaryEntryModel {
  final String id;
  final DateTime dateTime;
  final DiaryMood mood;
  final String? title;
  final String content;

  const DiaryEntryModel({
    required this.id,
    required this.dateTime,
    required this.mood,
    required this.content,
    this.title,
  });

  DateTime get normalizedDate =>
      DateTime(dateTime.year, dateTime.month, dateTime.day);

  TimeOfDay get time => TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);

  DiaryEntryModel copyWith({
    DateTime? dateTime,
    DiaryMood? mood,
    String? title,
    String? content,
  }) {
    return DiaryEntryModel(
      id: id,
      dateTime: dateTime ?? this.dateTime,
      mood: mood ?? this.mood,
      title: title ?? this.title,
      content: content ?? this.content,
    );
  }
}
