import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';

class PsychologicalSupportState {
  final SupportMember currentUser;
  final List<SupportMember> allMembers;
  final List<SupportMember> friendRequests;
  final List<SupportPost> posts;
  final List<SupportPost> discussions;
  final List<SupportPost> stories;
  final List<SupportChatMessage> groupMessages;
  final Map<String, List<SupportChatMessage>> privateMessages;
  final ActiveTherapySession? activeSession;
  final List<BookedSession> bookedSessions;
  final List<SpecialistDoctor> specialists;
  final List<GroupTherapyItem> groupSessions;
  final List<RecordedAudioSession> audioSessions;
  final VolunteerRole volunteerRole;
  final AppUserRole userRole;

  const PsychologicalSupportState({
    required this.currentUser,
    required this.allMembers,
    required this.friendRequests,
    required this.posts,
    required this.discussions,
    required this.stories,
    required this.groupMessages,
    required this.privateMessages,
    required this.activeSession,
    this.bookedSessions = const [],
    this.specialists = const [],
    this.groupSessions = const [],
    this.audioSessions = const [],
    this.volunteerRole = VolunteerRole.none,
    this.userRole = AppUserRole.patient,
  });

  List<SupportMember> get friends =>
      allMembers.where((m) => m.isFriend).toList();

  List<SupportMember> get suggestedMembers =>
      allMembers.where((m) => !m.isFriend).toList();

  bool get isVolunteer => volunteerRole != VolunteerRole.none;
  bool get isDoctor => userRole == AppUserRole.doctor;

  PsychologicalSupportState copyWith({
    List<SupportMember>? allMembers,
    List<SupportMember>? friendRequests,
    List<SupportPost>? posts,
    List<SupportPost>? discussions,
    List<SupportPost>? stories,
    List<SupportChatMessage>? groupMessages,
    Map<String, List<SupportChatMessage>>? privateMessages,
    ActiveTherapySession? activeSession,
    List<BookedSession>? bookedSessions,
    List<SpecialistDoctor>? specialists,
    List<GroupTherapyItem>? groupSessions,
    List<RecordedAudioSession>? audioSessions,
    VolunteerRole? volunteerRole,
    AppUserRole? userRole,
  }) {
    return PsychologicalSupportState(
      currentUser: currentUser,
      allMembers: allMembers ?? this.allMembers,
      friendRequests: friendRequests ?? this.friendRequests,
      posts: posts ?? this.posts,
      discussions: discussions ?? this.discussions,
      stories: stories ?? this.stories,
      groupMessages: groupMessages ?? this.groupMessages,
      privateMessages: privateMessages ?? this.privateMessages,
      activeSession: activeSession ?? this.activeSession,
      bookedSessions: bookedSessions ?? this.bookedSessions,
      specialists: specialists ?? this.specialists,
      groupSessions: groupSessions ?? this.groupSessions,
      audioSessions: audioSessions ?? this.audioSessions,
      volunteerRole: volunteerRole ?? this.volunteerRole,
      userRole: userRole ?? this.userRole,
    );
  }
}

class PsychologicalSupportCubit extends Cubit<PsychologicalSupportState> {
  PsychologicalSupportCubit() : super(_buildInitialState());

  static PsychologicalSupportState _buildInitialState() {
    const me = SupportMember(
      id: 'me',
      nameAr: 'مريم أحمد',
      nameEn: 'Maryam Ahmed',
      avatar: 'assets/images/chat3.png',
      bioAr: 'أشارك رحلتي نحو التعافي والأمل 💜',
      bioEn: 'Sharing my journey of healing & hope 💜',
      isOnline: true,
      isFriend: false,
    );

    const amal = SupportMember(
      id: 'm1',
      nameAr: 'أمل محمد',
      nameEn: 'Amal Mohamed',
      avatar: 'assets/images/chat1.png',
      bioAr: 'محاربة ذئبة منذ سنتين • أحب دعم الآخرين 🌸',
      bioEn: 'Lupus warrior for 2 years • Love supporting others 🌸',
      isOnline: true,
      isFriend: true,
      isFeatured: true,
    );

    const sara = SupportMember(
      id: 'm2',
      nameAr: 'سارة أحمد',
      nameEn: 'Sara Ahmed',
      avatar: 'assets/images/chat2.png',
      bioAr: 'التفاؤل والهدوء يصنعان الفارق كل يوم ✨',
      bioEn: 'Optimism and calm make a difference every day ✨',
      isOnline: true,
      isFriend: true,
    );

    const maryam = SupportMember(
      id: 'm3',
      nameAr: 'مريم خالد',
      nameEn: 'Maryam Khaled',
      avatar: 'assets/images/chat3.png',
      bioAr: 'أمارس التأمل والكتابة اليومية 🌿',
      bioEn: 'Practicing daily mindfulness & journaling 🌿',
      isOnline: false,
      isFriend: true,
    );

    const salma = SupportMember(
      id: 'm4',
      nameAr: 'سلمى طارق',
      nameEn: 'Salma Tarek',
      avatar: 'assets/images/chat4.png',
      bioAr: 'معًا نكون أقوى في رحلتنا 🤍',
      bioEn: 'Together we are stronger on our journey 🤍',
      isOnline: true,
      isFriend: true,
    );

    const shahd = SupportMember(
      id: 'm5',
      nameAr: 'شهد وائل',
      nameEn: 'Shahd Wael',
      avatar: 'assets/images/chat5.png',
      bioAr: 'أشارك تجاربي مع العلاج والدعم النفسي 💫',
      bioEn: 'Sharing experiences with treatment & mental support 💫',
      isOnline: true,
      isFriend: true,
    );

    const nora = SupportMember(
      id: 'm6',
      nameAr: 'نورة العتيبي',
      nameEn: 'Nora Al-Otaibi',
      avatar: 'assets/images/chat6.png',
      bioAr: 'أؤمن بقوة المجتمع الداعم واللطف 💜',
      bioEn: 'Believer in community support & kindness 💜',
      isOnline: true,
      isFriend: false,
    );

    const reem = SupportMember(
      id: 'm7',
      nameAr: 'ريم السعيد',
      nameEn: 'Reem Al-Saeed',
      avatar: 'assets/images/chat2.png',
      bioAr: 'أتعلم كيف أعتني بصحتي النفسية كل يوم 🌷',
      bioEn: 'Learning to care for my mental wellness every day 🌷',
      isOnline: false,
      isFriend: false,
    );

    final now = DateTime.now();

    final sampleComments = [
      const SupportComment(
        id: 'c1',
        author: nora,
        content:
            'كلامك لمسني جدًا، فعلاً الدعم النفسي والمشاركة بيفرقوا كتير وبيخلونا نحس إننا مش لوحدنا 💜',
        timeAgoAr: 'منذ ساعتين',
        timeAgoEn: '2h ago',
      ),
      const SupportComment(
        id: 'c2',
        author: sara,
        content:
            'ربنا يقويكِ ويديم عليكِ الصحة والعافية، استمري في مشاركة تجربتك الجميلة 🌸',
        timeAgoAr: 'منذ ساعة',
        timeAgoEn: '1h ago',
      ),
      const SupportComment(
        id: 'c3',
        author: shahd,
        content: 'شكرًا على طاقتك الإيجابية، استفدت جدًا من كلامك 🤍',
        timeAgoAr: 'منذ 30 دقيقة',
        timeAgoEn: '30m ago',
      ),
    ];

    final posts = [
      SupportPost(
        id: 'p1',
        type: SupportContentType.post,
        author: amal,
        content:
            'بقي لي سنة تقريبًا من يوم ما اكتشفت إن عندي الذئبة الحمراء. في الأول كنت تايهة وخايفة جدًا، بس مع الالتزام بالعلاج والانضمام لمجتمع فاهمني، حياتي بقت أهدى وأفضل بكتير.',
        timeAgoAr: 'منذ 3 ساعات',
        timeAgoEn: '3h ago',
        likes: const [sara, maryam, salma, nora, shahd],
        comments: sampleComments,
        isFeatured: true,
      ),
      SupportPost(
        id: 'p2',
        type: SupportContentType.post,
        author: sara,
        content:
            'الدعم النفسي فرق معايا جدًا، خصوصًا لما بدأت أتكلم مع ناس فاهمين أنا بحس بإيه ومن غير أي أحكام. شكرًا لوجودكم هنا 💜',
        timeAgoAr: 'منذ يوم',
        timeAgoEn: '1d ago',
        likes: const [amal, shahd, nora],
        comments: sampleComments.take(2).toList(),
      ),
      SupportPost(
        id: 'p3',
        type: SupportContentType.post,
        author: nora,
        content:
            'كنت أخاف أشارك مشاعري مع اللي حواليا عشان محدش يقلق، بس هنا لقيت مساحة آمنة أتكلم فيها براحتي وألاقي نصايح عملية تساعدني.',
        timeAgoAr: 'منذ يومين',
        timeAgoEn: '2d ago',
        likes: const [amal, sara, salma],
        comments: sampleComments.take(2).toList(),
      ),
    ];

    final discussions = [
      SupportPost(
        id: 'd1',
        type: SupportContentType.discussion,
        author: shahd,
        content:
            'هل في حد جرب العلاج بالكورتيزون وعايز يشارك تجربته؟ إزاي اتعاملتم مع التغيرات الجانبية ونظمتوا نومكم؟',
        timeAgoAr: 'منذ 4 ساعات',
        timeAgoEn: '4h ago',
        likes: const [amal, sara, salma, maryam],
        comments: sampleComments,
      ),
      SupportPost(
        id: 'd2',
        type: SupportContentType.discussion,
        author: salma,
        content:
            'إيه أكتر روتين صباحي أو تمارين تنفس بتساعدكم لما تحسوا بإرهاق أو توتر قبل مواعيد التحاليل؟',
        timeAgoAr: 'منذ يوم',
        timeAgoEn: '1d ago',
        likes: const [amal, nora, shahd],
        comments: sampleComments.take(2).toList(),
      ),
      SupportPost(
        id: 'd3',
        type: SupportContentType.discussion,
        author: maryam,
        content:
            'إزاي بتشرحوا لأسرتكم أو أصحابكم طبيعة الإجهاد المفاجئ في أيام النوبات من غير ما تحسوا بالذنب؟',
        timeAgoAr: 'منذ 3 أيام',
        timeAgoEn: '3d ago',
        likes: const [sara, shahd],
        comments: sampleComments.take(1).toList(),
      ),
    ];

    final stories = [
      SupportPost(
        id: 's1',
        type: SupportContentType.story,
        author: amal,
        content:
            'بعد سنتين من التشخيص، اتعلمت إن الراحة مش استسلام. رجعت أكمل دراستي وخططت يومي حسب طاقتي، والنهاردة بحتفل بإن آخر تحاليلي كلها مستقرة الحمد لله 🌸',
        timeAgoAr: 'منذ 5 ساعات',
        timeAgoEn: '5h ago',
        likes: const [sara, maryam, salma, shahd, nora],
        comments: sampleComments,
        isFeatured: true,
      ),
      SupportPost(
        id: 's2',
        type: SupportContentType.story,
        author: sara,
        content:
            'أول جلسة علاج جماعي حضرتها هنا غيرت نظرتي لنفسي تمامًا. سمعت قصص بنات أقوى من أي تحدي وحسيت إن الأمل قريب جدًا 💜',
        timeAgoAr: 'منذ يومين',
        timeAgoEn: '2d ago',
        likes: const [amal, shahd, nora],
        comments: sampleComments.take(2).toList(),
      ),
    ];

    final groupMessages = [
      SupportChatMessage(
        id: 'g1',
        sender: amal,
        text:
            'بقي لي سنة تقريبًا من يوم ما اكتشفت إن عندي الذئبة الحمراء، في الأول كنت تايهة بس وجودكم هنا فرق معايا جدًا 💜',
        timestamp: now.subtract(const Duration(minutes: 42)),
        isMe: false,
      ),
      SupportChatMessage(
        id: 'g2',
        sender: nora,
        text: 'شكرًا لمشاركتك يا أمل، كلنا هنا بندعم بعض 🌸',
        timestamp: now.subtract(const Duration(minutes: 35)),
        isMe: false,
      ),
      SupportChatMessage(
        id: 'g3',
        sender: shahd,
        text: 'فعلاً أنا استفدت كتير من الموضوع ده ومن جلسة الأسبوع اللي فات',
        timestamp: now.subtract(const Duration(minutes: 20)),
        isMe: false,
      ),
      SupportChatMessage(
        id: 'g4',
        sender: me,
        text: 'شكرًا جدًا ليكم، كلامكم بيدي طاقة إيجابية جميلة 🤍',
        timestamp: now.subtract(const Duration(minutes: 8)),
        isMe: true,
      ),
    ];

    final privateMessages = <String, List<SupportChatMessage>>{
      amal.id: [
        SupportChatMessage(
          id: 'pm1',
          sender: amal,
          text: 'أهلاً مريم! فعلاً أنا استفدت كتير من كلامك في الجروب 🌸',
          timestamp: now.subtract(const Duration(minutes: 25)),
          isMe: false,
        ),
        SupportChatMessage(
          id: 'pm2',
          sender: me,
          text: 'شكرًا جدًا ليكي يا أمل، سعيدة إننا بنتواصل 💜',
          timestamp: now.subtract(const Duration(minutes: 10)),
          isMe: true,
        ),
      ],
      sara.id: [
        SupportChatMessage(
          id: 'pm3',
          sender: sara,
          text: 'أهلاً! كيف حالك اليوم؟ هل جربتِ تمارين التنفس؟ 😊',
          timestamp: now.subtract(const Duration(hours: 1)),
          isMe: false,
        ),
        SupportChatMessage(
          id: 'pm4',
          sender: me,
          text: 'الحمد لله بخير، أيوه جربتها وفرقت معايا جدًا 🤍',
          timestamp: now.subtract(const Duration(minutes: 40)),
          isMe: true,
        ),
      ],
    };

    const activeSession = ActiveTherapySession(
      id: 'session_1',
      titleAr: 'جلسة علاجية جماعية',
      titleEn: 'Group Therapy Session',
      hostAr: 'د. سارة عبد الرحمن',
      hostEn: 'Dr. Sara Abdelrahman',
      scheduleAr: 'الأربعاء، 20 يونيو • مباشر الآن',
      scheduleEn: 'Wed, June 20 • Live Now',
      isLive: true,
      isVideo: true,
      participantsCount: 14,
    );

    const specialists = [
      SpecialistDoctor(
        id: 'sp1',
        nameAr: 'د. سارة عبد الرحمن',
        nameEn: 'Dr. Sara Abdelrahman',
        specialtyAr: 'علاج سلوكي معرفي',
        specialtyEn: 'Cognitive Behavioral Therapy',
        avatar: 'assets/images/chat1.png',
        rating: 4.9,
      ),
      SpecialistDoctor(
        id: 'sp2',
        nameAr: 'د. عائشة محمد',
        nameEn: 'Dr. Aisha Mohamed',
        specialtyAr: 'التعامل مع الضغوط النفسية',
        specialtyEn: 'Stress & Anxiety Management',
        avatar: 'assets/images/chat2.png',
        rating: 4.8,
      ),
      SpecialistDoctor(
        id: 'sp3',
        nameAr: 'د. نورهان طارق',
        nameEn: 'Dr. Nourhan Tarek',
        specialtyAr: 'الدعم النفسي للأمراض المزمنة',
        specialtyEn: 'Chronic Illness Support',
        avatar: 'assets/images/chat3.png',
        rating: 4.9,
      ),
    ];

    const groupSessions = [
      GroupTherapyItem(
        id: 'gs1',
        titleAr: 'مجتمع الذئبة',
        titleEn: 'Lupus Community',
        descAr: 'شارك تجربتك واستمع لآخرين يمرّون بما تمرّ به',
        descEn: 'Share your experience and listen to others on the same journey',
        hostAr: 'د. سارة عبد الرحمن',
        hostEn: 'Dr. Sara Abdelrahman',
        scheduleAr: 'الموعد: كل خميس - 7 مساءً',
        scheduleEn: 'Schedule: Every Thursday - 7:00 PM',
        isLive: true,
      ),
      GroupTherapyItem(
        id: 'gs2',
        titleAr: 'دائرة الهدوء والتعافي',
        titleEn: 'Calm & Recovery Circle',
        descAr: 'جلسة جماعية أسبوعية لتخفيف التوتر وبناء روتين يومي مريح',
        descEn: 'Weekly group session to reduce stress & build calm routines',
        hostAr: 'د. عائشة محمد',
        hostEn: 'Dr. Aisha Mohamed',
        scheduleAr: 'الموعد: كل أحد - 8 مساءً',
        scheduleEn: 'Schedule: Every Sunday - 8:00 PM',
        isLive: false,
      ),
    ];

    const audioSessions = [
      RecordedAudioSession(
        id: 'au1',
        titleAr: 'التعامل مع الخوف من الانتكاسة',
        titleEn: 'Coping with Fear of Flares',
        durationAr: '12 دقيقة',
        durationEn: '12 min',
        speakerAr: 'د. سارة عبد الرحمن',
        speakerEn: 'Dr. Sara Abdelrahman',
      ),
      RecordedAudioSession(
        id: 'au2',
        titleAr: 'كيف تتقبلين جسدك رغم التغيرات',
        titleEn: 'Embracing Your Body Through Change',
        durationAr: '15 دقيقة',
        durationEn: '15 min',
        speakerAr: 'د. عائشة محمد',
        speakerEn: 'Dr. Aisha Mohamed',
      ),
      RecordedAudioSession(
        id: 'au3',
        titleAr: 'تمارين التنفس العميق قبل النوم',
        titleEn: 'Deep Breathing Before Sleep',
        durationAr: '10 دقائق',
        durationEn: '10 min',
        speakerAr: 'د. نورهان طارق',
        speakerEn: 'Dr. Nourhan Tarek',
      ),
    ];

    return PsychologicalSupportState(
      currentUser: me,
      allMembers: const [amal, sara, maryam, salma, shahd, nora, reem],
      friendRequests: const [nora, reem],
      posts: posts,
      discussions: discussions,
      stories: stories,
      groupMessages: groupMessages,
      privateMessages: privateMessages,
      activeSession: activeSession,
      specialists: specialists,
      groupSessions: groupSessions,
      audioSessions: audioSessions,
    );
  }

  // ── Content Creation ───────────────────────────────────────────────────────
  void addContent({
    required SupportContentType type,
    required String content,
    required PostVisibility visibility,
  }) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    final newPost = SupportPost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      author: state.currentUser,
      content: trimmed,
      timeAgoAr: 'الآن',
      timeAgoEn: 'Just now',
      visibility: visibility,
    );

    switch (type) {
      case SupportContentType.post:
        emit(state.copyWith(posts: [newPost, ...state.posts]));
      case SupportContentType.discussion:
        emit(state.copyWith(discussions: [newPost, ...state.discussions]));
      case SupportContentType.story:
        emit(state.copyWith(stories: [newPost, ...state.stories]));
    }
  }

  // ── Likes & Comments ───────────────────────────────────────────────────────
  void toggleLike(SupportContentType type, String postId) {
    List<SupportPost> updateList(List<SupportPost> list) {
      return list.map((post) {
        if (post.id != postId) return post;
        final willLike = !post.isLikedByMe;
        final updatedLikes = List<SupportMember>.from(post.likes);
        if (willLike) {
          if (!updatedLikes.any((m) => m.id == state.currentUser.id)) {
            updatedLikes.insert(0, state.currentUser);
          }
        } else {
          updatedLikes.removeWhere((m) => m.id == state.currentUser.id);
        }
        return post.copyWith(isLikedByMe: willLike, likes: updatedLikes);
      }).toList();
    }

    switch (type) {
      case SupportContentType.post:
        emit(state.copyWith(posts: updateList(state.posts)));
      case SupportContentType.discussion:
        emit(state.copyWith(discussions: updateList(state.discussions)));
      case SupportContentType.story:
        emit(state.copyWith(stories: updateList(state.stories)));
    }
  }

  void addComment(SupportContentType type, String postId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final newComment = SupportComment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      author: state.currentUser,
      content: trimmed,
      timeAgoAr: 'الآن',
      timeAgoEn: 'Just now',
    );

    List<SupportPost> updateList(List<SupportPost> list) {
      return list.map((post) {
        if (post.id != postId) return post;
        return post.copyWith(comments: [newComment, ...post.comments]);
      }).toList();
    }

    switch (type) {
      case SupportContentType.post:
        emit(state.copyWith(posts: updateList(state.posts)));
      case SupportContentType.discussion:
        emit(state.copyWith(discussions: updateList(state.discussions)));
      case SupportContentType.story:
        emit(state.copyWith(stories: updateList(state.stories)));
    }
  }

  void toggleCommentLike(
      SupportContentType type, String postId, String commentId) {
    List<SupportPost> updateList(List<SupportPost> list) {
      return list.map((post) {
        if (post.id != postId) return post;
        final updatedComments = post.comments.map((c) {
          if (c.id != commentId) return c;
          return c.copyWith(isLiked: !c.isLiked);
        }).toList();
        return post.copyWith(comments: updatedComments);
      }).toList();
    }

    switch (type) {
      case SupportContentType.post:
        emit(state.copyWith(posts: updateList(state.posts)));
      case SupportContentType.discussion:
        emit(state.copyWith(discussions: updateList(state.discussions)));
      case SupportContentType.story:
        emit(state.copyWith(stories: updateList(state.stories)));
    }
  }

  // ── Friends Management ─────────────────────────────────────────────────────
  void acceptFriendRequest(String memberId) {
    final updatedMembers = state.allMembers.map((m) {
      return m.id == memberId ? m.copyWith(isFriend: true) : m;
    }).toList();
    final updatedRequests =
        state.friendRequests.where((m) => m.id != memberId).toList();
    emit(state.copyWith(
      allMembers: updatedMembers,
      friendRequests: updatedRequests,
    ));
  }

  void declineFriendRequest(String memberId) {
    final updatedRequests =
        state.friendRequests.where((m) => m.id != memberId).toList();
    emit(state.copyWith(friendRequests: updatedRequests));
  }

  void addFriend(String memberId) {
    final updatedMembers = state.allMembers.map((m) {
      return m.id == memberId ? m.copyWith(isFriend: true) : m;
    }).toList();
    final updatedRequests =
        state.friendRequests.where((m) => m.id != memberId).toList();
    emit(state.copyWith(
      allMembers: updatedMembers,
      friendRequests: updatedRequests,
    ));
  }

  bool isFriend(String memberId) {
    return state.allMembers.any((m) => m.id == memberId && m.isFriend);
  }

  // ── Group Chat ─────────────────────────────────────────────────────────────
  void sendGroupMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final msg = SupportChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: state.currentUser,
      text: trimmed,
      timestamp: DateTime.now(),
      isMe: true,
    );
    emit(state.copyWith(groupMessages: [...state.groupMessages, msg]));
  }

  // ── Private Chat ───────────────────────────────────────────────────────────
  List<SupportChatMessage> messagesForMember(String memberId) {
    return state.privateMessages[memberId] ?? const [];
  }

  void sendPrivateMessage(SupportMember member, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final current = List<SupportChatMessage>.from(
      state.privateMessages[member.id] ?? const [],
    );
    current.add(
      SupportChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: state.currentUser,
        text: trimmed,
        timestamp: DateTime.now(),
        isMe: true,
      ),
    );
    final updatedMap =
        Map<String, List<SupportChatMessage>>.from(state.privateMessages);
    updatedMap[member.id] = current;
    emit(state.copyWith(privateMessages: updatedMap));
  }

  void receiveSimulatedPrivateReply(SupportMember member, String replyText) {
    final current = List<SupportChatMessage>.from(
      state.privateMessages[member.id] ?? const [],
    );
    current.add(
      SupportChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_r',
        sender: member,
        text: replyText,
        timestamp: DateTime.now(),
        isMe: false,
      ),
    );
    final updatedMap =
        Map<String, List<SupportChatMessage>>.from(state.privateMessages);
    updatedMap[member.id] = current;
    emit(state.copyWith(privateMessages: updatedMap));
  }

  // ── Booked Specialist Sessions ─────────────────────────────────────────────
  void bookSession({
    required String doctorName,
    required String specialty,
    required String doctorAvatar,
    required String slotLabel,
    required bool isVideo,
  }) {
    final booking = BookedSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      doctorName: doctorName,
      specialty: specialty,
      doctorAvatar: doctorAvatar,
      slotLabel: slotLabel,
      isVideo: isVideo,
    );
    emit(state.copyWith(bookedSessions: [booking, ...state.bookedSessions]));
  }

  void cancelBookedSession(String bookingId) {
    emit(state.copyWith(
      bookedSessions:
          state.bookedSessions.where((b) => b.id != bookingId).toList(),
    ));
  }

  // ── Volunteer & Role Management ────────────────────────────────────────────
  void setUserRole(AppUserRole role) {
    emit(state.copyWith(userRole: role));
  }

  void registerVolunteer(VolunteerRole role) {
    emit(state.copyWith(volunteerRole: role));
  }

  void addGroupTherapySession({
    required String title,
    required String hostName,
    required String description,
    required String scheduleLabel,
  }) {
    final item = GroupTherapyItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      titleAr: title,
      titleEn: title,
      descAr: description,
      descEn: description,
      hostAr: hostName,
      hostEn: hostName,
      scheduleAr: scheduleLabel,
      scheduleEn: scheduleLabel,
      isLive: true,
    );
    emit(state.copyWith(groupSessions: [item, ...state.groupSessions]));
  }

  void addRecordedAudioSession({
    required String title,
    required String duration,
    required String speaker,
  }) {
    final item = RecordedAudioSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      titleAr: title,
      titleEn: title,
      durationAr: duration,
      durationEn: duration,
      speakerAr: speaker,
      speakerEn: speaker,
    );
    emit(state.copyWith(audioSessions: [item, ...state.audioSessions]));
  }
}
