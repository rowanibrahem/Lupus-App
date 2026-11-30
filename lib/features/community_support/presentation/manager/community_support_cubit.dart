import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';

class CommunitySupportState {
  final List<CommunityModel> communities;
  final Map<String, List<CharityChatMessage>> chatMessagesByCommunity;
  final List<DonationReceipt> donationHistory;
  final CommunityUserRole userRole;
  final String currentUserName;
  final String currentUserAvatar;

  const CommunitySupportState({
    required this.communities,
    required this.chatMessagesByCommunity,
    this.donationHistory = const [],
    this.userRole = CommunityUserRole.donor,
    this.currentUserName = 'أمل محمد',
    this.currentUserAvatar = 'assets/images/chat1.png',
  });

  CommunityModel? communityById(String id) {
    for (final c in communities) {
      if (c.id == id) return c;
    }
    return communities.isNotEmpty ? communities.first : null;
  }

  FinancialSupportCase? financialCaseById(String communityId, String caseId) {
    final community = communityById(communityId);
    if (community == null) return null;
    for (final item in community.financialSupports) {
      if (item.id == caseId) return item;
    }
    return null;
  }

  List<CharityChatMessage> messagesForCommunity(String communityId) {
    return chatMessagesByCommunity[communityId] ?? const [];
  }

  CommunitySupportState copyWith({
    List<CommunityModel>? communities,
    Map<String, List<CharityChatMessage>>? chatMessagesByCommunity,
    List<DonationReceipt>? donationHistory,
    CommunityUserRole? userRole,
    String? currentUserName,
    String? currentUserAvatar,
  }) {
    return CommunitySupportState(
      communities: communities ?? this.communities,
      chatMessagesByCommunity:
          chatMessagesByCommunity ?? this.chatMessagesByCommunity,
      donationHistory: donationHistory ?? this.donationHistory,
      userRole: userRole ?? this.userRole,
      currentUserName: currentUserName ?? this.currentUserName,
      currentUserAvatar: currentUserAvatar ?? this.currentUserAvatar,
    );
  }
}

class CommunitySupportCubit extends Cubit<CommunitySupportState> {
  CommunitySupportCubit() : super(_initialState());

  void setUserRole(CommunityUserRole role) {
    emit(state.copyWith(userRole: role));
  }

  void toggleUserRole() {
    final nextRole = state.userRole == CommunityUserRole.donor
        ? CommunityUserRole.charity
        : CommunityUserRole.donor;
    emit(state.copyWith(userRole: nextRole));
  }

  void donateToFinancialCase({
    required String communityId,
    required String caseId,
    required double amount,
    required DonationPaymentMethod method,
  }) {
    if (amount <= 0) return;
    final updatedCommunities = state.communities.map((community) {
      if (community.id != communityId) return community;
      final updatedSupports = community.financialSupports.map((item) {
        if (item.id != caseId) return item;
        final newCollected =
            (item.collectedAmount + amount).clamp(0.0, item.targetAmount);
        return item.copyWith(collectedAmount: newCollected);
      }).toList();
      return community.copyWith(financialSupports: updatedSupports);
    }).toList();

    final receipt = DonationReceipt(
      id: 'don_${DateTime.now().millisecondsSinceEpoch}',
      communityId: communityId,
      caseId: caseId,
      amount: amount,
      method: method,
      donatedAt: DateTime.now(),
    );

    emit(state.copyWith(
      communities: updatedCommunities,
      donationHistory: [receipt, ...state.donationHistory],
    ));
  }

  void addContribution({
    required String communityId,
    required String title,
    required String description,
    required String phone,
    String? medicineName,
    String? quantity,
    String? expiryDate,
    String? localImagePath,
    String? attachmentName,
  }) {
    final item = ContributionItem(
      id: 'contrib_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      donorName: state.currentUserName,
      phone: phone.trim(),
      medicineName: medicineName?.trim().isEmpty ?? true
          ? null
          : medicineName!.trim(),
      quantity: quantity?.trim().isEmpty ?? true ? null : quantity!.trim(),
      expiryDate: expiryDate?.trim().isEmpty ?? true ? null : expiryDate!.trim(),
      image: 'assets/images/medicine_illustration.png',
      localImagePath: localImagePath,
      attachmentName: attachmentName,
      createdAt: DateTime.now(),
    );

    final updatedCommunities = state.communities.map((community) {
      if (community.id != communityId) return community;
      return community.copyWith(
        contributions: [item, ...community.contributions],
      );
    }).toList();

    emit(state.copyWith(communities: updatedCommunities));
  }

  void addFinancialSupportCase({
    required String communityId,
    required String title,
    required String description,
    required double targetAmount,
    String? localImagePath,
  }) {
    final newCase = FinancialSupportCase(
      id: 'fin_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      targetAmount: targetAmount,
      collectedAmount: 0,
      image: 'assets/images/charity_illustration.png',
      localImagePath: localImagePath,
      createdAt: DateTime.now(),
    );

    final updatedCommunities = state.communities.map((community) {
      if (community.id != communityId) return community;
      return community.copyWith(
        financialSupports: [newCase, ...community.financialSupports],
      );
    }).toList();

    emit(state.copyWith(communities: updatedCommunities));
  }

  void addMedicalNeedCase({
    required String communityId,
    required String title,
    required String description,
    required MedicalCaseType caseType,
    required CaseUrgency urgency,
    required String phone,
    String? localImagePath,
  }) {
    final newCase = MedicalNeedCase(
      id: 'med_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      caseType: caseType,
      organizationLabel: 'عبر جمعية',
      urgency: urgency,
      phone: phone.trim(),
      image: caseType == MedicalCaseType.bloodDonation
          ? 'assets/images/blood_illustration.png'
          : 'assets/images/medicine_illustration.png',
      localImagePath: localImagePath,
      createdAt: DateTime.now(),
    );

    final updatedCommunities = state.communities.map((community) {
      if (community.id != communityId) return community;
      return community.copyWith(
        medicines: [newCase, ...community.medicines],
      );
    }).toList();

    emit(state.copyWith(communities: updatedCommunities));
  }

  void sendChatMessage({
    required String communityId,
    required String text,
    String? imagePath,
    String? attachmentName,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty && imagePath == null && attachmentName == null) return;

    final userMsg = CharityChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      text: trimmed,
      isFromUser: true,
      imagePath: imagePath,
      attachmentName: attachmentName,
      sentAt: DateTime.now(),
    );

    final currentList = List<CharityChatMessage>.from(
      state.chatMessagesByCommunity[communityId] ?? const [],
    )..add(userMsg);

    final updatedMap = Map<String, List<CharityChatMessage>>.from(
      state.chatMessagesByCommunity,
    )..[communityId] = currentList;

    emit(state.copyWith(chatMessagesByCommunity: updatedMap));

    // Simulated helpful charity reply
    Future.delayed(const Duration(milliseconds: 900), () {
      if (isClosed) return;
      final replyText = imagePath != null
          ? 'شكرًا جزيلاً لمساهمتك الكريمة 🤍 تم استلام الصورة وجاري التنسيق معك لاستلام الدواء وتوصيله للحالة المحتاجة.'
          : 'أهلاً بك 🤍 تم استلام رسالتك، وسيتواصل معك أحد مسؤولي الجمعية خلال دقائق للتنسيق.';
      final replyMsg = CharityChatMessage(
        id: 'reply_${DateTime.now().millisecondsSinceEpoch}',
        text: replyText,
        isFromUser: false,
        sentAt: DateTime.now(),
      );
      final latestList = List<CharityChatMessage>.from(
        state.chatMessagesByCommunity[communityId] ?? const [],
      )..add(replyMsg);
      final latestMap = Map<String, List<CharityChatMessage>>.from(
        state.chatMessagesByCommunity,
      )..[communityId] = latestList;
      emit(state.copyWith(chatMessagesByCommunity: latestMap));
    });
  }

  static CommunitySupportState _initialState() {
    final now = DateTime.now();

    final communities = [
      CommunityModel(
        id: 'comm_1',
        name: 'جمعية دعم أمراض المناعة الذاتية',
        description:
            'نسعى لدعم المرضى وتوفير احتياجاتهم من العلاج والدعم المادي والنفسي.',
        location: 'القاهرة - مدينة نصر',
        logoAsset: 'assets/images/chat6.png',
        primaryPhone: '01027778899',
        availableServices: const [
          CommunityServiceItem(
            icon: Icons.volunteer_activism_outlined,
            label: 'الدعم المادي',
            targetTabIndex: 0,
          ),
          CommunityServiceItem(
            icon: Icons.medication_outlined,
            label: 'أدوية',
            targetTabIndex: 2,
          ),
          CommunityServiceItem(
            icon: Icons.handshake_outlined,
            label: 'مساهمات',
            targetTabIndex: 1,
          ),
        ],
        contactMethods: const [
          CommunityContactMethod(
            icon: Icons.language,
            label: 'WWW.Slu.Orndvx.Com',
            type: ContactMethodType.website,
          ),
          CommunityContactMethod(
            icon: Icons.phone_outlined,
            label: '01027778899',
            type: ContactMethodType.phone,
          ),
          CommunityContactMethod(
            icon: Icons.email_outlined,
            label: 'support@slu.org',
            type: ContactMethodType.email,
          ),
        ],
        financialSupports: [
          FinancialSupportCase(
            id: 'fin_1',
            title: 'مطلوب دعم مادي عاجل',
            description:
                'مريضة ذئبة غير قادرة على توفير تكاليف العلاج الشهرية.\nساهم معنا في تخفيف العبء ومساعدتها على استكمال علاجها.',
            targetAmount: 3000,
            collectedAmount: 2100, // 70%, remaining 900ج
            image: 'assets/images/charity_illustration.png',
            createdAt: now.subtract(const Duration(days: 2)),
          ),
          FinancialSupportCase(
            id: 'fin_2',
            title: 'مطلوب دعم مادي عاجل',
            description:
                'مريضة ذئبة تحتاج لإجراء فحوصات دورية وتوفير جلسات علاجية عاجلة.\nمساهمتك تصنع فرقاً حقيقياً.',
            targetAmount: 6000,
            collectedAmount: 3000, // 50%, remaining 3000ج
            image: 'assets/images/charity_illustration.png',
            createdAt: now.subtract(const Duration(days: 4)),
          ),
          FinancialSupportCase(
            id: 'fin_3',
            title: 'دعم تكاليف أدوية شهرية',
            description:
                'تغطية روشتة علاج شهرية لحالة مسجلة لدى الجمعية.',
            targetAmount: 1500,
            collectedAmount: 1275, // 85%, remaining 225ج
            image: 'assets/images/charity_illustration.png',
            createdAt: now.subtract(const Duration(days: 5)),
          ),
        ],
        contributions: [
          ContributionItem(
            id: 'contrib_1',
            title: 'متبرع فردي يعرض دواء خاص بمرض الذئبة',
            description: 'متوفر دواء سليسليبت 500 (علبتان بحالة ممتازة)',
            donorName: 'أحمد محمود',
            phone: '01012345678',
            medicineName: 'CellCept 500mg',
            quantity: 'علبتان',
            expiryDate: '12/2027',
            image: 'assets/images/blood_illustration.png',
            createdAt: now.subtract(const Duration(hours: 6)),
          ),
          ContributionItem(
            id: 'contrib_2',
            title: 'متبرع فردي يعرض دواء بلاكونيل 200',
            description: 'متوفر دواء بلاكونيل 200 مجم - عبوة مغلقة غير مستخدمة',
            donorName: 'سارة علي',
            phone: '01122334455',
            medicineName: 'Plaquenil 200mg',
            quantity: 'عبوة واحدة',
            expiryDate: '08/2027',
            image: 'assets/images/medicine_illustration.png',
            createdAt: now.subtract(const Duration(days: 1)),
          ),
        ],
        medicines: [
          MedicalNeedCase(
            id: 'med_1',
            title: 'حالة دواء مسجّلة',
            description:
                'حالة مسجّلة لدى الجمعية لمريضة ذئبة بحاجة إلى دواء ضروري لاستكمال العلاج',
            caseType: MedicalCaseType.medicine,
            organizationLabel: 'عبر جمعية',
            urgency: CaseUrgency.urgent,
            phone: '01027778899',
            image: 'assets/images/medicine_illustration.png',
            createdAt: now.subtract(const Duration(hours: 5)),
          ),
          MedicalNeedCase(
            id: 'med_2',
            title: 'فرصة أجر... تبرع بالدم',
            description:
                'مطلوب متبرعين بالدم بشكل عاجل (فصيلة O+ أو A+) لدعم حالة مرضية.',
            caseType: MedicalCaseType.bloodDonation,
            organizationLabel: 'عبر جمعية',
            urgency: CaseUrgency.urgent,
            phone: '01027778899',
            image: 'assets/images/blood_illustration.png',
            createdAt: now.subtract(const Duration(hours: 10)),
          ),
        ],
      ),
      CommunityModel(
        id: 'comm_2',
        name: 'جمعية الأمل لمرضى الذئبة الحمراء',
        description:
            'توفر جلسات توعية، دعم نفسي، مجموعات مشاركة، ومساعدات علاجية للمرضى.',
        location: 'الجيزة - الدقي',
        logoAsset: 'assets/images/chat2.png',
        primaryPhone: '01234567890',
        availableServices: const [
          CommunityServiceItem(
            icon: Icons.volunteer_activism_outlined,
            label: 'الدعم المادي',
            targetTabIndex: 0,
          ),
          CommunityServiceItem(
            icon: Icons.medication_outlined,
            label: 'أدوية',
            targetTabIndex: 2,
          ),
        ],
        contactMethods: const [
          CommunityContactMethod(
            icon: Icons.language,
            label: 'www.alamal-lupus.org',
            type: ContactMethodType.website,
          ),
          CommunityContactMethod(
            icon: Icons.phone_outlined,
            label: '01234567890',
            type: ContactMethodType.phone,
          ),
        ],
        financialSupports: [
          FinancialSupportCase(
            id: 'fin_201',
            title: 'دعم تحاليل طبية شاملة',
            description:
                'مساعدة مريضة في تغطية تكاليف تحاليل المناعة والكلى الدورية.',
            targetAmount: 2000,
            collectedAmount: 1200,
            image: 'assets/images/charity_illustration.png',
            createdAt: now.subtract(const Duration(days: 3)),
          ),
        ],
        contributions: [
          ContributionItem(
            id: 'contrib_201',
            title: 'متبرع يعرض دواء أزاثيوبرين 50',
            description: 'متوفر شرائط دواء Azathioprine 50mg صالحة للاستخدام',
            donorName: 'منة الله حسن',
            phone: '01298765432',
            medicineName: 'Azathioprine 50mg',
            quantity: '3 شرائط',
            expiryDate: '10/2027',
            image: 'assets/images/medicine_illustration.png',
            createdAt: now.subtract(const Duration(days: 1)),
          ),
        ],
        medicines: [
          MedicalNeedCase(
            id: 'med_201',
            title: 'حالة دواء مسجّلة',
            description:
                'مطلوب توفير دواء بلاكونيل 200 مجم لحالة مسجلة بالجمعية.',
            caseType: MedicalCaseType.medicine,
            organizationLabel: 'عبر جمعية',
            urgency: CaseUrgency.urgent,
            phone: '01234567890',
            image: 'assets/images/medicine_illustration.png',
            createdAt: now.subtract(const Duration(days: 1)),
          ),
        ],
      ),
    ];

    final initialChats = <String, List<CharityChatMessage>>{
      'comm_1': [
        CharityChatMessage(
          id: 'seed_1',
          text:
              'حابب أشارك بتبرع بسيط، وإن شاء الله يوصل لحد محتاج عن طريقكم.\nربنا يقدركم على فعل الخير.',
          isFromUser: true,
          sentAt: now.subtract(const Duration(minutes: 15)),
        ),
        CharityChatMessage(
          id: 'seed_2',
          text: 'حابب تتبرع بإيه؟',
          isFromUser: false,
          sentAt: now.subtract(const Duration(minutes: 12)),
        ),
        CharityChatMessage(
          id: 'seed_3',
          text: 'هو تبرع بالدواء دا، وإن شاء الله يفيد حد محتاج.',
          isFromUser: true,
          assetImage: 'assets/images/medicine_illustration.png',
          sentAt: now.subtract(const Duration(minutes: 10)),
        ),
      ],
    };

    return CommunitySupportState(
      communities: communities,
      chatMessagesByCommunity: initialChats,
    );
  }
}
