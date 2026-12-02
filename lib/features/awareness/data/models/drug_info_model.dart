import 'package:flutter/material.dart';

enum DrugSafetyLevel {
  coreLupus,
  supervised,
  caution,
  supportive,
}

class DrugInfoModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String scientificName;
  final String categoryAr;
  final String categoryEn;
  final String roleAr;
  final String roleEn;
  final List<String> precautionsAr;
  final List<String> precautionsEn;
  final List<String> sideEffectsAr;
  final List<String> sideEffectsEn;
  final String howToTakeAr;
  final String howToTakeEn;
  final String pregnancyInfoAr;
  final String pregnancyInfoEn;
  final DrugSafetyLevel safetyLevel;
  final String sourceName;
  final bool isFromOpenFda;
  final Color accentColor;

  const DrugInfoModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.scientificName,
    required this.categoryAr,
    required this.categoryEn,
    required this.roleAr,
    required this.roleEn,
    required this.precautionsAr,
    required this.precautionsEn,
    required this.sideEffectsAr,
    required this.sideEffectsEn,
    required this.howToTakeAr,
    required this.howToTakeEn,
    required this.pregnancyInfoAr,
    required this.pregnancyInfoEn,
    required this.safetyLevel,
    required this.sourceName,
    this.isFromOpenFda = false,
    required this.accentColor,
  });

  String name(bool isAr) => isAr ? nameAr : nameEn;
  String category(bool isAr) => isAr ? categoryAr : categoryEn;
  String role(bool isAr) => isAr ? roleAr : roleEn;
  List<String> precautions(bool isAr) => isAr ? precautionsAr : precautionsEn;
  List<String> sideEffects(bool isAr) => isAr ? sideEffectsAr : sideEffectsEn;
  String howToTake(bool isAr) => isAr ? howToTakeAr : howToTakeEn;
  String pregnancyInfo(bool isAr) => isAr ? pregnancyInfoAr : pregnancyInfoEn;

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return nameAr.toLowerCase().contains(q) ||
        nameEn.toLowerCase().contains(q) ||
        scientificName.toLowerCase().contains(q) ||
        categoryAr.toLowerCase().contains(q) ||
        categoryEn.toLowerCase().contains(q);
  }
}
