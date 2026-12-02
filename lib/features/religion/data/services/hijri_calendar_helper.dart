class HijriDate {
  final int day;
  final int month; // 1..12
  final int year;

  const HijriDate({
    required this.day,
    required this.month,
    required this.year,
  });

  static const List<String> monthsAr = [
    'مُحرَّم',
    'صَفَر',
    'رَبيع الأوَّل',
    'رَبيع الثَّاني',
    'جُمادى الأُولى',
    'جُمادى الآخِرة',
    'رَجَب',
    'شَعبان',
    'رَمَضان',
    'شَوَّال',
    'ذو القَعدة',
    'ذو الحِجَّة',
  ];

  static const List<String> monthsEn = [
    'Muharram',
    'Safar',
    'Rabi al-Awwal',
    'Rabi al-Thani',
    'Jumada al-Ula',
    'Jumada al-Akhirah',
    'Rajab',
    'Shaban',
    'Ramadan',
    'Shawwal',
    'Dhul Qadah',
    'Dhul Hijjah',
  ];

  String monthName(bool isAr) =>
      isAr ? monthsAr[(month - 1).clamp(0, 11)] : monthsEn[(month - 1).clamp(0, 11)];

  String formatted(bool isAr) {
    if (isAr) {
      return '$day ${monthName(true)} $year هـ';
    }
    return '$day ${monthName(false)} $year AH';
  }

  /// Standard Kuwaiti algorithmic conversion from Gregorian to Hijri.
  factory HijriDate.fromGregorian(DateTime date) {
    final day = date.day;
    final month = date.month;
    final year = date.year;

    int m = month;
    int y = year;
    if (m < 3) {
      y -= 1;
      m += 12;
    }

    int a = y ~/ 100;
    int b = 2 - a + (a ~/ 4);
    if (y < 1583) b = 0;
    if (y == 1582) {
      if (m > 10) b = -10;
      if (m == 10) {
        b = 0;
        if (day > 4) b = -10;
      }
    }

    final jd = (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524;

    const iyear = 10631.0 / 30.0;
    const epochAstro = 1948084;
    const shift1 = 8.01 / 60.0;

    double z = (jd - epochAstro).toDouble();
    final cyc = (z / 10631.0).floor();
    z -= 10631 * cyc;
    final j = ((z - shift1) / iyear).floor();
    final iy = 30 * cyc + j;
    z -= (j * iyear + shift1).floor();
    int im = ((z + 28.5001) / 29.5).floor();
    if (im == 13) im = 12;
    final id = (z - (29.5001 * im - 29).floor()).floor();

    return HijriDate(
      day: id.clamp(1, 30),
      month: im.clamp(1, 12),
      year: iy,
    );
  }
}
