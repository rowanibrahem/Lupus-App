import 'package:flutter/material.dart';

enum NutritionCondition {
  steroids,
  hypertension,
  diabetes,
  kidney,
  anemia,
  lactoseFree,
}

class MealSuggestion {
  final String mealTitle;
  final String mealDesc;

  const MealSuggestion({
    required this.mealTitle,
    required this.mealDesc,
  });
}

class AiNutritionPlanModel {
  final String summary;
  final List<String> allowedFoods;
  final List<String> avoidFoods;
  final List<MealSuggestion> dailyMeals;
  final List<String> healthySweetSwaps;
  final String medicalNote;
  final bool generatedByAi;
  final DateTime createdAt;

  const AiNutritionPlanModel({
    required this.summary,
    required this.allowedFoods,
    required this.avoidFoods,
    required this.dailyMeals,
    required this.healthySweetSwaps,
    required this.medicalNote,
    required this.generatedByAi,
    required this.createdAt,
  });

  String toShareableText() {
    final buf = StringBuffer()
      ..writeln('🥗 $summary')
      ..writeln('\n✅ المسموح:')
      ..writeln(allowedFoods.map((e) => '• $e').join('\n'))
      ..writeln('\n❌ الممنوع:')
      ..writeln(avoidFoods.map((e) => '• $e').join('\n'))
      ..writeln('\n🍽️ وجبات اليوم:')
      ..writeln(dailyMeals.map((m) => '• ${m.mealTitle}: ${m.mealDesc}').join('\n'))
      ..writeln('\n🍰 بدائل حلويات صحية:')
      ..writeln(healthySweetSwaps.map((e) => '• $e').join('\n'))
      ..writeln('\n💡 $medicalNote');
    return buf.toString();
  }
}

class FoodGuideItemModel {
  final String titleAr;
  final String titleEn;
  final String reasonAr;
  final String reasonEn;
  final bool isAllowed;
  final IconData icon;

  const FoodGuideItemModel({
    required this.titleAr,
    required this.titleEn,
    required this.reasonAr,
    required this.reasonEn,
    required this.isAllowed,
    required this.icon,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String reason(bool isAr) => isAr ? reasonAr : reasonEn;
}

class HealthyDessertModel {
  final String id;
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;
  final int prepMinutes;
  final String caloriesLabelAr;
  final String caloriesLabelEn;
  final List<String> suitableTagsAr;
  final List<String> suitableTagsEn;
  final List<String> ingredientsAr;
  final List<String> ingredientsEn;
  final List<String> stepsAr;
  final List<String> stepsEn;
  final String benefitAr;
  final String benefitEn;
  final IconData icon;
  final Color accentColor;

  const HealthyDessertModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.prepMinutes,
    required this.caloriesLabelAr,
    required this.caloriesLabelEn,
    required this.suitableTagsAr,
    required this.suitableTagsEn,
    required this.ingredientsAr,
    required this.ingredientsEn,
    required this.stepsAr,
    required this.stepsEn,
    required this.benefitAr,
    required this.benefitEn,
    required this.icon,
    required this.accentColor,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String subtitle(bool isAr) => isAr ? subtitleAr : subtitleEn;
  String calories(bool isAr) => isAr ? caloriesLabelAr : caloriesLabelEn;
  List<String> suitableTags(bool isAr) =>
      isAr ? suitableTagsAr : suitableTagsEn;
  List<String> ingredients(bool isAr) => isAr ? ingredientsAr : ingredientsEn;
  List<String> steps(bool isAr) => isAr ? stepsAr : stepsEn;
  String benefit(bool isAr) => isAr ? benefitAr : benefitEn;
}
