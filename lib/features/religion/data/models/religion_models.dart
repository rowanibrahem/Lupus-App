import 'package:flutter/material.dart';

class DhikrItemModel {
  final String id;
  final String textAr;
  final String translationEn;
  final String? benefitAr;
  final String? benefitEn;
  final int repeatCount;

  const DhikrItemModel({
    required this.id,
    required this.textAr,
    required this.translationEn,
    this.benefitAr,
    this.benefitEn,
    this.repeatCount = 1,
  });

  String? benefit(bool isAr) => isAr ? benefitAr : benefitEn;
}

class AdhkarCategoryModel {
  final String id;
  final String titleAr;
  final String titleEn;
  final IconData icon;
  final Color accentColor;
  final List<DhikrItemModel> items;

  const AdhkarCategoryModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.icon,
    required this.accentColor,
    required this.items,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
}

class ScholarTalkModel {
  final String id;
  final String scholarAr;
  final String scholarEn;
  final String titleAr;
  final String titleEn;
  final String topicAr;
  final String topicEn;
  final String youtubeUrl;
  final bool isPodcast;
  final Color accentColor;

  const ScholarTalkModel({
    required this.id,
    required this.scholarAr,
    required this.scholarEn,
    required this.titleAr,
    required this.titleEn,
    required this.topicAr,
    required this.topicEn,
    required this.youtubeUrl,
    this.isPodcast = false,
    required this.accentColor,
  });

  String scholar(bool isAr) => isAr ? scholarAr : scholarEn;
  String title(bool isAr) => isAr ? titleAr : titleEn;
  String topic(bool isAr) => isAr ? topicAr : topicEn;
}

class HijriEventModel {
  final String id;
  final int hijriDay;
  final int hijriMonth; // 1..12
  final String hijriYearLabelAr;
  final String hijriYearLabelEn;
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;

  const HijriEventModel({
    required this.id,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriYearLabelAr,
    required this.hijriYearLabelEn,
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
  });

  String yearLabel(bool isAr) => isAr ? hijriYearLabelAr : hijriYearLabelEn;
  String title(bool isAr) => isAr ? titleAr : titleEn;
  String desc(bool isAr) => isAr ? descAr : descEn;
}
