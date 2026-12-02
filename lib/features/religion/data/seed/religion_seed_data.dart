import 'package:flutter/material.dart';
import 'package:lupus_app/features/religion/data/models/religion_models.dart';

class ReligionSeedData {
  // ── 15 Comprehensive Adhkar & Dua Categories ──────────────────────────────
  static const List<AdhkarCategoryModel> adhkarCategories = [
    AdhkarCategoryModel(
      id: 'morning',
      titleAr: 'أذكار الصباح',
      titleEn: 'Morning Adhkar',
      icon: Icons.wb_sunny_rounded,
      accentColor: Color(0xFFD97706),
      items: [
        DhikrItemModel(
          id: 'm1',
          textAr:
              'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
          translationEn:
              'We have reached the morning and at this very time all sovereignty belongs to Allah, and all praise is for Allah.',
          benefitAr: 'من قالها حين يصبح أُعطي خير هذا اليوم وصُرف عنه شره.',
          benefitEn: 'Seeking the goodness of the day and protection from its harm.',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'm2',
          textAr:
              'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ.',
          translationEn:
              'O Allah, grant my body health; O Allah, grant my hearing health; O Allah, grant my sight health. None has the right to be worshipped except You.',
          benefitAr: 'دعاء عظيم بالعافية في البدن والسمع والبصر.',
          benefitEn: 'A treasured supplication for physical well-being.',
          repeatCount: 3,
        ),
        DhikrItemModel(
          id: 'm3',
          textAr:
              'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
          translationEn:
              'In the name of Allah, with whose name nothing on earth or in heaven can cause harm, and He is the All-Hearing, All-Knowing.',
          benefitAr: 'من قالها ثلاثًا لم يضره شيء بإذن الله.',
          benefitEn: 'Recited three times for protection throughout the day.',
          repeatCount: 3,
        ),
        DhikrItemModel(
          id: 'm4',
          textAr:
              'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.',
          translationEn:
              'Allah is sufficient for me; there is no deity except Him. Upon Him I rely, and He is the Lord of the Mighty Throne.',
          benefitAr: 'من قالها سبعًا كفاه الله ما أهمه.',
          benefitEn: 'Recited seven times for relief from worries.',
          repeatCount: 7,
        ),
        DhikrItemModel(
          id: 'm5',
          textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ.',
          translationEn:
              'Glory be to Allah and praise Him; Glory be to Allah the Supreme.',
          repeatCount: 10,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'evening',
      titleAr: 'أذكار المساء',
      titleEn: 'Evening Adhkar',
      icon: Icons.nights_stay_rounded,
      accentColor: Color(0xFF6D28D9),
      items: [
        DhikrItemModel(
          id: 'e1',
          textAr:
              'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
          translationEn:
              'We have reached the evening and all sovereignty belongs to Allah, and all praise is for Allah.',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'e2',
          textAr:
              'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
          translationEn:
              'I seek refuge in the perfect words of Allah from the evil of what He has created.',
          benefitAr: 'حفظ وطمأنينة في المساء والليل.',
          benefitEn: 'Evening protection and peace of mind.',
          repeatCount: 3,
        ),
        DhikrItemModel(
          id: 'e3',
          textAr:
              'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.',
          translationEn:
              'O Allah, by You we enter the evening, by You we enter the morning, by You we live, by You we die, and to You is the final return.',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'e4',
          textAr: 'اللَّهُمَّ صَلِّ وَسَلِّمْ وَبَارِكْ عَلَى نَبِيِّنَا مُحَمَّدٍ.',
          translationEn:
              'O Allah, send peace and blessings upon our Prophet Muhammad.',
          repeatCount: 10,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'sleep_wake',
      titleAr: 'النوم والاستيقاظ',
      titleEn: 'Sleep & Waking Up',
      icon: Icons.bedtime_rounded,
      accentColor: Color(0xFF4F46E5),
      items: [
        DhikrItemModel(
          id: 'sw1',
          textAr: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.',
          translationEn: 'In Your name, O Allah, I die and I live.',
          benefitAr: 'يُقال عند النوم.',
          benefitEn: 'Recited before sleeping.',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'sw2',
          textAr: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.',
          translationEn:
              'O Allah, protect me from Your punishment on the Day You resurrect Your servants.',
          repeatCount: 3,
        ),
        DhikrItemModel(
          id: 'sw3',
          textAr:
              'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ.',
          translationEn:
              'All praise is for Allah who gave us life after having taken it from us, and unto Him is the resurrection.',
          benefitAr: 'يُقال عند الاستيقاظ من النوم.',
          benefitEn: 'Recited upon waking up.',
          repeatCount: 1,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'healing',
      titleAr: 'أذكار المرض والشفاء',
      titleEn: 'Healing & Illness',
      icon: Icons.healing_rounded,
      accentColor: Color(0xFF059669),
      items: [
        DhikrItemModel(
          id: 'h1',
          textAr:
              'اللَّهُمَّ رَبَّ النَّاسِ، أَذْهِبِ الْبَأْسَ، اشْفِ أَنْتَ الشَّافِي، لَا شِفَاءَ إِلَّا شِفَاؤُكَ، شِفَاءً لَا يُغَادِرُ سَقَمًا.',
          translationEn:
              'O Allah, Lord of mankind, remove the harm and heal, for You are the Healer. There is no healing except Your healing, a healing that leaves behind no illness.',
          benefitAr: 'دعاء نبوي عظيم للشفاء والعافية.',
          benefitEn: 'Prophetic supplication for complete healing.',
          repeatCount: 3,
        ),
        DhikrItemModel(
          id: 'h2',
          textAr:
              'بِسْمِ اللَّهِ (ثلاثًا) — أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ.',
          translationEn:
              'In the name of Allah (3x) — I seek refuge in Allah and His power from the evil of what I feel and fear.',
          benefitAr: 'تضع يدك على موضع الألم وتقوله سبع مرات.',
          benefitEn: 'Place your hand on the area of pain and recite 7 times.',
          repeatCount: 7,
        ),
        DhikrItemModel(
          id: 'h3',
          textAr:
              'أَسْأَلُ اللَّهَ الْعَظِيمَ رَبَّ الْعَرْشِ الْعَظِيمِ أَنْ يَشْفِيَنِي.',
          translationEn:
              'I ask Allah the Almighty, Lord of the Mighty Throne, to heal me.',
          repeatCount: 7,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'distress',
      titleAr: 'أدعية الهم والكرب',
      titleEn: 'Relief from Anxiety',
      icon: Icons.favorite_rounded,
      accentColor: Color(0xFFDB2777),
      items: [
        DhikrItemModel(
          id: 'd1',
          textAr:
              'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ.',
          translationEn:
              'There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers.',
          benefitAr: 'دعاء ذي النون؛ ما دعا به مكروب إلا فرّج الله عنه.',
          benefitEn: 'Supplication of Prophet Yunus for relief from distress.',
          repeatCount: 3,
        ),
        DhikrItemModel(
          id: 'd2',
          textAr:
              'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ.',
          translationEn:
              'O Allah, I seek refuge in You from worry and grief, helplessness and laziness.',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'd3',
          textAr:
              'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ.',
          translationEn:
              'O Ever-Living, O Sustainer, in Your mercy I seek relief. Rectify all of my affairs and do not leave me to myself even for the blink of an eye.',
          repeatCount: 3,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'prayer',
      titleAr: 'أذكار الصلاة',
      titleEn: 'Prayer Adhkar',
      icon: Icons.mosque_rounded,
      accentColor: Color(0xFF0D9488),
      items: [
        DhikrItemModel(
          id: 'p1',
          textAr:
              'أَسْتَغْفِرُ اللَّهَ (ثلاثًا) — اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
          translationEn:
              'I seek Allah’s forgiveness (3x) — O Allah, You are Peace and from You comes peace.',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'p2',
          textAr: 'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَاللَّهُ أَكْبَرُ.',
          translationEn: 'Glory be to Allah, Praise be to Allah, Allah is the Greatest.',
          repeatCount: 33,
        ),
        DhikrItemModel(
          id: 'p3',
          textAr:
              'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ.',
          translationEn:
              'O Allah, help me to remember You, give thanks to You, and worship You well.',
          repeatCount: 1,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'adhan',
      titleAr: 'أذكار الأذان',
      titleEn: 'Adhan Adhkar',
      icon: Icons.campaign_rounded,
      accentColor: Color(0xFF0284C7),
      items: [
        DhikrItemModel(
          id: 'ad1',
          textAr:
              'اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ، وَالصَّلَاةِ الْقَائِمَةِ، آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ، وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ.',
          translationEn:
              'O Allah, Lord of this perfect call and established prayer, grant Muhammad the highest rank and praiseworthy station.',
          repeatCount: 1,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'wudu',
      titleAr: 'أذكار الوضوء',
      titleEn: 'Wudu Adhkar',
      icon: Icons.water_drop_rounded,
      accentColor: Color(0xFF0891B2),
      items: [
        DhikrItemModel(
          id: 'w1',
          textAr: 'بِسْمِ اللَّهِ (قبل الوضوء).',
          translationEn: 'In the name of Allah (before Wudu).',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'w2',
          textAr:
              'أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ، اللَّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ وَاجْعَلْنِي مِنَ الْمُتَطَهِّرِينَ.',
          translationEn:
              'I bear witness that none has the right to be worshipped but Allah, and Muhammad is His servant and messenger. O Allah, make me among the repentant and the purified.',
          repeatCount: 1,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'home',
      titleAr: 'أذكار المنزل',
      titleEn: 'Home Adhkar',
      icon: Icons.home_rounded,
      accentColor: Color(0xFF7C3AED),
      items: [
        DhikrItemModel(
          id: 'hm1',
          textAr:
              'بِسْمِ اللَّهِ وَلَجْنَا، وَبِسْمِ اللَّهِ خَرَجْنَا، وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا.',
          translationEn:
              'In the name of Allah we enter, in the name of Allah we leave, and upon our Lord we rely.',
          benefitAr: 'عند دخول المنزل.',
          benefitEn: 'When entering home.',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'hm2',
          textAr:
              'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ.',
          translationEn:
              'In the name of Allah, I place my trust in Allah, and there is no power nor might except with Allah.',
          benefitAr: 'عند الخروج من المنزل.',
          benefitEn: 'When leaving home.',
          repeatCount: 1,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'food',
      titleAr: 'أذكار الطعام',
      titleEn: 'Food Adhkar',
      icon: Icons.restaurant_rounded,
      accentColor: Color(0xFF16A34A),
      items: [
        DhikrItemModel(
          id: 'f1',
          textAr: 'بِسْمِ اللَّهِ — وإذا نسيت في أوله: بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ.',
          translationEn: 'In the name of Allah (at the beginning and end).',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'f2',
          textAr:
              'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ.',
          translationEn:
              'All praise is for Allah who fed me this and provided it for me without any might or power from myself.',
          repeatCount: 1,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'travel',
      titleAr: 'أذكار السفر',
      titleEn: 'Travel Adhkar',
      icon: Icons.flight_takeoff_rounded,
      accentColor: Color(0xFF2563EB),
      items: [
        DhikrItemModel(
          id: 't1',
          textAr:
              'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ.',
          translationEn:
              'Glory be to Him who has subjected this to us, and we could never have done it by our efforts. Indeed, to our Lord we will return.',
          repeatCount: 1,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'weather',
      titleAr: 'أذكار الطقس والمطر',
      titleEn: 'Weather & Rain',
      icon: Icons.cloud_rounded,
      accentColor: Color(0xFF0369A1),
      items: [
        DhikrItemModel(
          id: 'wt1',
          textAr: 'اللَّهُمَّ صَيِّبًا نَافِعًا.',
          translationEn: 'O Allah, make it a beneficial rain.',
          benefitAr: 'عند نزول المطر.',
          benefitEn: 'When it rains.',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'wt2',
          textAr:
              'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَهَا وَأَعُوذُ بِكَ مِنْ شَرِّهَا.',
          translationEn:
              'O Allah, I ask You for its good and seek refuge in You from its evil.',
          benefitAr: 'عند هبوب الريح.',
          benefitEn: 'When the wind blows.',
          repeatCount: 1,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'marriage',
      titleAr: 'أذكار الزواج والأهل',
      titleEn: 'Marriage & Family',
      icon: Icons.diversity_1_rounded,
      accentColor: Color(0xFFE11D48),
      items: [
        DhikrItemModel(
          id: 'mr1',
          textAr:
              'بَارَكَ اللَّهُ لَكَ، وَبَارَكَ عَلَيْكَ، وَجَمَعَ بَيْنَكُمَا فِي خَيْرٍ.',
          translationEn:
              'May Allah bless you, shower His blessings upon you, and unite you both in goodness.',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'mr2',
          textAr:
              'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا.',
          translationEn:
              'Our Lord, grant us from among our spouses and offspring comfort to our eyes.',
          repeatCount: 1,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'ruqyah',
      titleAr: 'الرقية الشرعية',
      titleEn: 'Ruqyah',
      icon: Icons.shield_moon_rounded,
      accentColor: Color(0xFF6366F1),
      items: [
        DhikrItemModel(
          id: 'r1',
          textAr:
              'قراءة سورة الفاتحة، وآية الكرسي، وخواتيم سورة البقرة، والمعوذتين والإخلاص ثلاث مرات.',
          translationEn:
              'Recite Al-Fatihah, Ayat al-Kursi, the last two verses of Al-Baqarah, and Al-Ikhlas, Al-Falaq, An-Nas (3 times).',
          repeatCount: 3,
        ),
        DhikrItemModel(
          id: 'r2',
          textAr:
              'أُعِيذُ نَفْسِي بِكَلِمَاتِ اللَّهِ التَّامَّةِ مِنْ كُلِّ شَيْطَانٍ وَهَامَّةٍ، وَمِنْ كُلِّ عَيْنٍ لَامَّةٍ.',
          translationEn:
              'I seek protection in the perfect words of Allah from every harm and envious eye.',
          repeatCount: 3,
        ),
      ],
    ),
    AdhkarCategoryModel(
      id: 'istighfar',
      titleAr: 'صيغ الاستغفار',
      titleEn: 'Istighfar',
      icon: Icons.auto_awesome_rounded,
      accentColor: Color(0xFF9333EA),
      items: [
        DhikrItemModel(
          id: 'is1',
          textAr:
              'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
          translationEn:
              'Sayyid al-Istighfar — O Allah, You are my Lord, none has the right to be worshipped except You. Forgive me, for none forgives sins except You.',
          benefitAr: 'سيد الاستغفار.',
          benefitEn: 'The Master Supplication for Forgiveness.',
          repeatCount: 1,
        ),
        DhikrItemModel(
          id: 'is2',
          textAr: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ.',
          translationEn: 'I seek forgiveness from Allah the Almighty and repent to Him.',
          repeatCount: 33,
        ),
      ],
    ),
  ];

  // ── 7 Requested Scholars & Podcasts (Live YouTube Links — Easily Editable) ─
  static const List<ScholarTalkModel> scholarTalks = [
    ScholarTalkModel(
      id: 'sch_1',
      scholarAr: 'أحمد العربي',
      scholarEn: 'Ahmed El-Araby',
      titleAr: 'رسائل طمأنينة في الصبر على الابتلاء',
      titleEn: 'Reassuring Reflections on Patience in Trials',
      topicAr: 'الصبر وحسن الظن بالله',
      topicEn: 'Patience & Trust in Allah',
      youtubeUrl:
          'https://www.youtube.com/results?search_query=%D8%A3%D8%AD%D9%85%D8%AF+%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A+%D8%A7%D9%84%D8%B5%D8%A8%D8%B1+%D8%B9%D9%84%D9%89+%D8%A7%D9%84%D8%A7%D8%A8%D8%AA%D9%84%D8%A7%D8%A1',
      accentColor: Color(0xFF7C3AED),
    ),
    ScholarTalkModel(
      id: 'sch_2',
      scholarAr: 'محمد الغليظ',
      scholarEn: 'Mohamed El-Ghaliz',
      titleAr: 'كيف يرفع الله قدرك بالابتلاء والرضا؟',
      titleEn: 'How Trials Elevate You with Contentment',
      topicAr: 'الرضا وقت الشدة',
      topicEn: 'Contentment in Hardship',
      youtubeUrl:
          'https://www.youtube.com/results?search_query=%D9%85%D8%AD%D9%85%D8%AF+%D8%A7%D9%84%D8%BA%D9%84%D9%8A%D8%B8+%D8%A7%D9%84%D8%A7%D8%A8%D8%AA%D9%84%D8%A7%D8%A1+%D9%88%D8%A7%D9%84%D8%B5%D8%A8%D8%B1',
      accentColor: Color(0xFF0891B2),
    ),
    ScholarTalkModel(
      id: 'sch_3',
      scholarAr: 'أمير منير',
      scholarEn: 'Amir Mounir',
      titleAr: 'لماذا يبتلينا الله؟ وكيف نطمئن؟',
      titleEn: 'Why Are We Tested? Finding True Peace',
      topicAr: 'السكينة والإيمان',
      topicEn: 'Serenity & Faith',
      youtubeUrl:
          'https://www.youtube.com/results?search_query=%D8%A3%D9%85%D9%8A%D8%B1+%D9%85%D9%86%D9%8A%D8%B1+%D8%A7%D9%84%D8%A7%D8%A8%D8%AA%D9%84%D8%A7%D8%A1+%D9%88%D8%A7%D9%84%D8%B5%D8%A8%D8%B1',
      accentColor: Color(0xFF059669),
    ),
    ScholarTalkModel(
      id: 'sch_4',
      scholarAr: 'ياسر ممدوح',
      scholarEn: 'Yasser Mamdouh',
      titleAr: 'مع الله في أوقات التعب والضيق',
      titleEn: 'With Allah in Moments of Fatigue & Hardship',
      topicAr: 'جبر الخواطر والفرج',
      topicEn: 'Hope & Relief',
      youtubeUrl:
          'https://www.youtube.com/results?search_query=%D9%8A%D8%A7%D8%B3%D8%B1+%D9%85%D9%85%D8%AF%D9%88%D8%AD+%D8%A7%D9%84%D8%A7%D8%A8%D8%AA%D9%84%D8%A7%D8%A1+%D9%88%D8%A7%D9%84%D8%B5%D8%A8%D8%B1',
      accentColor: Color(0xFFD97706),
    ),
    ScholarTalkModel(
      id: 'sch_5',
      scholarAr: 'كريم إسماعيل',
      scholarEn: 'Karim Ismail',
      titleAr: 'التعامل النفسي والإيماني مع الألم والتعب',
      titleEn: 'Emotional & Spiritual Strength Through Pain',
      topicAr: 'الدعم النفسي والرضا',
      topicEn: 'Mental & Spiritual Resilience',
      youtubeUrl:
          'https://www.youtube.com/results?search_query=%D9%83%D8%B1%D9%8A%D9%85+%D8%A5%D8%B3%D9%85%D8%A7%D8%B9%D9%8A%D9%84+%D8%A7%D9%84%D8%A7%D8%A8%D8%AA%D9%84%D8%A7%D8%A1+%D9%88%D8%A7%D9%84%D8%B1%D8%B6%D8%A7',
      accentColor: Color(0xFFDB2777),
    ),
    ScholarTalkModel(
      id: 'sch_6',
      scholarAr: 'د. أحمد إبراهيم',
      scholarEn: 'Dr. Ahmed Ibrahim',
      titleAr: 'طمأنينة القلب وحسن التوكل على الله',
      titleEn: 'Peace of Heart & Deep Reliance on Allah',
      topicAr: 'التوكل والطمأنينة',
      topicEn: 'Reliance & Calm',
      youtubeUrl:
          'https://www.youtube.com/results?search_query=%D8%AF%D9%83%D8%AA%D9%88%D8%B1+%D8%A3%D8%AD%D9%85%D8%AF+%D8%A5%D8%A8%D8%B1%D8%A7%D9%87%D9%8A%D9%85+%D8%A7%D9%84%D8%A7%D8%A8%D8%AA%D9%84%D8%A7%D8%A1+%D9%88%D8%A7%D9%84%D8%B5%D8%A8%D8%B1',
      accentColor: Color(0xFF4F46E5),
    ),
    ScholarTalkModel(
      id: 'sch_7',
      scholarAr: 'بودكاست فاهم',
      scholarEn: 'Fahem Podcast',
      titleAr: 'حلقات فاهم عن الابتلاء والسكينة النفسية',
      titleEn: 'Fahem Podcast: Trials, Patience & Inner Peace',
      topicAr: 'بودكاست صوتي ومرئي',
      topicEn: 'Audio & Video Podcast',
      youtubeUrl:
          'https://www.youtube.com/results?search_query=%D8%A8%D9%88%D8%AF%D9%83%D8%A7%D8%B3%D8%AA+%D9%81%D8%A7%D9%87%D9%85+%D8%A7%D9%84%D8%A7%D8%A8%D8%AA%D9%84%D8%A7%D8%A1',
      isPodcast: true,
      accentColor: Color(0xFF0D9488),
    ),
  ];

  // ── Islamic Historical Events Across All 12 Hijri Months ──────────────────
  static const List<HijriEventModel> hijriEvents = [
    HijriEventModel(
      id: 'ev_1',
      hijriDay: 10,
      hijriMonth: 1,
      hijriYearLabelAr: 'عاشوراء',
      hijriYearLabelEn: 'Ashura',
      titleAr: 'نجاة نبي الله موسى عليه السلام وقومه',
      titleEn: 'Salvation of Prophet Musa (AS) and His People',
      descAr:
          'يوم عاشوراء؛ نجّى الله فيه موسى عليه السلام من فرعون، فصامه النبي ﷺ شكرًا لله وحثّ على صيامه لما فيه من تكفير سنة ماضية.',
      descEn:
          'On the 10th of Muharram, Allah saved Prophet Musa (AS); the Prophet ﷺ fasted this day in gratitude.',
    ),
    HijriEventModel(
      id: 'ev_2',
      hijriDay: 1,
      hijriMonth: 2,
      hijriYearLabelAr: '7 هـ',
      hijriYearLabelEn: '7 AH',
      titleAr: 'إسلام خالد بن الوليد وعمرو بن العاص',
      titleEn: 'Acceptance of Islam by Khalid ibn al-Walid',
      descAr:
          'في شهر صفر أقبل سيف الله المسلول خالد بن الوليد رضي الله عنه إلى المدينة معلنًا إسلامه ففرح به النبي ﷺ.',
      descEn:
          'In Safar, Khalid ibn al-Walid (RA) arrived in Madinah and embraced Islam, bringing great joy to the Prophet ﷺ.',
    ),
    HijriEventModel(
      id: 'ev_3',
      hijriDay: 12,
      hijriMonth: 3,
      hijriYearLabelAr: 'عام الفيل',
      hijriYearLabelEn: 'Year of the Elephant',
      titleAr: 'مولد النبي محمد ﷺ والهجرة النبوية',
      titleEn: 'Birth of Prophet Muhammad ﷺ & Arrival in Madinah',
      descAr:
          'شهد شهر ربيع الأول أعظم حدثين في تاريخ الأمة: مولد خاتم الأنبياء ﷺ ووصوله مهاجرًا إلى المدينة المنورة لبناء أول مجتمع إسلامي.',
      descEn:
          'Rabi al-Awwal witnessed the birth of Prophet Muhammad ﷺ and his historic Hijrah arrival in Madinah.',
    ),
    HijriEventModel(
      id: 'ev_4',
      hijriDay: 15,
      hijriMonth: 4,
      hijriYearLabelAr: '4 هـ',
      hijriYearLabelEn: '4 AH',
      titleAr: 'توطيد دعائم المجتمع المدني',
      titleEn: 'Strengthening of the Madinah Community',
      descAr:
          'شهد ربيع الثاني جهودًا عظيمة في بناء التكافل والتآخي وحماية المدينة المنورة ونشر قيم الرحمة والعدل.',
      descEn:
          'Rabi al-Thani marked key milestones in building solidarity, brotherhood, and justice in Madinah.',
    ),
    HijriEventModel(
      id: 'ev_5',
      hijriDay: 8,
      hijriMonth: 5,
      hijriYearLabelAr: '8 هـ',
      hijriYearLabelEn: '8 AH',
      titleAr: 'غزوة مؤتة وثبات الصحابة',
      titleEn: 'Battle of Mutah & Steadfastness',
      descAr:
          'ضرب فيها الصحابة أروع أمثلة الشجاعة والثبات، وفيها لقّب النبي ﷺ خالد بن الوليد بسيف الله المسلول.',
      descEn:
          'A shining example of courage and perseverance, where Khalid ibn al-Walid earned the title Sword of Allah.',
    ),
    HijriEventModel(
      id: 'ev_6',
      hijriDay: 22,
      hijriMonth: 6,
      hijriYearLabelAr: '13 هـ',
      hijriYearLabelEn: '13 AH',
      titleAr: 'وفاة أبي بكر الصديق رضي الله عنه',
      titleEn: 'Passing of Abu Bakr al-Siddiq (RA)',
      descAr:
          'توفي أول الخلفاء الراشدين بعد خلافة حافلة بالثبات والعمل الصالح، وشملت خلافته أول جمع للقرآن الكريم في مصحف واحد على يد زيد بن ثابت.',
      descEn:
          'The first Caliph passed away after a steadfast leadership that included the first compilation of the Quran into a single book.',
    ),
    HijriEventModel(
      id: 'ev_7',
      hijriDay: 27,
      hijriMonth: 7,
      hijriYearLabelAr: 'قبل الهجرة',
      hijriYearLabelEn: 'Pre-Hijrah',
      titleAr: 'معجزة الإسراء والمعراج وفرض الصلاة',
      titleEn: 'Al-Isra wal-Miraj & Gift of Prayer',
      descAr:
          'رحلة التكريم والتسرية عن قلب النبي ﷺ بعد عام الحزن، وفيها فُرضت الصلوات الخمس لتكون راحة وطمأنينة لكل مؤمن.',
      descEn:
          'A miraculous night of comfort for the Prophet ﷺ after the Year of Sorrow, when the five daily prayers were gifted to believers.',
    ),
    HijriEventModel(
      id: 'ev_8',
      hijriDay: 15,
      hijriMonth: 8,
      hijriYearLabelAr: '2 هـ',
      hijriYearLabelEn: '2 AH',
      titleAr: 'تحويل القبلة إلى الكعبة المشرفة',
      titleEn: 'Change of the Qiblah to the Kaaba',
      descAr:
          'استجاب الله لرغبة نبيه ﷺ فحوّل القبلة من المسجد الأقصى إلى المسجد الحرام بمكة المكرمة.',
      descEn:
          'Allah fulfilled the Prophet’s ﷺ wish by directing the Qiblah toward the Sacred Kaaba in Makkah.',
    ),
    HijriEventModel(
      id: 'ev_9',
      hijriDay: 17,
      hijriMonth: 9,
      hijriYearLabelAr: '2 هـ',
      hijriYearLabelEn: '2 AH',
      titleAr: 'غزوة بدر الكبرى ونزول القرآن في رمضان',
      titleEn: 'Battle of Badr & Revelation of the Quran',
      descAr:
          'شهر رمضان المبارك الذي أُنزل فيه القرآن هدىً للناس، وشهد يوم الفرقان في غزوة بدر الكبرى.',
      descEn:
          'The blessed month in which the Quran was revealed, and the decisive victory at Badr took place.',
    ),
    HijriEventModel(
      id: 'ev_10',
      hijriDay: 1,
      hijriMonth: 10,
      hijriYearLabelAr: '2 هـ',
      hijriYearLabelEn: '2 AH',
      titleAr: 'أول عيد فطر في الإسلام وصيام الست من شوال',
      titleEn: 'First Eid al-Fitr & Six Days of Shawwal',
      descAr:
          'يوم فرحة الصائمين بإتمام رمضان، وفيه سُنّ صيام ستة أيام من شوال لتكون كصيام الدهر كله.',
      descEn:
          'The joyful celebration of Eid al-Fitr and the Sunnah of fasting six days in Shawwal.',
    ),
    HijriEventModel(
      id: 'ev_11',
      hijriDay: 1,
      hijriMonth: 11,
      hijriYearLabelAr: '6 هـ',
      hijriYearLabelEn: '6 AH',
      titleAr: 'صلح الحديبية والفتح المبين',
      titleEn: 'Treaty of Hudaybiyyah',
      descAr:
          'الصلح الذي سماه الله فتحًا مبينًا، وعلّم المسلمين قيمة الحكمة والصبر وحسن التخطيط.',
      descEn:
          'Called a clear victory in the Quran, teaching believers patience, wisdom, and foresight.',
    ),
    HijriEventModel(
      id: 'ev_12',
      hijriDay: 9,
      hijriMonth: 12,
      hijriYearLabelAr: '10 هـ',
      hijriYearLabelEn: '10 AH',
      titleAr: 'يوم عرفة وحجة الوداع',
      titleEn: 'Day of Arafah & Farewell Pilgrimage',
      descAr:
          'أعظم أيام الدعاء والمغفرة، وفيه ألقى النبي ﷺ خطبة الوداع الخالدة مؤكدًا على الرحمة والكرامة الإنسانية.',
      descEn:
          'The greatest day of supplication and forgiveness, when the Prophet ﷺ delivered the timeless Farewell Sermon.',
    ),
  ];

  static const List<({String ar, String en, int repeat})> popupDhikrPool = [
    (
      ar: 'اللَّهُمَّ صَلِّ وَسَلِّمْ وَبَارِكْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
      en: 'O Allah, send peace and blessings upon Prophet Muhammad ﷺ',
      repeat: 10,
    ),
    (
      ar: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
      en: 'Glory be to Allah and praise Him; Glory be to Allah the Supreme',
      repeat: 3,
    ),
    (
      ar: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ',
      en: 'I seek forgiveness from Allah the Almighty and repent to Him',
      repeat: 10,
    ),
    (
      ar: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَلِيِّ الْعَظِيمِ',
      en: 'There is no power nor strength except through Allah',
      repeat: 3,
    ),
    (
      ar: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي وَسَمْعِي وَبَصَرِي',
      en: 'O Allah, grant health to my body, hearing, and sight',
      repeat: 3,
    ),
  ];

  static const List<({String ar, String en})> tasbihPhrases = [
    (ar: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', en: 'Astaghfirullah wa atubu ilayh'),
    (ar: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', en: 'SubhanAllahi wa bihamdihi'),
    (ar: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ', en: 'Alhamdulillahi Rabbil Alamin'),
    (ar: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ', en: 'La ilaha illAllah'),
    (ar: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', en: 'Allahumma salli ala Muhammad ﷺ'),
    (ar: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ', en: 'La hawla wa la quwwata illa billah'),
  ];

  static const List<({String ar, String en})> dailyBenefits = [
    (
      ar: 'الابتلاء للمؤمن ليس غضبًا، بل رفعة للدرجات وتكفير للذنوب ومضاعفة للأجر مع الصبر والرضا.',
      en: 'Trials for a believer are a means of elevation, purification, and multiplied reward with patience.',
    ),
    (
      ar: 'قليلٌ دائمٌ من الذكر والاستغفار يملأ القلب سكينة ويُهوّن تعب الأيام.',
      en: 'Small, consistent remembrance of Allah fills the heart with serenity and eases hard days.',
    ),
    (
      ar: 'الدعاء يفتح أبواب الطمأنينة؛ تحدّثي مع الله بكل ما في قلبك في أي وقت.',
      en: 'Dua opens doors of tranquility—speak to Allah freely with whatever is in your heart.',
    ),
  ];
}
