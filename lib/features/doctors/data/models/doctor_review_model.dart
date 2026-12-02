class DoctorReviewModel {
  final String id;
  final String reviewerNameAr;
  final String reviewerNameEn;
  final int rating; // 1..5
  final String commentAr;
  final String commentEn;
  final List<String> tags; // tag keys
  final DateTime createdAt;
  final int helpfulCount;
  final bool isMarkedHelpfulByMe;

  const DoctorReviewModel({
    required this.id,
    required this.reviewerNameAr,
    required this.reviewerNameEn,
    required this.rating,
    required this.commentAr,
    required this.commentEn,
    this.tags = const [],
    required this.createdAt,
    this.helpfulCount = 0,
    this.isMarkedHelpfulByMe = false,
  });

  String displayReviewer(bool isArabic) =>
      isArabic ? reviewerNameAr : reviewerNameEn;

  String displayComment(bool isArabic) =>
      isArabic ? commentAr : commentEn;

  DoctorReviewModel copyWith({
    int? helpfulCount,
    bool? isMarkedHelpfulByMe,
  }) {
    return DoctorReviewModel(
      id: id,
      reviewerNameAr: reviewerNameAr,
      reviewerNameEn: reviewerNameEn,
      rating: rating,
      commentAr: commentAr,
      commentEn: commentEn,
      tags: tags,
      createdAt: createdAt,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      isMarkedHelpfulByMe: isMarkedHelpfulByMe ?? this.isMarkedHelpfulByMe,
    );
  }
}
