import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';

class CommunitySupportState {
  final List<CommunityModel> communities;
  final List<ContributionItem> publicContributions;
  final List<MedicalNeedCase> publicMedicalCases;
  final Map<String, List<CharityChatMessage>> chatMessagesByThread;
  final List<DonationReceipt> donationHistory;
  final CommunityUserRole userRole;
  final String currentUserName;
  final String currentUserAvatar;

  final String activeCommunityId;

  const CommunitySupportState({
    required this.communities,
    required this.publicContributions,
    required this.publicMedicalCases,
    required this.chatMessagesByThread,
    this.donationHistory = const [],
    this.userRole = CommunityUserRole.donor,
    this.currentUserName = 'أمل محمد',
    this.currentUserAvatar = 'assets/images/chat1.png',
    this.activeCommunityId = 'comm_1',
  });

  CommunityModel get myCommunity =>
      communityById(activeCommunityId) ?? communities.first;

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

  List<CharityChatMessage> messagesForThread(String threadId) {
    return chatMessagesByThread[threadId] ?? const [];
  }

  ContributionItem? contributionById(String id) {
    for (final item in publicContributions) {
      if (item.id == id) return item;
    }
    return null;
  }

  CommunitySupportState copyWith({
    List<CommunityModel>? communities,
    List<ContributionItem>? publicContributions,
    List<MedicalNeedCase>? publicMedicalCases,
    Map<String, List<CharityChatMessage>>? chatMessagesByThread,
    List<DonationReceipt>? donationHistory,
    CommunityUserRole? userRole,
    String? currentUserName,
    String? currentUserAvatar,
    String? activeCommunityId,
  }) {
    return CommunitySupportState(
      communities: communities ?? this.communities,
      publicContributions: publicContributions ?? this.publicContributions,
      publicMedicalCases: publicMedicalCases ?? this.publicMedicalCases,
      chatMessagesByThread: chatMessagesByThread ?? this.chatMessagesByThread,
      donationHistory: donationHistory ?? this.donationHistory,
      userRole: userRole ?? this.userRole,
      currentUserName: currentUserName ?? this.currentUserName,
      currentUserAvatar: currentUserAvatar ?? this.currentUserAvatar,
      activeCommunityId: activeCommunityId ?? this.activeCommunityId,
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

  void toggleContributionStatus(String contributionId) {
    final updated = state.publicContributions.map((item) {
      if (item.id != contributionId) return item;
      final nextStatus = item.isDelivered
          ? ContributionStatus.available
          : ContributionStatus.delivered;
      return item.copyWith(status: nextStatus);
    }).toList();
    emit(state.copyWith(publicContributions: updated));
  }

  void addContribution({
    String? communityId,
    required String title,
    required String description,
    required String phone,
    DonationItemCategory category = DonationItemCategory.medicine,
    String? itemName,
    String? quantity,
    String? expiryDate,
    String? location,
    String? localImagePath,
    String? attachmentName,
  }) {
    final linkedCommunity = communityId != null && communityId.isNotEmpty
        ? state.communityById(communityId)
        : null;

    final item = ContributionItem(
      id: 'contrib_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      donorName: state.currentUserName,
      donorAvatar: state.currentUserAvatar,
      phone: phone.trim(),
      category: category,
      status: ContributionStatus.available,
      itemName: itemName?.trim().isEmpty ?? true ? null : itemName!.trim(),
      quantity: quantity?.trim().isEmpty ?? true ? null : quantity!.trim(),
      expiryDate: expiryDate?.trim().isEmpty ?? true ? null : expiryDate!.trim(),
      location: location?.trim().isEmpty ?? true
          ? linkedCommunity?.location
          : location!.trim(),
      communityId: linkedCommunity?.id,
      communityName: linkedCommunity?.name,
      image: category == DonationItemCategory.medicine
          ? 'assets/images/medicine_illustration.png'
          : 'assets/images/charity_illustration.png',
      localImagePath: localImagePath,
      attachmentName: attachmentName,
      createdAt: DateTime.now(),
    );

    emit(state.copyWith(
      publicContributions: [item, ...state.publicContributions],
    ));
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
    String? communityId,
    required String title,
    required String description,
    required MedicalCaseType caseType,
    required CaseUrgency urgency,
    required String phone,
    String? location,
    String? localImagePath,
  }) {
    final linkedCommunity = communityId != null && communityId.isNotEmpty
        ? state.communityById(communityId)
        : null;

    final newCase = MedicalNeedCase(
      id: 'med_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      caseType: caseType,
      organizationLabel: linkedCommunity != null
          ? 'عبر ${linkedCommunity.name}'
          : 'طلب مباشر من مستخدم',
      communityId: linkedCommunity?.id,
      communityName: linkedCommunity?.name,
      urgency: urgency,
      phone: phone.trim(),
      location: location?.trim().isEmpty ?? true
          ? linkedCommunity?.location
          : location!.trim(),
      image: caseType == MedicalCaseType.bloodDonation
          ? 'assets/images/blood_illustration.png'
          : 'assets/images/medicine_illustration.png',
      localImagePath: localImagePath,
      createdAt: DateTime.now(),
    );

    emit(state.copyWith(
      publicMedicalCases: [newCase, ...state.publicMedicalCases],
    ));
  }

  void sendChatMessage({
    required String threadId,
    required String text,
    bool isCharityChat = true,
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
      state.chatMessagesByThread[threadId] ?? const [],
    )..add(userMsg);

    final updatedMap = Map<String, List<CharityChatMessage>>.from(
      state.chatMessagesByThread,
    )..[threadId] = currentList;

    emit(state.copyWith(chatMessagesByThread: updatedMap));

    Future.delayed(const Duration(milliseconds: 900), () {
      if (isClosed) return;
      final replyText = isCharityChat
          ? (imagePath != null
              ? 'شكرًا جزيلاً لمساهمتك الكريمة 🤍 تم استلام الصورة وجاري التنسيق معك لاستلام الدواء وتوصيله للحالة المحتاجة.'
              : 'أهلاً بك 🤍 تم استلام رسالتك، وسيتواصل معك أحد مسؤولي الجمعية خلال دقائق للتنسيق.')
          : 'أهلاً بك 🤍 شفت رسالتك، متاح نتفق على ميعاد ومكان مناسب للاستلام في أقرب وقت.';
      final replyMsg = CharityChatMessage(
        id: 'reply_${DateTime.now().millisecondsSinceEpoch}',
        text: replyText,
        isFromUser: false,
        sentAt: DateTime.now(),
      );
      final latestList = List<CharityChatMessage>.from(
        state.chatMessagesByThread[threadId] ?? const [],
      )..add(replyMsg);
      final latestMap = Map<String, List<CharityChatMessage>>.from(
        state.chatMessagesByThread,
      )..[threadId] = latestList;
      emit(state.copyWith(chatMessagesByThread: latestMap));
    });
  }

  /// Sends a live message from the Association / Charity to patients/donors.
  void sendCharityReply({
    required String threadId,
    required String text,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final replyMsg = CharityChatMessage(
      id: 'charity_${DateTime.now().millisecondsSinceEpoch}',
      text: trimmed,
      isFromUser: false,
      sentAt: DateTime.now(),
    );

    final currentList = List<CharityChatMessage>.from(
      state.chatMessagesByThread[threadId] ?? const [],
    )..add(replyMsg);

    final updatedMap = Map<String, List<CharityChatMessage>>.from(
      state.chatMessagesByThread,
    )..[threadId] = currentList;

    emit(state.copyWith(chatMessagesByThread: updatedMap));
  }

  void registerOrUpdateCommunity({
    required String name,
    required String phone,
    required String address,
    String? link,
    String? fieldOfWork,
  }) {
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();
    final trimmedAddress = address.trim();
    if (trimmedName.isEmpty && trimmedPhone.isEmpty && trimmedAddress.isEmpty) {
      return;
    }

    final current = state.myCommunity;
    final contacts = List<CommunityContactMethod>.from(current.contactMethods);
    if (trimmedPhone.isNotEmpty) {
      final phoneIdx =
          contacts.indexWhere((c) => c.type == ContactMethodType.phone);
      final phoneMethod = CommunityContactMethod(
        icon: Icons.phone_outlined,
        label: trimmedPhone,
        type: ContactMethodType.phone,
      );
      if (phoneIdx != -1) {
        contacts[phoneIdx] = phoneMethod;
      } else {
        contacts.add(phoneMethod);
      }
    }
    if (link != null && link.trim().isNotEmpty) {
      final webIdx =
          contacts.indexWhere((c) => c.type == ContactMethodType.website);
      final webMethod = CommunityContactMethod(
        icon: Icons.language,
        label: link.trim(),
        type: ContactMethodType.website,
      );
      if (webIdx != -1) {
        contacts[webIdx] = webMethod;
      } else {
        contacts.add(webMethod);
      }
    }

    updateCommunityProfile(
      current.copyWith(
        name: trimmedName.isNotEmpty ? trimmedName : current.name,
        primaryPhone:
            trimmedPhone.isNotEmpty ? trimmedPhone : current.primaryPhone,
        location:
            trimmedAddress.isNotEmpty ? trimmedAddress : current.location,
        description: (fieldOfWork != null && fieldOfWork.trim().isNotEmpty)
            ? 'جمعية متخصصة في $fieldOfWork لدعم مرضى الذئبة الحمراء وتوفير احتياجاتهم.'
            : current.description,
        contactMethods: contacts,
      ),
    );
  }

  void updateCommunityProfile(CommunityModel updated) {
    final updatedList = state.communities.map((c) {
      if (c.id == updated.id) return updated;
      return c;
    }).toList();
    emit(state.copyWith(
      communities: updatedList,
      activeCommunityId: updated.id,
    ));
  }

  void deleteFinancialCase(String communityId, String caseId) {
    final updatedCommunities = state.communities.map((community) {
      if (community.id != communityId) return community;
      return community.copyWith(
        financialSupports:
            community.financialSupports.where((c) => c.id != caseId).toList(),
      );
    }).toList();
    emit(state.copyWith(communities: updatedCommunities));
  }

  void deleteMedicalCase(String caseId) {
    emit(
      state.copyWith(
        publicMedicalCases:
            state.publicMedicalCases.where((c) => c.id != caseId).toList(),
      ),
    );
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
            collectedAmount: 2100,
            image: 'assets/images/charity_illustration.png',
            createdAt: now.subtract(const Duration(days: 2)),
          ),
          FinancialSupportCase(
            id: 'fin_2',
            title: 'مطلوب دعم مادي عاجل',
            description:
                'مريضة ذئبة تحتاج لإجراء فحوصات دورية وتوفير جلسات علاجية عاجلة.\nمساهمتك تصنع فرقاً حقيقياً.',
            targetAmount: 6000,
            collectedAmount: 3000,
            image: 'assets/images/charity_illustration.png',
            createdAt: now.subtract(const Duration(days: 4)),
          ),
          FinancialSupportCase(
            id: 'fin_3',
            title: 'دعم تكاليف أدوية شهرية',
            description: 'تغطية روشتة علاج شهرية لحالة مسجلة لدى الجمعية.',
            targetAmount: 1500,
            collectedAmount: 1275,
            image: 'assets/images/charity_illustration.png',
            createdAt: now.subtract(const Duration(days: 5)),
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
      ),
    ];

    final publicContributions = [
      ContributionItem(
        id: 'contrib_1',
        title: 'متبرع فردي يعرض دواء خاص بمرض الذئبة',
        description: 'متوفر دواء سليسليبت 500 (علبتان بحالة ممتازة - تسليم مباشر)',
        donorName: 'أحمد محمود',
        donorAvatar: 'assets/images/chat3.png',
        phone: '01012345678',
        category: DonationItemCategory.medicine,
        status: ContributionStatus.available,
        itemName: 'CellCept 500mg',
        quantity: 'علبتان',
        expiryDate: '12/2027',
        location: 'القاهرة - مدينة نصر',
        communityId: null,
        communityName: null,
        image: 'assets/images/medicine_illustration.png',
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      ContributionItem(
        id: 'contrib_2',
        title: 'متبرع فردي يعرض دواء بلاكونيل 200',
        description: 'متوفر دواء بلاكونيل 200 مجم - عبوة مغلقة غير مستخدمة',
        donorName: 'أمل محمد', // Owned by current user so status toggle can be tested immediately!
        donorAvatar: 'assets/images/chat1.png',
        phone: '01122334455',
        category: DonationItemCategory.medicine,
        status: ContributionStatus.available,
        itemName: 'Plaquenil 200mg',
        quantity: 'عبوة واحدة',
        expiryDate: '08/2027',
        location: 'القاهرة - المعادي',
        communityId: 'comm_1',
        communityName: 'جمعية دعم أمراض المناعة الذاتية',
        image: 'assets/images/blood_illustration.png',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      ContributionItem(
        id: 'contrib_3',
        title: 'تبرع بجهاز قياس ضغط رقمي',
        description: 'جهاز قياس ضغط بحالة ممتازة للتبرع لأي مريض محتاجه',
        donorName: 'منة الله حسن',
        donorAvatar: 'assets/images/chat4.png',
        phone: '01298765432',
        category: DonationItemCategory.medicalSupplies,
        status: ContributionStatus.available,
        itemName: 'جهاز قياس ضغط ديجيتال',
        quantity: '1 جهاز',
        location: 'الجيزة - الدقي',
        communityId: null,
        communityName: null,
        image: 'assets/images/charity_illustration.png',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];

    final publicMedicalCases = [
      MedicalNeedCase(
        id: 'med_1',
        title: 'حالة دواء مسجّلة',
        description:
            'حالة مسجّلة لمريضة ذئبة بحاجة إلى دواء ضروري لاستكمال العلاج',
        caseType: MedicalCaseType.medicine,
        organizationLabel: 'عبر جمعية دعم أمراض المناعة الذاتية',
        communityId: 'comm_1',
        communityName: 'جمعية دعم أمراض المناعة الذاتية',
        urgency: CaseUrgency.urgent,
        phone: '01027778899',
        location: 'القاهرة - مدينة نصر',
        image: 'assets/images/medicine_illustration.png',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      MedicalNeedCase(
        id: 'med_2',
        title: 'فرصة أجر... تبرع بالدم',
        description:
            'مطلوب متبرعين بالدم بشكل عاجل (فصيلة O+ أو A+) لدعم حالة مرضية.',
        caseType: MedicalCaseType.bloodDonation,
        organizationLabel: 'طلب مباشر من مستخدم',
        communityId: null,
        communityName: null,
        urgency: CaseUrgency.urgent,
        phone: '01099887766',
        location: 'الإسكندرية - سموحة',
        image: 'assets/images/blood_illustration.png',
        createdAt: now.subtract(const Duration(hours: 10)),
      ),
      MedicalNeedCase(
        id: 'med_3',
        title: 'مطلوب دواء بلاكونيل 200 مجم',
        description: 'مطلوب توفير عبوة بلاكونيل 200 مجم لحالة مسجلة بالجمعية.',
        caseType: MedicalCaseType.medicine,
        organizationLabel: 'عبر جمعية الأمل لمرضى الذئبة الحمراء',
        communityId: 'comm_2',
        communityName: 'جمعية الأمل لمرضى الذئبة الحمراء',
        urgency: CaseUrgency.urgent,
        phone: '01234567890',
        location: 'الجيزة - الدقي',
        image: 'assets/images/medicine_illustration.png',
        createdAt: now.subtract(const Duration(days: 1)),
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

    final initialDonations = [
      DonationReceipt(
        id: 'don_seed_1',
        communityId: 'comm_1',
        caseId: communities.first.financialSupports.first.id,
        amount: 500,
        method: DonationPaymentMethod.vodafoneCash,
        donatedAt: now.subtract(const Duration(hours: 3)),
      ),
      DonationReceipt(
        id: 'don_seed_2',
        communityId: 'comm_1',
        caseId: communities.first.financialSupports.first.id,
        amount: 350,
        method: DonationPaymentMethod.creditCard,
        donatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    return CommunitySupportState(
      communities: communities,
      publicContributions: publicContributions,
      publicMedicalCases: publicMedicalCases,
      chatMessagesByThread: initialChats,
      donationHistory: initialDonations,
    );
  }
}
