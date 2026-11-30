class LupusEncouragementMessage {
  final String titleAr;
  final String titleEn;
  final String messageAr;
  final String messageEn;
  final String badgeAr;
  final String badgeEn;

  const LupusEncouragementMessage({
    required this.titleAr,
    required this.titleEn,
    required this.messageAr,
    required this.messageEn,
    required this.badgeAr,
    required this.badgeEn,
  });

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String message(bool isArabic) => isArabic ? messageAr : messageEn;
  String badge(bool isArabic) => isArabic ? badgeAr : badgeEn;
}

abstract class LupusEncouragementMessages {
  static const List<LupusEncouragementMessage> messages = [
    LupusEncouragementMessage(
      titleAr: 'أحسنتِ يا بطلة! 💜',
      titleEn: 'Well done, warrior! 💜',
      messageAr:
          'التزامك بجرعتك اليوم خطوة رائعة نحو أيام أهدأ وأقوى. جسمك يشكرك على هذا الاهتمام، وأنتِ دائمًا أقوى من الذئبة.',
      messageEn:
          'Taking your dose today is a wonderful step toward calmer, stronger days. Your body thanks you — you are always stronger than lupus.',
      badgeAr: 'خطوة نحو التعافي',
      badgeEn: 'Step Toward Wellness',
    ),
    LupusEncouragementMessage(
      titleAr: 'فخورون بالتزامك! 🌸',
      titleEn: 'So proud of your consistency! 🌸',
      messageAr:
          'كل جرعة تأخذينها في موعدها تحميكِ وتقلل من نوبات النشاط. استمري يا جميلة، رحلتك مع العلاج تصنع فرقًا حقيقيًا.',
      messageEn:
          'Every on-time dose protects you and helps reduce flares. Keep going — your treatment journey makes a real difference.',
      badgeAr: 'بطلة اليوم',
      badgeEn: "Today's Champion",
    ),
    LupusEncouragementMessage(
      titleAr: 'أنتِ تصنعين فرقًا كبيرًا ✨',
      titleEn: 'You are making a big difference ✨',
      messageAr:
          'الانتظام في الدواء هو سر استقرار الذئبة الحمراء. شكرًا لأنك تضعين صحتك أولوية وتعتنين بنفسك بحب.',
      messageEn:
          'Staying consistent with your medication is the key to keeping lupus calm. Thank you for prioritizing your health with care.',
      badgeAr: 'التزام رائع',
      badgeEn: 'Great Consistency',
    ),
    LupusEncouragementMessage(
      titleAr: 'استمري بهذا التألق! 🦋',
      titleEn: 'Keep shining bright! 🦋',
      messageAr:
          'مثل الفراشة التي ترمز لمرضى الذئبة، قوتك في هدوئك وإصرارك. كل يوم تلتزمين فيه هو انتصار جديد لكِ.',
      messageEn:
          'Just like the lupus butterfly, your strength lies in your calm and persistence. Every consistent day is a new victory.',
      badgeAr: 'قوة الفراشة',
      badgeEn: 'Butterfly Strength',
    ),
    LupusEncouragementMessage(
      titleAr: 'بارك الله في صحتك وعافيتك 🤍',
      titleEn: 'Wishing you strength and wellness 🤍',
      messageAr:
          'أخذ الدواء في وقته عادة صغيرة بأثر عظيم على راحتك وطاقتك. دمتِ بخير وعافية وراحة بال.',
      messageEn:
          'Taking your medication on time is a small habit with a huge impact on your comfort and energy. Stay well and peaceful.',
      badgeAr: 'عناية مستمرة',
      badgeEn: 'Ongoing Care',
    ),
    LupusEncouragementMessage(
      titleAr: 'رائع جدًا! 👏',
      titleEn: 'Amazing job! 👏',
      messageAr:
          'تذكّري دائمًا أنكِ لستِ وحدكِ في هذه الرحلة. كل جرعة هي استثمار في أيام مليئة بالنشاط والابتسامة.',
      messageEn:
          'Always remember you are not alone on this journey. Every dose is an investment in brighter, happier days.',
      badgeAr: 'رحلة الأمل',
      badgeEn: 'Journey of Hope',
    ),
  ];

  static LupusEncouragementMessage pickForIndex(int index) {
    return messages[index % messages.length];
  }
}
