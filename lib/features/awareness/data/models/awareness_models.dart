import 'package:flutter/material.dart';

class LupusTypeModel {
  final String id;
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;
  final IconData icon;
  final Color accentColor;

  const LupusTypeModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
    required this.icon,
    required this.accentColor,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String desc(bool isAr) => isAr ? descAr : descEn;
}

class AwarenessSymptomModel {
  final String id;
  final String titleAr;
  final String titleEn;
  final String shortDescAr;
  final String shortDescEn;
  final String detailsAr;
  final String detailsEn;
  final List<String> causesAr;
  final List<String> causesEn;
  final List<String> precautionsAr;
  final List<String> precautionsEn;
  final String whenToSeeDoctorAr;
  final String whenToSeeDoctorEn;
  final String sourceName;
  final IconData icon;
  final Color accentColor;

  const AwarenessSymptomModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.shortDescAr,
    required this.shortDescEn,
    required this.detailsAr,
    required this.detailsEn,
    required this.causesAr,
    required this.causesEn,
    required this.precautionsAr,
    required this.precautionsEn,
    required this.whenToSeeDoctorAr,
    required this.whenToSeeDoctorEn,
    required this.sourceName,
    required this.icon,
    required this.accentColor,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String shortDesc(bool isAr) => isAr ? shortDescAr : shortDescEn;
  String details(bool isAr) => isAr ? detailsAr : detailsEn;
  List<String> causes(bool isAr) => isAr ? causesAr : causesEn;
  List<String> precautions(bool isAr) => isAr ? precautionsAr : precautionsEn;
  String whenToSeeDoctor(bool isAr) =>
      isAr ? whenToSeeDoctorAr : whenToSeeDoctorEn;
}

class LupusTriggerModel {
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;
  final IconData icon;
  final Color accentColor;

  const LupusTriggerModel({
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
    required this.icon,
    required this.accentColor,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String desc(bool isAr) => isAr ? descAr : descEn;
}

class DiagnosticTestInfoModel {
  final String name;
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;

  const DiagnosticTestInfoModel({
    required this.name,
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String desc(bool isAr) => isAr ? descAr : descEn;
}

class CommonMedInfoModel {
  final String nameAr;
  final String nameEn;
  final String roleAr;
  final String roleEn;
  final Color accentColor;

  const CommonMedInfoModel({
    required this.nameAr,
    required this.nameEn,
    required this.roleAr,
    required this.roleEn,
    required this.accentColor,
  });

  String name(bool isAr) => isAr ? nameAr : nameEn;
  String role(bool isAr) => isAr ? roleAr : roleEn;
}

class LifestyleRuleModel {
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;
  final bool isRecommended;
  final IconData icon;

  const LifestyleRuleModel({
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
    required this.isRecommended,
    required this.icon,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String desc(bool isAr) => isAr ? descAr : descEn;
}

class AwarenessArticleModel {
  final String id;
  final String titleAr;
  final String titleEn;
  final String summaryAr;
  final String summaryEn;
  final List<String> paragraphsAr;
  final List<String> paragraphsEn;
  final List<String> takeawaysAr;
  final List<String> takeawaysEn;
  final String categoryAr;
  final String categoryEn;
  final int readMinutes;
  final String sourceName;
  final String sourceUrl;
  final IconData icon;
  final Color accentColor;

  const AwarenessArticleModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.summaryAr,
    required this.summaryEn,
    required this.paragraphsAr,
    required this.paragraphsEn,
    required this.takeawaysAr,
    required this.takeawaysEn,
    required this.categoryAr,
    required this.categoryEn,
    required this.readMinutes,
    required this.sourceName,
    required this.sourceUrl,
    required this.icon,
    required this.accentColor,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String summary(bool isAr) => isAr ? summaryAr : summaryEn;
  List<String> paragraphs(bool isAr) => isAr ? paragraphsAr : paragraphsEn;
  List<String> takeaways(bool isAr) => isAr ? takeawaysAr : takeawaysEn;
  String category(bool isAr) => isAr ? categoryAr : categoryEn;
}

class MythFactModel {
  final String id;
  final String mythAr;
  final String mythEn;
  final String factAr;
  final String factEn;
  final String sourceName;

  const MythFactModel({
    required this.id,
    required this.mythAr,
    required this.mythEn,
    required this.factAr,
    required this.factEn,
    required this.sourceName,
  });

  String myth(bool isAr) => isAr ? mythAr : mythEn;
  String fact(bool isAr) => isAr ? factAr : factEn;
}

class ShareableLupusMessageModel {
  final String id;
  final String tagAr;
  final String tagEn;
  final String textAr;
  final String textEn;
  final List<Color> lightGradient;
  final List<Color> darkGradient;
  final IconData icon;

  const ShareableLupusMessageModel({
    required this.id,
    required this.tagAr,
    required this.tagEn,
    required this.textAr,
    required this.textEn,
    required this.lightGradient,
    required this.darkGradient,
    required this.icon,
  });

  String tag(bool isAr) => isAr ? tagAr : tagEn;
  String text(bool isAr) => isAr ? textAr : textEn;
}
