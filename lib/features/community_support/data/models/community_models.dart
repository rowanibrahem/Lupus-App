import 'package:flutter/material.dart';

enum CommunityUserRole { donor, charity }

enum DonationPaymentMethod { creditCard, vodafoneCash }

enum MedicalCaseType { medicine, bloodDonation }

enum CaseUrgency { urgent, normal }

enum ContactMethodType { website, phone, email }

class CommunityServiceItem {
  final String label;
  final IconData icon;
  final int? targetTabIndex;

  const CommunityServiceItem({
    required this.label,
    required this.icon,
    this.targetTabIndex,
  });
}

class CommunityContactMethod {
  final String label;
  final IconData icon;
  final ContactMethodType type;

  const CommunityContactMethod({
    required this.label,
    required this.icon,
    required this.type,
  });
}

class FinancialSupportCase {
  final String id;
  final String title;
  final String description;
  final double targetAmount;
  final double collectedAmount;
  final String image;
  final String? localImagePath;
  final DateTime createdAt;

  const FinancialSupportCase({
    required this.id,
    required this.title,
    required this.description,
    required this.targetAmount,
    required this.collectedAmount,
    required this.image,
    this.localImagePath,
    required this.createdAt,
  });

  double get remainingAmount =>
      (targetAmount - collectedAmount).clamp(0.0, double.infinity);

  double get progress =>
      targetAmount <= 0 ? 0.0 : (collectedAmount / targetAmount).clamp(0.0, 1.0);

  int get percent => (progress * 100).round();

  bool get isCompleted => remainingAmount <= 0;

  String get formattedTarget => '${targetAmount.toStringAsFixed(0)}ج';

  String get formattedRemaining => '${remainingAmount.toStringAsFixed(0)}ج';

  String get formattedCollected => '${collectedAmount.toStringAsFixed(0)}ج';

  FinancialSupportCase copyWith({
    String? id,
    String? title,
    String? description,
    double? targetAmount,
    double? collectedAmount,
    String? image,
    String? localImagePath,
    DateTime? createdAt,
  }) {
    return FinancialSupportCase(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetAmount: targetAmount ?? this.targetAmount,
      collectedAmount: collectedAmount ?? this.collectedAmount,
      image: image ?? this.image,
      localImagePath: localImagePath ?? this.localImagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ContributionItem {
  final String id;
  final String title;
  final String description;
  final String donorName;
  final String phone;
  final String? medicineName;
  final String? quantity;
  final String? expiryDate;
  final String image;
  final String? localImagePath;
  final String? attachmentName;
  final DateTime createdAt;

  const ContributionItem({
    required this.id,
    required this.title,
    required this.description,
    required this.donorName,
    required this.phone,
    this.medicineName,
    this.quantity,
    this.expiryDate,
    required this.image,
    this.localImagePath,
    this.attachmentName,
    required this.createdAt,
  });
}

class MedicalNeedCase {
  final String id;
  final String title;
  final String description;
  final MedicalCaseType caseType;
  final String organizationLabel;
  final CaseUrgency urgency;
  final String phone;
  final String image;
  final String? localImagePath;
  final String? customQuickMessage;
  final DateTime createdAt;

  const MedicalNeedCase({
    required this.id,
    required this.title,
    required this.description,
    required this.caseType,
    this.organizationLabel = 'عبر جمعية',
    this.urgency = CaseUrgency.urgent,
    required this.phone,
    required this.image,
    this.localImagePath,
    this.customQuickMessage,
    required this.createdAt,
  });

  String get requestTypeLabel => caseType == MedicalCaseType.medicine
      ? 'حالة دواء مسجّلة'
      : 'طلب تبرع بالدم';

  String get urgencyLabel =>
      urgency == CaseUrgency.urgent ? 'عاجلة ⏳' : 'عادية';

  String get defaultQuickMessage {
    if (customQuickMessage != null && customQuickMessage!.trim().isNotEmpty) {
      return customQuickMessage!;
    }
    if (caseType == MedicalCaseType.bloodDonation) {
      return 'مرحبًا، أنا حابب أتبرع بالدم لدعم الحالة المطلوبة.\nياريت توضحوا المستشفى أو طريقة التنسيق.';
    }
    return 'مرحبًا، أنا حابب أساعد في توفير الدواء المطلوب.\nياريت توضحوا طريقة التسليم أو التنسيق.';
  }
}

class CharityChatMessage {
  final String id;
  final String text;
  final bool isFromUser;
  final String? imagePath;
  final String? assetImage;
  final String? attachmentName;
  final DateTime sentAt;

  const CharityChatMessage({
    required this.id,
    required this.text,
    required this.isFromUser,
    this.imagePath,
    this.assetImage,
    this.attachmentName,
    required this.sentAt,
  });
}

class DonationReceipt {
  final String id;
  final String communityId;
  final String caseId;
  final double amount;
  final DonationPaymentMethod method;
  final DateTime donatedAt;

  const DonationReceipt({
    required this.id,
    required this.communityId,
    required this.caseId,
    required this.amount,
    required this.method,
    required this.donatedAt,
  });
}

class CommunityModel {
  final String id;
  final String name;
  final String description;
  final String location;
  final String logoAsset;
  final String primaryPhone;
  final List<CommunityServiceItem> availableServices;
  final List<CommunityContactMethod> contactMethods;
  final List<FinancialSupportCase> financialSupports;
  final List<ContributionItem> contributions;
  final List<MedicalNeedCase> medicines;

  const CommunityModel({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.logoAsset,
    required this.primaryPhone,
    required this.availableServices,
    required this.contactMethods,
    required this.financialSupports,
    required this.contributions,
    required this.medicines,
  });

  CommunityModel copyWith({
    String? id,
    String? name,
    String? description,
    String? location,
    String? logoAsset,
    String? primaryPhone,
    List<CommunityServiceItem>? availableServices,
    List<CommunityContactMethod>? contactMethods,
    List<FinancialSupportCase>? financialSupports,
    List<ContributionItem>? contributions,
    List<MedicalNeedCase>? medicines,
  }) {
    return CommunityModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      location: location ?? this.location,
      logoAsset: logoAsset ?? this.logoAsset,
      primaryPhone: primaryPhone ?? this.primaryPhone,
      availableServices: availableServices ?? this.availableServices,
      contactMethods: contactMethods ?? this.contactMethods,
      financialSupports: financialSupports ?? this.financialSupports,
      contributions: contributions ?? this.contributions,
      medicines: medicines ?? this.medicines,
    );
  }
}
