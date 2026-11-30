enum SupportContentType { post, discussion, story }

enum PostVisibility { public, friends }

class SupportMember {
  final String id;
  final String nameAr;
  final String nameEn;
  final String avatar;
  final String bioAr;
  final String bioEn;
  final bool isOnline;
  final bool isFriend;
  final bool isFeatured;

  const SupportMember({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.avatar,
    this.bioAr = 'عضوة في مجتمع الدعم النفسي 💜',
    this.bioEn = 'Member of the psychological support community 💜',
    this.isOnline = true,
    this.isFriend = false,
    this.isFeatured = false,
  });

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String bio(bool isArabic) => isArabic ? bioAr : bioEn;

  SupportMember copyWith({
    bool? isOnline,
    bool? isFriend,
    bool? isFeatured,
  }) {
    return SupportMember(
      id: id,
      nameAr: nameAr,
      nameEn: nameEn,
      avatar: avatar,
      bioAr: bioAr,
      bioEn: bioEn,
      isOnline: isOnline ?? this.isOnline,
      isFriend: isFriend ?? this.isFriend,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }
}

class SupportComment {
  final String id;
  final SupportMember author;
  final String content;
  final String timeAgoAr;
  final String timeAgoEn;
  final bool isLiked;

  const SupportComment({
    required this.id,
    required this.author,
    required this.content,
    required this.timeAgoAr,
    required this.timeAgoEn,
    this.isLiked = false,
  });

  String timeAgo(bool isArabic) => isArabic ? timeAgoAr : timeAgoEn;

  SupportComment copyWith({bool? isLiked}) {
    return SupportComment(
      id: id,
      author: author,
      content: content,
      timeAgoAr: timeAgoAr,
      timeAgoEn: timeAgoEn,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}

class SupportPost {
  final String id;
  final SupportContentType type;
  final SupportMember author;
  final String content;
  final String timeAgoAr;
  final String timeAgoEn;
  final PostVisibility visibility;
  final List<SupportMember> likes;
  final List<SupportComment> comments;
  final bool isLikedByMe;
  final bool isFeatured;

  const SupportPost({
    required this.id,
    required this.type,
    required this.author,
    required this.content,
    required this.timeAgoAr,
    required this.timeAgoEn,
    this.visibility = PostVisibility.public,
    this.likes = const [],
    this.comments = const [],
    this.isLikedByMe = false,
    this.isFeatured = false,
  });

  String timeAgo(bool isArabic) => isArabic ? timeAgoAr : timeAgoEn;

  SupportPost copyWith({
    List<SupportMember>? likes,
    List<SupportComment>? comments,
    bool? isLikedByMe,
  }) {
    return SupportPost(
      id: id,
      type: type,
      author: author,
      content: content,
      timeAgoAr: timeAgoAr,
      timeAgoEn: timeAgoEn,
      visibility: visibility,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      isFeatured: isFeatured,
    );
  }
}

class SupportChatMessage {
  final String id;
  final SupportMember sender;
  final String text;
  final DateTime timestamp;
  final bool isMe;

  const SupportChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    required this.isMe,
  });
}

class ActiveTherapySession {
  final String id;
  final String titleAr;
  final String titleEn;
  final String hostAr;
  final String hostEn;
  final String scheduleAr;
  final String scheduleEn;
  final bool isLive;
  final bool isVideo;
  final int participantsCount;

  const ActiveTherapySession({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.hostAr,
    required this.hostEn,
    required this.scheduleAr,
    required this.scheduleEn,
    required this.isLive,
    required this.isVideo,
    required this.participantsCount,
  });

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String host(bool isArabic) => isArabic ? hostAr : hostEn;
  String schedule(bool isArabic) => isArabic ? scheduleAr : scheduleEn;
}

class BookedSession {
  final String id;
  final String doctorName;
  final String specialty;
  final String doctorAvatar;
  final String slotLabel;
  final bool isVideo;

  const BookedSession({
    required this.id,
    required this.doctorName,
    required this.specialty,
    required this.doctorAvatar,
    required this.slotLabel,
    required this.isVideo,
  });
}

enum AppUserRole { patient, doctor }

enum VolunteerRole { none, therapist, audioCreator }

class SpecialistDoctor {
  final String id;
  final String nameAr;
  final String nameEn;
  final String specialtyAr;
  final String specialtyEn;
  final String avatar;
  final double rating;

  const SpecialistDoctor({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.specialtyAr,
    required this.specialtyEn,
    required this.avatar,
    this.rating = 4.9,
  });

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String specialty(bool isArabic) => isArabic ? specialtyAr : specialtyEn;
}

class GroupTherapyItem {
  final String id;
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;
  final String hostAr;
  final String hostEn;
  final String scheduleAr;
  final String scheduleEn;
  final bool isLive;

  const GroupTherapyItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
    required this.hostAr,
    required this.hostEn,
    required this.scheduleAr,
    required this.scheduleEn,
    this.isLive = false,
  });

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String desc(bool isArabic) => isArabic ? descAr : descEn;
  String host(bool isArabic) => isArabic ? hostAr : hostEn;
  String schedule(bool isArabic) => isArabic ? scheduleAr : scheduleEn;
}

class RecordedAudioSession {
  final String id;
  final String titleAr;
  final String titleEn;
  final String durationAr;
  final String durationEn;
  final String speakerAr;
  final String speakerEn;

  const RecordedAudioSession({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.durationAr,
    required this.durationEn,
    required this.speakerAr,
    required this.speakerEn,
  });

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String duration(bool isArabic) => isArabic ? durationAr : durationEn;
  String speaker(bool isArabic) => isArabic ? speakerAr : speakerEn;
}
