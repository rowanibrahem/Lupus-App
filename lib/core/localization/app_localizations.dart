import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('ar'),
    Locale('en'),
  ];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('ar'));
  }

  bool get isArabic => locale.languageCode == 'ar';
  String get localeCode => locale.languageCode;

  String tr(String ar, String en) => isArabic ? ar : en;

  // Locale-aware intl date & time formatting
  String formatDate(DateTime date) =>
      DateFormat('yyyy/MM/dd', localeCode).format(date);

  String formatShortDate(DateTime date) =>
      DateFormat('dd/MM', localeCode).format(date);

  String formatMonthYear(DateTime date) =>
      DateFormat('MMMM yyyy', localeCode).format(date);

  String formatTime(TimeOfDay time) {
    final dt = DateTime(2026, 1, 1, time.hour, time.minute);
    return DateFormat('h:mm a', localeCode).format(dt);
  }

  String weekdayShortLabel(int weekday) {
    if (isArabic) {
      const map = {
        DateTime.saturday: 'س',
        DateTime.sunday: 'ح',
        DateTime.monday: 'ن',
        DateTime.tuesday: 'ث',
        DateTime.wednesday: 'ر',
        DateTime.thursday: 'خ',
        DateTime.friday: 'ج',
      };
      return map[weekday] ?? '';
    }
    const map = {
      DateTime.saturday: 'Sa',
      DateTime.sunday: 'Su',
      DateTime.monday: 'Mo',
      DateTime.tuesday: 'Tu',
      DateTime.wednesday: 'We',
      DateTime.thursday: 'Th',
      DateTime.friday: 'Fr',
    };
    return map[weekday] ?? '';
  }

  List<String> get saturdayToFridayHeaders => isArabic
      ? const ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج']
      : const ['Sa', 'Su', 'Mo', 'Tu', 'We', 'Th', 'Fr'];

  // Settings
  String get settingsTitle => tr('الإعدادات', 'Settings');
  String get settingsTempSubtitle => tr(
        'إعدادات المظهر واللغة (صفحة مؤقتة)',
        'Appearance & Language settings (Temporary)',
      );
  String get appearanceSection => tr('المظهر', 'Appearance');
  String get darkMode => tr('الوضع الليلي', 'Dark Mode');
  String get darkModeSubtitle => tr(
        'التبديل بين الوضع النهاري والليلي',
        'Switch between Light and Dark themes',
      );
  String get languageSection => tr('اللغة', 'Language');
  String get appLanguage => tr('لغة التطبيق', 'App Language');
  String get currentLanguageLabel => isArabic ? 'العربية' : 'English';
  String get languageSwitchSubtitle => tr(
        'التبديل بين العربية والإنجليزية',
        'Switch between Arabic and English',
      );

  // Medications Main
  String get myMedications => tr('أدويتي', 'My Medications');
  String get reminders => tr('التنبيهات', 'Reminders');
  String get todayRemindersTitle =>
      tr('تنبيهات جرعات اليوم', "Today's Dose Reminders");
  String get noRemindersEmpty => tr(
        'لا توجد تنبيهات حالياً، أضيفي أدويتك للبدء',
        'No reminders yet. Add your medications to get started.',
      );
  String get allDosesTakenToday => tr(
        'رائع! تم أخذ جميع جرعات اليوم 💜',
        "Awesome! All of today's doses are taken 💜",
      );
  String get markTakenShort => tr('أخذتها', 'Taken');
  String get listEmptyTitle => tr('القائمة فارغة،', 'The list is empty,');
  String get listEmptySubtitle => tr(
        'يمكنك البدء بإضافة جرعاتك',
        'You can start by adding your doses',
      );
  String get add => tr('إضافة', 'Add');
  String get saveChanges => tr('حفظ التعديلات', 'Save Changes');
  String get greetingMaryam => tr('مرحبًا مريم 👋', 'Hello Maryam 👋');
  String get myTreatmentJourney =>
      tr('رحلتي مع العلاج', 'My Treatment Journey');
  String get thisWeek => tr('هذا الأسبوع', 'This Week');
  String get thisMonth => tr('هذا الشهر', 'This Month');
  String get today => tr('اليوم', 'Today');
  String get yesterday => tr('أمس', 'Yesterday');
  String get tomorrow => tr('غدًا', 'Tomorrow');
  String get noDosesForDay => tr(
        'لا توجد جرعات مجدولة في هذا اليوم',
        'No doses scheduled for this day',
      );
  String get pickAnotherDayOrAdd => tr(
        'يمكنك اختيار يوم آخر أو إضافة دواء جديد',
        'Pick another day or add a new medication',
      );
  String get otherMedications => tr(
        'أدوية أخرى في خطتك العلاجية',
        'Other medications in your plan',
      );
  String get courseCompleted => tr('اكتمل الكورس', 'Completed');
  String get notScheduledToday => tr('غير مجدول اليوم', 'Not scheduled today');
  String get ongoing => tr('مستمر', 'Ongoing');

  // Add / Edit Medication
  String get addDosesTitle => tr('أضف جرعاتك', 'Add Your Doses');
  String get editMedicationTitle => tr('تعديل الدواء', 'Edit Medication');
  String get medicationName => tr('اسم الدواء', 'Medication Name');
  String get enterMedicationName =>
      tr('أدخل اسم دوائك', 'Enter medication name');
  String get scientificNameOptional =>
      tr('الاسم العلمي (اختياري)', 'Scientific Name (Optional)');
  String get doseChangesQuestion => tr(
        'هل تتغير الجرعة خلال مدة العلاج؟',
        'Does the dose change during treatment?',
      );
  String get doseChangesHint => tr(
        'مثال: شهر حبايتين ثم شهرين حباية واحدة',
        'e.g. 2 pills for 1 month, then 1 pill for 2 months',
      );
  String get addNewPhase =>
      tr('إضافة مرحلة جرعة جديدة', 'Add new dose phase');
  String get smartRemindersTitle =>
      tr('إعدادات التذكير الذكي', 'Smart Reminder Settings');
  String get remindBefore => tr('التذكير قبل الموعد بـ', 'Remind before dose');
  String get repeatWhenOverdue => tr(
        'تكرار التنبيه عند التأخر حتى تأكيد الأخذ',
        'Repeat alerts when overdue until confirmed',
      );
  String get notesOptional =>
      tr('ملاحظات إضافية (اختياري)', 'Additional Notes (Optional)');
  String get notesHint => tr(
        'تعليمات الطبيب أو ملاحظات خاصة بالدواء...',
        "Doctor's instructions or special notes...",
      );
  String get dosage => tr('الجرعة', 'Dosage');
  String get dosageHint => tr('... ملغ', '... mg');
  String get quantity => tr('الكمية', 'Quantity');
  String get frequencyLabel => tr('معدل الاستخدام', 'Frequency');
  String get timeLabel => tr('الوقت', 'Time');
  String get addAnotherTime => tr('+ وقت آخر', '+ Add time');
  String get mealTimingLabel => tr('موعد الجرعة', 'Meal Timing');
  String get treatmentDuration => tr('مدة العلاج', 'Treatment Duration');
  String get phaseDuration => tr('مدة هذه المرحلة', 'Phase Duration');
  String get from => tr('من', 'From');
  String get to => tr('إلى', 'To');
  String get oneMonth => tr('شهر', '1 Month');
  String get twoMonths => tr('شهرين', '2 Months');
  String get threeMonths => tr('3 شهور', '3 Months');

  // Medication Details
  String get medicationDetailsTitle =>
      tr('تفاصيل الدواء', 'Medication Details');
  String get deleteMedication => tr('حذف الدواء', 'Delete Medication');
  String get cancel => tr('إلغاء', 'Cancel');
  String get delete => tr('حذف', 'Delete');
  String get edit => tr('تعديل', 'Edit');
  String get activeNow => tr('نشط حاليًا', 'Active');
  String get startDate => tr('تاريخ البداية', 'Start Date');
  String get endDate => tr('تاريخ النهاية', 'End Date');
  String get treatmentProgress =>
      tr('التقدم في مدة العلاج', 'Treatment Progress');
  String get taken => tr('تم أخذها', 'Taken');
  String get missed => tr('لم تُؤخذ', 'Missed');
  String get adherenceRate => tr('نسبة الالتزام', 'Adherence');
  String get taperingPhases => tr('مراحل تدرج الجرعة', 'Dosage Phases');
  String get currentPhase => tr('الحالية', 'Current');
  String get monthlyAdherenceLog =>
      tr('سجل الالتزام الشهري', 'Monthly Adherence Log');
  String get legendTaken => tr('تم الأخذ', 'Taken');
  String get legendMissed => tr('لم يتم الأخذ', 'Missed');
  String get legendOverdue => tr('متأخرة / جزئي', 'Overdue / Partial');
  String get legendUpcoming => tr('موعد قادم', 'Upcoming');
  String get notes => tr('ملاحظات', 'Notes');
  String get undo => tr('تراجع', 'Undo');
  String get markTaken => tr('تم الأخذ', 'Mark Taken');
  String get thankYouContinuing => tr('شكرًا، مستمرة 💜', 'Thank you, keep going 💜');

  // Additional Medications strings & dynamic helpers
  String phaseLabel(int number) =>
      isArabic ? 'المرحلة $number' : 'Phase $number';

  String get doseMissedBadge =>
      tr('لم يتم أخذ الجرعة', 'Dose not taken');

  String get doseOverdueBadge =>
      tr('متأخرة • جاري التذكير', 'Overdue • Reminding');

  String doseRecordedBanner(String medName, String summary) => isArabic
      ? 'تم تسجيل جرعة $medName ($summary)'
      : 'Recorded dose of $medName ($summary)';

  String doseUnmarkedSnack(String medName) => isArabic
      ? 'تم إلغاء تأكيد جرعة $medName'
      : 'Unmarked dose for $medName';

  String overdueBannerText(int count) {
    if (isArabic) {
      return count == 1
          ? 'لديك جرعة متأخرة اليوم لم يتم تأكيدها بعد. سنستمر بتذكيرك حتى تأخذيها.'
          : 'لديك $count جرعات متأخرة اليوم لم يتم تأكيدها بعد. سنستمر بتذكيرك حتى تأخذيها.';
    }
    return count == 1
        ? 'You have 1 overdue dose today. We will keep reminding you until confirmed.'
        : 'You have $count overdue doses today. We will keep reminding you until confirmed.';
  }

  String deleteConfirmMessage(String medName) => isArabic
      ? 'هل أنتِ متأكدة من حذف "$medName" وإلغاء جميع تنبيهاته؟'
      : 'Are you sure you want to delete "$medName" and cancel all its reminders?';

  String get medicationNotFound =>
      tr('لم يتم العثور على هذا الدواء', 'Medication not found');

  String get endDateAfterStartError => tr(
        'تاريخ النهاية يجب أن يكون بعد تاريخ البداية',
        'End date must be after start date',
      );

  String get medicationAddedSuccess => tr(
        'تمت إضافة الدواء وجدولة التنبيهات اليومية بنجاح',
        'Medication added and daily reminders scheduled',
      );

  String get medicationUpdatedSuccess => tr(
        'تم تحديث تفاصيل الدواء والتنبيهات بنجاح',
        'Medication details and reminders updated',
      );

  String minutesLabel(int m) => isArabic ? '$m دقيقة' : '$m min';
  String everyMinutesLabel(int m) => isArabic ? 'كل $m د' : 'Every ${m}m';

  String get requiredField => tr('مطلوب', 'Required');
  String get validNumber => tr('رقم صحيح', 'Valid number');

  String get scientificNameHint =>
      tr('مثال: Hydroxychloroquine', 'e.g. Hydroxychloroquine');

  String reminderSummary(int beforeMins, int repeatMins) => isArabic
      ? 'تذكير قبل الموعد بـ $beforeMins دقيقة • وتكرار كل $repeatMins دقيقة عند التأخر حتى تأكيد الأخذ'
      : 'Reminder $beforeMins min before • repeats every $repeatMins min if overdue until confirmed';

  String daysProgress(int elapsed, int total) =>
      isArabic ? '$elapsed / $total يوم' : '$elapsed / $total days';

  String dayDoseStatusHeader(DateTime day) => isArabic
      ? 'حالة الجرعة ليوم ${formatDate(day)}'
      : 'Dose status for ${formatDate(day)}';

  String get noDoseForMedOnDay => tr(
        'لا توجد جرعة مجدولة لهذا الدواء في هذا اليوم.',
        'No dose scheduled for this medication on this day.',
      );

  String doseTakenAt(String timeStr) => isArabic
      ? 'تم أخذ الجرعة بنجاح الساعة $timeStr'
      : 'Dose taken at $timeStr';

  String get doseMissedOnDay => tr(
        'جرعة الدواء في هذا اليوم لم يتم أخذها',
        'Medication dose was not taken on this day',
      );

  String doseOverdueAt(String timeStr) => isArabic
      ? 'تأخرت الجرعة عن موعدها ($timeStr) • جاري التذكير'
      : 'Overdue ($timeStr) • Reminding';

  String doseUpcomingAt(String timeStr) => isArabic
      ? 'موعد قادم الساعة $timeStr'
      : 'Upcoming at $timeStr';

  String translateMealTiming(String mealAr) {
    if (isArabic) return mealAr;
    const map = {
      'قبل الفطار': 'Before breakfast',
      'بعد الفطار': 'After breakfast',
      'قبل الغداء': 'Before lunch',
      'بعد الغداء': 'After lunch',
      'قبل العشاء': 'Before dinner',
      'بعد العشاء': 'After dinner',
      'قبل النوم': 'Before sleep',
      'في أي وقت': 'Anytime',
    };
    return map[mealAr] ?? mealAr;
  }

  String translateUnit(String unitAr) {
    if (isArabic) return unitAr;
    const map = {
      'قرص': 'Pill',
      'كبسولة': 'Capsule',
      'مل': 'ml',
      'حقنة': 'Injection',
    };
    return map[unitAr] ?? unitAr;
  }

  String translateFrequency(String freqAr) {
    if (isArabic) return freqAr;
    const map = {
      'يوميًا': 'Daily',
      'يوم بعد يوم': 'Every other day',
      'أسبوعيًا': 'Weekly',
      'عند اللزوم': 'As needed',
    };
    return map[freqAr] ?? freqAr;
  }

  String formatQuantity(double count, String unitAr) {
    if (isArabic) {
      if (count == 0.5) return 'نصف $unitAr';
      if (count == 1) return '$unitAr واحد';
      if (count == 2) {
        if (unitAr == 'قرص') return 'قرصان';
        if (unitAr == 'كبسولة') return 'كبسولتان';
        if (unitAr == 'حقنة') return 'حقنتان';
        return '2 $unitAr';
      }
      final formatted = count == count.roundToDouble()
          ? count.toInt().toString()
          : count.toStringAsFixed(1);
      if (unitAr == 'قرص' && count >= 3 && count <= 10) {
        return '$formatted أقراص';
      }
      if (unitAr == 'كبسولة' && count >= 3 && count <= 10) {
        return '$formatted كبسولات';
      }
      return '$formatted $unitAr';
    }
    final unitEn = translateUnit(unitAr);
    final formatted = count == count.roundToDouble()
        ? count.toInt().toString()
        : count.toStringAsFixed(1);
    final plural = count != 1 && unitEn != 'ml' ? '${unitEn}s' : unitEn;
    return '$formatted $plural';
  }

  String formatPhaseSummary(double count, String unitAr, String dosage) {
    final qty = formatQuantity(count, unitAr);
    if (dosage.trim().isEmpty) return qty;
    final sep = isArabic ? ' ، ' : ', ';
    return '$qty$sep${dosage.trim()}';
  }

  // ── Medical Tests ──────────────────────────────────────────────────────────
  String get medicalTestsTitle => tr('تحاليل', 'Medical Tests');
  String get oldTestTitle => tr('تحليل قديم', 'Previous Test');
  String get addTestTitle => tr('أضف تحليلك', 'Add Test');
  String get testDetailsTitle => tr('تفاصيل التحليل', 'Test Details');

  String get testRemindersTitle =>
      tr('تنبيهات مواعيد التحاليل', 'Test Appointment Reminders');
  String get noTestReminders => tr(
        'لا توجد تنبيهات لمواعيد تحاليل قادمة حالياً',
        'No upcoming test reminders right now',
      );
  String get testsEmptyTitle => tr('القائمة فارغة.', 'The list is empty.');
  String get testsEmptySubtitle => tr(
        'يمكنك البدء بإضافة تحاليلك',
        'You can start by adding your medical tests',
      );
  String get filterAll => tr('الكل', 'All');
  String get filterScheduled => tr('تحاليل قادمة', 'Upcoming');
  String get filterOld => tr('تحاليل سابقة', 'Previous');
  String get noTestsInFilter => tr(
        'لا توجد تحاليل في هذا القسم حالياً',
        'No tests in this category yet',
      );

  String get addOldTest => tr('إضافة تحليل قديم', 'Add Previous Test');
  String get addNewTest => tr('إضافة تحليل جديد', 'Add New Test');

  String get deleteTestTitle => tr('حذف التحليل', 'Delete Test');
  String deleteTestConfirm(String testName) => isArabic
      ? 'هل أنت متأكد من حذف "$testName"؟'
      : 'Are you sure you want to delete "$testName"?';

  String get treatingDoctor => tr('الطبيب المعالج', 'Treating Doctor');
  String get enterTreatingDoctor =>
      tr('ادخل اسم الطبيب المعالج', 'Enter treating doctor name');
  String get yourTestName => tr('اسم تحليلك', 'Test Name');
  String get enterTestName => tr('ادخل اسم تحليلك', 'Enter test name');
  String get testDate => tr('تاريخ التحليل', 'Test Date');
  String get datePlaceholder => tr('يوم / شهر / سنة', 'DD / MM / YYYY');
  String get testFiles => tr('ملفات التحليل', 'Test Files');
  String get tapToUploadFiles =>
      tr('اضغط هنا لرفع الملفات', 'Tap here to upload files');
  String get uploadFilesHint => tr(
        'يدعم صيغ JPG, PNG, أو PDF (بحد أقصى 5 ميجابايت، يمكن اختيار ملفات متعددة)',
        'Supports JPG, PNG, or PDF (max 5 MB, multiple files allowed)',
      );
  String get testNotes => tr('ملاحظات التحليل', 'Test Notes');
  String get testNotesHint => tr(
        'أضف أي ملاحظات إضافية هنا...',
        'Add any additional notes here...',
      );
  String get oldTestSavedSuccess => tr(
        'تم حفظ التحليل القديم بنجاح',
        'Previous test saved successfully',
      );

  String get chooseUploadMethod =>
      tr('اختر طريقة رفع الملفات', 'Choose upload method');
  String get pickPdfOrImages =>
      tr('اختيار ملف (PDF أو صور)', 'Choose file (PDF or images)');
  String get fromDeviceFiles =>
      tr('من مدير الملفات على جهازك', 'From your device file manager');
  String get pickFromGallery =>
      tr('اختيار صورة من المعرض', 'Choose image from gallery');
  String get canPickMultipleImages =>
      tr('يمكنك اختيار أكثر من صورة', 'You can select multiple images');
  String get takePhotoCamera =>
      tr('التقاط صورة بالكاميرا', 'Take photo with camera');
  String get captureTestPaper =>
      tr('تصوير ورقة التحليل مباشرة', 'Capture the lab report directly');
  String get removeFile => tr('إزالة الملف', 'Remove file');

  String get locationOptional =>
      tr('المكان (اختياري)', 'Location (Optional)');
  String get labNameHint => tr('اسم المعمل', 'Lab name');
  String get appointmentReminder =>
      tr('تنبيه بالموعد', 'Appointment Reminder');
  String get scheduledTestAddedNoReminder => tr(
        'تمت إضافة موعد التحليل بنجاح',
        'Test appointment added successfully',
      );
  String scheduledTestAddedWithReminder(String reminder) => isArabic
      ? 'تمت إضافة الموعد وجدولة الإشعار ($reminder)'
      : 'Appointment added and reminder scheduled ($reminder)';
  String get scheduledTestAddedPastTime => tr(
        'تمت إضافة الموعد (لم يتم جدولة إشعار لأن وقت التنبيه قد مضى)',
        'Appointment added (reminder time has already passed)',
      );

  String get doneUploadResult => tr('تم • ارفع النتيجة', 'Done • Upload');
  String get markTestDone => tr('تم عمل التحليل', 'Mark as Done');
  String get rescheduleAppointment => tr('تأجيل الموعد', 'Reschedule');
  String get rescheduleTestTitle =>
      tr('تأجيل موعد التحليل', 'Reschedule Test');
  String get inOneHour => tr('بعد ساعة', 'In 1 hour');
  String get inThreeDays => tr('بعد 3 أيام', 'In 3 days');
  String get inOneWeek => tr('بعد أسبوع', 'In 1 week');
  String get newDate => tr('التاريخ الجديد', 'New Date');
  String get newTime => tr('الوقت الجديد', 'New Time');
  String get newAppointmentReminder =>
      tr('التنبيه بالموعد الجديد', 'New Appointment Reminder');
  String get saveNewAppointmentAndRemind => tr(
        'حفظ الموعد الجديد وتفعيل التنبيه',
        'Save New Date & Set Reminder',
      );
  String rescheduledSuccess(String date, String time, bool reminderSet) {
    if (isArabic) {
      return reminderSet
          ? 'تم تأجيل الموعد وتفعيل التذكير الجديد ($date - $time)'
          : 'تم تأجيل الموعد إلى $date - $time';
    }
    return reminderSet
        ? 'Rescheduled and reminder updated ($date - $time)'
        : 'Rescheduled to $date - $time';
  }

  String get testMarkedCompletedSnack => tr(
        'تم تأكيد إتمام التحليل! يمكنك الآن رفع ملف النتيجة بالأسفل.',
        'Test marked as done! You can now upload the result file below.',
      );

  String get testNotFound =>
      tr('لم يتم العثور على هذا التحليل', 'Test not found');
  String get testInfoSection => tr('بيانات التحليل', 'Test Information');
  String get dateLabel => tr('التاريخ', 'Date');
  String get doctorLabel => tr('الطبيب المعالج', 'Doctor');
  String get locationLabel => tr('المكان', 'Location');
  String get recurrenceLabel => tr('التكرار', 'Recurrence');
  String get reminderLabel => tr('التنبيه', 'Reminder');
  String get testFilesAndResults =>
      tr('ملفات ونتائج التحليل', 'Test Files & Results');
  String filesCount(int count) => isArabic
      ? '$count ملف'
      : '$count ${count == 1 ? 'file' : 'files'}';
  String get addNote => tr('إضافة ملاحظة', 'Add Note');
  String get noNotesYet =>
      tr('لا توجد ملاحظات مضافة حتى الآن.', 'No notes added yet.');
  String get notesDialogHint => tr(
        'أضف ملاحظاتك أو قراءة الطبيب هنا...',
        "Add your notes or doctor's remarks here...",
      );
  String get save => tr('حفظ', 'Save');
  String get resultsUploadedSuccess => tr(
        'تم رفع ملفات النتيجة بنجاح',
        'Result files uploaded successfully',
      );
  String get tapToPreview => tr('اضغط للمعاينة', 'Tap to preview');
  String get openPdf => tr('فتح PDF', 'Open PDF');
  String get viewImage => tr('عرض الصورة', 'View Image');
  String get download => tr('تنزيل', 'Download');
  String get deleteFile => tr('حذف الملف', 'Delete file');
  String get downloadImage => tr('تنزيل الصورة', 'Download image');

  String get dueBannerText => tr(
        'حان موعد هذا التحليل! هل قمت بعمله أم ترغب في تأجيله لموعد آخر؟',
        'This test is due! Did you complete it or would you like to reschedule?',
      );
  String get upcomingBannerText => tr(
        'موعد التحليل قادم، يمكنك تأكيد إتمامه أو تأجيل موعده في أي وقت.',
        'This test is upcoming. You can mark it done or reschedule anytime.',
      );
  String get completedBannerText => tr(
        'تم عمل التحليل بنجاح! يمكنك الآن رفع ملف النتيجة (PDF أو صورة) من القسم بالأسفل.',
        'Test completed! You can now upload the result file (PDF or image) below.',
      );

  String doctorPrefix(String name) => isArabic ? 'د. $name' : 'Dr. $name';

  String? requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return tr('هذا الحقل مطلوب', 'This field is required');
    }
    return null;
  }

  String translateRecurrence(String valueAr) {
    if (isArabic) return valueAr;
    const map = {
      'مرة واحدة': 'Once',
      'أسبوعياً': 'Weekly',
      'شهرياً': 'Monthly',
      'كل 3 شهور': 'Every 3 months',
      'سنوياً': 'Yearly',
    };
    return map[valueAr] ?? valueAr;
  }

  String translateTestReminder(String valueAr) {
    if (isArabic) return valueAr;
    const map = {
      'قبل الموعد بيوم': '1 day before',
      'قبل الموعد بساعة': '1 hour before',
      'قبل الموعد بـ 30 دقيقة': '30 min before',
      'قبل الموعد بـ 15 دقيقة': '15 min before',
      'في نفس الموعد': 'At appointment time',
      'بدون تنبيه': 'No reminder',
    };
    return map[valueAr] ?? valueAr;
  }

  String medicalTestStatus({
    required bool isOldTest,
    required bool hasResults,
    required bool isCompleted,
    required bool isDueOrPast,
    required int fileCount,
  }) {
    if (isOldTest) {
      if (hasResults) {
        return isArabic
            ? 'تحليل سابق • $fileCount ملف'
            : 'Previous • ${filesCount(fileCount)}';
      }
      return tr('تحليل سابق', 'Previous Test');
    }
    if (hasResults) {
      return tr('تم التحليل ورفع النتيجة', 'Completed • Result Uploaded');
    }
    if (isCompleted) {
      return tr('تم عمل التحليل • ارفع النتيجة', 'Done • Upload Result');
    }
    if (isDueOrPast) {
      return tr('حان الموعد', 'Due Now');
    }
    return tr('موعد قادم', 'Upcoming');
  }

  // ── Home & All Services ────────────────────────────────────────────────────
  String get homeHopeYouAreWell =>
      tr('نتمنى يومك يكون بخير', 'We hope your day is going well');
  String get hadithIntro =>
      tr('قال رسول الله ﷺ:', 'Prophet Muhammad ﷺ said:');
  String get hadithBody => tr(
        '"ما يصيب المسلم من نصب ولا وصب، ولا همّ ولا حزن، ولا أذى ولا غمّ، حتى الشوكة يُشاكها، إلا كفّر الله بها من خطاياه"',
        '"No fatigue, nor disease, nor sorrow, nor sadness, nor hurt, nor distress befalls a believer, even the prick of a thorn, except that Allah expiates some of their sins for it."',
      );
  String get hadithSource => tr('[متفق عليه]', '[Agreed Upon]');

  String get servicesTitle => tr('الخدمات', 'Services');
  String get allServicesSubtitle => tr(
        'كل ما تحتاجينه لمتابعة صحتك ودعمك في مكان واحد',
        'Everything you need to track your health & support in one place',
      );
  String get searchServicesHint =>
      tr('ابحثي عن خدمة...', 'Search for a service...');
  String get noServicesFound => tr(
        'لا توجد خدمات مطابقة لبحثك',
        'No services match your search',
      );
  String get viewAll => tr('عرض الكل', 'View All');
  String get soonBadge => tr('قريبًا', 'Soon');
  String serviceComingSoonSnack(String serviceName) => isArabic
      ? 'خدمة "$serviceName" قيد التطوير وستتوفر قريبًا 💜'
      : '"$serviceName" is coming soon 💜';

  // Service Categories
  String get categoryAll => tr('الكل', 'All');
  String get categoryHealth => tr('صحتي', 'Health');
  String get categorySupport => tr('الدعم والمجتمع', 'Support');
  String get categoryWellness => tr('الوعي والراحة', 'Wellness');

  // Service Titles & Subtitles
  String get serviceTests => tr('تحاليلي', 'My Tests');
  String get serviceTestsSub =>
      tr('تنظيم وحفظ مواعيد ونتائج التحاليل', 'Manage lab appointments & results');

  String get serviceMentalSupport => tr('الدعم النفسي', 'Mental Support');
  String get serviceMentalSupportSub =>
      tr('جلسات وقصص ملهمة ومناقشات دافئة', 'Sessions, stories & warm discussions');

  String get serviceMedicine => tr('أدويتي', 'My Medications');
  String get serviceMedicineSub =>
      tr('متابعة الجرعات والتنبيهات اليومية', 'Track doses & daily reminders');

  String get serviceFriends => tr('صحبة', 'Companions');
  String get serviceFriendsSub =>
      tr('تواصلي مع أصدقاء يشاركونك الرحلة', 'Connect with friends on the journey');

  String get serviceCommunities => tr('الجمعيات', 'Communities');
  String get serviceCommunitiesSub =>
      tr('جمعيات خيرية وأنشطة دعم مجتمعي', 'Charities & community support');

  String get serviceSymptoms => tr('تسجيل الأعراض', 'Symptom Tracker');
  String get serviceSymptomsSub =>
      tr('سجّلي أعراضك اليومية لمتابعة حالتك', 'Log daily symptoms & flare-ups');

  String get serviceDiary => tr('مذكراتي', 'My Journal');
  String get serviceDiarySub =>
      tr('اكتبي مشاعرك ويومياتك بحرية', 'Write your daily thoughts freely');

  String get serviceDiet => tr('نظام غذائي', 'Nutrition Plan');
  String get serviceDietSub =>
      tr('نصائح ووجبات صحية مناسبة للذئبة', 'Lupus-friendly meals & tips');

  String get serviceAwareness => tr('وعي', 'Awareness');
  String get serviceAwarenessSub =>
      tr('مقالات ومعلومات موثوقة عن الذئبة', 'Trusted articles about lupus');

  String get serviceReligion => tr('ديننا تقوى', 'Faith & Peace');
  String get serviceReligionSub =>
      tr('آيات ومقاطع تبعث السكينة والطمأنينة', 'Verses & reflections for peace');

  String get serviceConsultations => tr('استشارات طبية', 'Consultations');
  String get serviceConsultationsSub =>
      tr('تواصلي مع أطباء متخصصين بسهولة', 'Consult specialist doctors easily');

  // Learn About Lupus section
  String get learnTitle => tr('تعلمي عن الذئبة', 'Learn About Lupus');
  String get learnArticle1 => tr(
        'الصحة هي الأساس الذي يقوم عليه كل جانب من جوانب حياتنا اليومية، ومع تزايد الضغوط يصبح الاعتناء بنفسك أولوية.',
        'Health is the foundation of every aspect of daily life; taking care of yourself and pacing your energy is a priority.',
      );
  String get learnArticle2 => tr(
        'الراحة والنوم الجيد والحماية من الشمس تساعد بشكل كبير في تقليل الإجهاد والحد من نوبات الذئبة.',
        'Quality rest, good sleep, and sun protection play a major role in reducing fatigue and preventing lupus flares.',
      );
  String get learnArticle3 => tr(
        'الالتزام بمواعيد الأدوية والمتابعة الدورية مع طبيبك يمنحك استقرارًا أفضل وجودة حياة أعلى.',
        'Staying consistent with medications and regular checkups leads to better stability and quality of life.',
      );
  String get learnDoctor1 => tr('د. أحمد منصور', 'Dr. Ahmed Mansour');
  String get learnDoctor2 => tr('د. سارة خالد', 'Dr. Sara Khaled');
  String get learnDoctor3 => tr('د. كريم نبيل', 'Dr. Karim Nabil');

  // Daily Message section
  String get dailyMessageTitle =>
      tr('رسالة ليك النهاردة 🌸', 'A Note for You Today 🌸');
  String get allDailyMessagesTitle =>
      tr('رسائل يومية ليك 🌸', 'Daily Notes for You 🌸');
  String get todayMessageBadge => tr('رسالة اليوم', "Today's Note");
  List<String> get dailyQuotes => isArabic
      ? const [
          'جسمك محتاج حبك مش ضغطك 🤍',
          'أنتِ أقوى مما تظنين 💜',
          'كل يوم بتعديه هو إنجاز حقيقي 👏',
          'الراحة مش ضعف… دي قوة وحكمة 🌿',
          'خدي نفس عميق… وكمّلي بخطوة هادية ✨',
          'مش لازم تبقي مثالية… كفاية إنك بتحاولي 💫',
          'حتى في أيام التعب… إنتي لسه بتكمّلي 💪',
          'اسمعي لجسمك، هو دايمًا بيدلك على اللي محتاجاه 🤍',
          'خطوة صغيرة النهاردة أحسن من مفيش 🌸',
          'إنتي مش لوحدك في الرحلة دي، إحنا معاكي دايمًا 💜',
          'من حقك ترتاحي من غير ما تحسي بأي ذنب ☁️',
          'كل لحظة صبر فيها أجر وقوة بتكبر جواكي 🌿',
          'كوني لطيفة مع نفسك زي ما بتكوني مع اللي بتحبيهم 🤍',
          'الأيام الصعبة بتعدي، وبيفضل ثباتك وجمال روحك ✨',
          'اعتزّي بكل تفصيلة صغيرة بتعمليها عشان صحتك 💜',
          'طاقتك غالية… وجّهيها للحاجات اللي بتسعدك وتريحك 🌸',
          'ابتسامتك النهاردة بداية جميلة ليوم أخف وأهدى ☀️',
          'الشفاء رحلة مش سباق، امشي فيها على مهلك 🌿',
          'إنتي تستاهلي الهدوء، والدعم، وكل الحب 🤍',
          'فكّري نفسك دايمًا: أنا قدّها وبإذن الله اللي جاي أحلى 💫',
          'دعوة صغيرة ونفس هادي يغيروا يومك كله 💜',
        ]
      : const [
          'Your body needs your love, not your pressure 🤍',
          'You are stronger than you think 💜',
          'Every single day you get through is a real achievement 👏',
          'Rest is not weakness — it is strength and wisdom 🌿',
          'Take a deep breath… and move forward gently ✨',
          "You don't have to be perfect — trying is more than enough 💫",
          'Even on tired days, you keep showing up 💪',
          'Listen to your body; it always guides you to what you need 🤍',
          'One small step today still counts as progress 🌸',
          'You are never alone on this journey — we are with you 💜',
          'You deserve to rest without feeling an ounce of guilt ☁️',
          'Every moment of patience builds quiet strength within you 🌿',
          'Be as gentle with yourself as you are with the ones you love 🤍',
          'Hard days pass, and your resilience stays shining ✨',
          'Be proud of every small habit you keep for your health 💜',
          'Your energy is precious — save it for what brings you peace 🌸',
          'A gentle smile today is a lovely start to a lighter day ☀️',
          'Healing is a journey, not a race — go at your own pace 🌿',
          'You deserve calm, support, and endless kindness 🤍',
          'Remind yourself: I can handle this, and brighter days are ahead 💫',
          'A quiet prayer and a deep breath can brighten your whole day 💜',
        ];

  // Home Medications & Appointments section
  String get dosesAndAppointmentsTitle =>
      tr('جرعاتي ومواعيدي', 'My Doses & Appointments');
  String get sampleMedName => tr('هيدروكسي كلوروكوين', 'Hydroxychloroquine');
  String get sampleMedSub => tr('Hydroxychloroquine', 'Daily dose');
  String get sampleMedDose => tr('قرص واحد ، 400 ملغ', '1 Pill, 400 mg');
  String get sampleMedTime => tr('9:00 م', '9:00 PM');
  String get sampleTestName => tr('وظائف الكبد (LFTs)', 'Liver Function (LFTs)');
  String get sampleTestSub => tr('موعد تحليل دوري', 'Routine lab checkup');
  String get sampleTestTime => tr('10:00 ص', '10:00 AM');
  String get noNotificationsYet => tr(
        'لا توجد إشعارات جديدة حاليًا',
        'No new notifications right now',
      );

  // Bottom Navigation Bar
  String get navHome => tr('الرئيسية', 'Home');
  String get navSupport => tr('الدعم', 'Support');
  String get navMedications => tr('أدويتي', 'Meds');
  String get navProfile => tr('الإعدادات', 'Settings');

  // ── Psychological Support ──────────────────────────────────────────────────
  String get psychSupportTitle => tr('الدعم النفسي', 'Psychological Support');
  String get tabCommunity => tr('مجتمع', 'Community');
  String get tabStories => tr('قصص', 'Stories');
  String get tabSessions => tr('جلسات', 'Sessions');

  String get therapySessionsTitle => tr('جلسات علاجية', 'Therapy Sessions');
  String get supportiveCommunityTitle => tr('مجتمع داعم', 'Supportive Community');
  String get supportiveCommunityDesc => tr(
        'مكان آمن للتعبير والمشاركة والدعم المتبادل',
        'A safe space to express, share, and support each other',
      );
  String get joinGroupBtn => tr('انضم للجروب', 'Join Group');
  String get groupTherapySessionTitle =>
      tr('جلسة علاجية جماعية', 'Group Therapy Session');
  String get groupTherapySessionDate =>
      tr('الأربعاء، 20 يونيو • مباشر الآن', 'Wed, June 20 • Live Now');
  String get joinNowBtn => tr('انضم الآن', 'Join Now');
  String get liveNowBadge => tr('مباشر الآن', 'Live Now');
  String get videoCallLabel => tr('جلسة فيديو', 'Video Session');
  String get audioCallLabel => tr('جلسة صوتية', 'Voice Session');

  String get yourFriendsTitle => tr('أصدقاؤك', 'Your Friends');
  String get friendsScreenTitle => tr('الأصدقاء', 'Friends');
  String get friendRequestsTab => tr('طلبات صداقة', 'Friend Requests');
  String get searchFriendsHint =>
      tr('ابحثي عن صديقة...', 'Search friends...');
  String get noFriendsYet => tr('لا يوجد أصدقاء بعد', 'No friends yet');
  String get noFriendRequests =>
      tr('لا توجد طلبات صداقة حالياً', 'No pending friend requests');
  String get friendRequestAccepted =>
      tr('تم قبول طلب الصداقة 💜', 'Friend request accepted 💜');
  String get friendRequestDeclined =>
      tr('تم تجاهل طلب الصداقة', 'Friend request declined');
  String get friendRequestSent =>
      tr('تم إرسال طلب الصداقة 💜', 'Friend request sent 💜');
  String get addFriendBtn => tr('إضافة صديق', 'Add Friend');
  String get alreadyFriendsLabel => tr('أصدقاء', 'Friends');
  String get privateMessageBtn => tr('محادثة خاصة', 'Private Chat');
  String get viewProfile => tr('عرض الملف الشخصي', 'View Profile');

  String get postsTitle => tr('منشورات', 'Posts');
  String get discussionsTitle => tr('نقاشات', 'Discussions');
  String get storiesTitle => tr('قصص ملهمة', 'Inspiring Stories');
  String get searchPostsHint =>
      tr('ابحث عن منشور أو كلمة...', 'Search posts or keywords...');
  String get searchDiscussionsHint =>
      tr('ابحث في النقاشات...', 'Search discussions...');
  String get filterLatest => tr('الأحدث', 'Latest');
  String get filterMostLiked => tr('الأكثر تفاعلاً', 'Most Liked');
  String get filterFriendsOnly => tr('الأصدقاء', 'Friends');
  String get noContentFound =>
      tr('لا يوجد محتوى مطابق لبحثك', 'No matching content found');
  String get readMore => tr('اقرأ المزيد', 'Read more');
  String get showLess => tr('عرض أقل', 'Show less');
  String get sharedSuccessSnack =>
      tr('تم نسخ رابط المشاركة 💜', 'Share link copied 💜');

  String get commentsTitle => tr('التعليقات', 'Comments');
  String get reactionsTitle => tr('التفاعلات', 'Reactions');
  String get writeCommentHint =>
      tr('اكتبي تعليقًا داعمًا...', 'Write a supportive comment...');
  String get noCommentsYet =>
      tr('لا توجد تعليقات بعد، كوني أول من يعلّق!', 'No comments yet. Be the first!');
  String get noReactionsYet =>
      tr('لا توجد تفاعلات بعد', 'No reactions yet');

  String get addPostTitle => tr('أضف منشور', 'Add Post');
  String get addPostHint =>
      tr('شاركنا أفكارك أو تجربتك...', 'Share your thoughts or experience...');
  String get shareNowBtn => tr('شارك الآن', 'Share Now');

  String get addDiscussionTitle => tr('أضف نقاش', 'Start Discussion');
  String get addDiscussionHint =>
      tr('ما الموضوع الذي تريدين مناقشته؟', 'What topic would you like to discuss?');
  String get startDiscussionBtn => tr('ابدأ النقاش', 'Start Discussion');

  String get addStoryTitle => tr('أضف قصة', 'Share a Story');
  String get addStoryHint =>
      tr('شاركنا قصتك وتجربتك الملهمة...', 'Share your inspiring story...');
  String get publishStoryBtn => tr('انشر القصة', 'Publish Story');

  String get visibilityPublic => tr('العامة', 'Public');
  String get visibilityFriends => tr('الأصدقاء', 'Friends');
  String get emptyContentError =>
      tr('يرجى كتابة المحتوى قبل النشر', 'Please write something before sharing');
  String get contentPublishedSuccess =>
      tr('تم النشر بنجاح 💜', 'Published successfully 💜');
  String get justNow => tr('الآن', 'Just now');

  // Chat
  String get groupChatTitle => tr('مجتمع داعم', 'Supportive Community');
  String get privateChatTitle => tr('محادثة خاصة', 'Private Chat');
  String membersOnlineCount(int count) =>
      isArabic ? '$count عضو متصل الآن' : '$count members online';
  String get groupMembersTitle => tr('أعضاء المجموعة', 'Group Members');
  String get tapMemberHint => tr(
        'اضغطي على أي عضو لعرض ملفه وبدء محادثة خاصة',
        'Tap any member to view profile & start a private chat',
      );
  String get onlineNow => tr('متصلة الآن', 'Online now');
  String get messageHint => tr('رسالة...', 'Message...');
  String get activeSessionBannerTitle =>
      tr('جلسة علاجية جماعية مباشرة الآن', 'Group therapy session is live now');
  String get activeSessionBannerSub =>
      tr('مع د. سارة عبد الرحمن • فيديو / صوت', 'With Dr. Sara Abdelrahman • Video / Voice');
  String get photoLabel => tr('صورة', 'Photo');
  String get fileLabel => tr('ملف', 'File');
  String get voiceNoteSent =>
      tr('تم إرسال رسالة صوتية 🎙️', 'Voice note sent 🎙️');
  String get attachmentSent =>
      tr('تم إرفاق الملف بنجاح 📎', 'Attachment sent 📎');

  // Sessions Tab
  String get specialistSessionsTitle =>
      tr('جلسات مع أخصائي', 'Specialist Sessions');
  String get groupSessionsTitle => tr('جلسات جماعية', 'Group Sessions');
  String get recordedAudioTitle =>
      tr('جلسات صوتية مسجلة', 'Recorded Audio Sessions');
  String get bookAppointmentBtn => tr('احجز موعدًا', 'Book Session');
  String get bookingConfirmTitle =>
      tr('حجز جلسة مع الأخصائي', 'Book Specialist Session');
  String get selectDayLabel => tr('اختر اليوم', 'Select Day');
  String get selectTimeLabel => tr('اختر الوقت', 'Select Time');
  String get confirmBookingBtn => tr('تأكيد الحجز', 'Confirm Booking');
  String bookingConfirmedSnack(String doctor, String slot) => isArabic
      ? 'تم حجز جلستك مع $doctor ($slot) بنجاح 💜'
      : 'Session booked with $doctor ($slot) 💜';
  String get lupusCommunityTitle => tr('مجتمع الذئبة', 'Lupus Community');
  String get lupusCommunityDesc => tr(
        'شارك تجربتك واستمع لآخرين يمرّون بما تمرّ به',
        'Share your experience and listen to others on the same journey',
      );
  String get everyThursdaySchedule =>
      tr('الموعد: كل خميس - 7 مساءً', 'Schedule: Every Thursday - 7:00 PM');
  String get audioPlayerTitle => tr('جلسة صوتية', 'Audio Session');
  String get playingNow => tr('جاري التشغيل...', 'Playing...');
  String get pausedLabel => tr('متوقف مؤقتًا', 'Paused');

  // Live Session Room
  String get liveSessionTitle => tr('جلسة علاجية مباشرة', 'Live Therapy Session');
  String get micLabel => tr('الميكروفون', 'Mic');
  String get cameraLabel => tr('الكاميرا', 'Camera');
  String get speakerLabel => tr('السماعة', 'Speaker');
  String get raiseHandLabel => tr('رفع اليد', 'Raise Hand');
  String get leaveSessionBtn => tr('مغادرة', 'Leave');
  String get handRaisedSnack =>
      tr('تم رفع يدك للحديث ✋', 'You raised your hand ✋');
  String participantsCount(int count) =>
      isArabic ? '$count مشارك' : '$count participants';

  // Member Profile, Discussion Room, Discover Friends & Volunteer
  String get aboutMeTab => tr('نبذة عني', 'About Me');
  String get myPostsTab => tr('منشوراتي', 'My Posts');
  String get noMemberPostsYet =>
      tr('لا توجد منشورات لهذا العضو بعد', 'No posts from this member yet');
  String get memberBioTitle => tr('عن العضو', 'About');
  String get memberJourneyTitle => tr('رحلة الدعم', 'Support Journey');
  String get memberPostsStat => tr('المنشورات', 'Posts');
  String get memberStatusStat => tr('الحالة', 'Status');
  String get offlineStatus => tr('غير متصل', 'Offline');

  String get discussionRoomTitle => tr('نقاش', 'Discussion');
  String get writeReplyHint => tr('اكتب ردك في النقاش...', 'Write a reply...');
  String get discoverFriendsTitle => tr('اكتشف أصدقاء جدد', 'Discover Friends');
  String get noNewSuggestions => tr(
        'كل الأعضاء بالفعل ضمن قائمة أصدقائك 💜',
        'All members are already in your friends list 💜',
      );

  // Booked Sessions & Volunteer
  String get myBookedSessionsTitle =>
      tr('جلساتي المحجوزة', 'My Booked Sessions');
  String get sessionTypeLabel => tr('نوع الجلسة', 'Session Type');
  String get cancelBookingBtn => tr('إلغاء الحجز', 'Cancel');
  String get bookingCancelledSnack =>
      tr('تم إلغاء الحجز', 'Booking cancelled');
  String get volunteerBannerTitle =>
      tr('ابدأ تجربتك التطوعية', 'Start Volunteering');
  String get volunteerBannerSub => tr(
        'ساهم كمعالج داعم أو صانع جلسات صوتية لمساعدة الآخرين',
        'Contribute as a supportive therapist or audio session creator',
      );
  String get applyNowBtn => tr('قدّم الآن', 'Apply Now');
  String get volunteerWelcome =>
      tr('أهلاً بك ضمن المتطوعين! 👋', 'Welcome to our volunteers! 👋');
  String get contributionTypeLabel =>
      tr('اختيار نوع المساهمة', 'Contribution Type');
  String get supportiveTherapistTitle => tr('معالج داعم', 'Supportive Therapist');
  String get supportiveTherapistSub => tr(
        'تقديم جلسات أو تفاعلات دعم نفسي (غير تشخيصية)',
        'Provide supportive psychological sessions (non-diagnostic)',
      );
  String get audioCreatorTitle =>
      tr('صانع جلسات صوتية', 'Audio Session Creator');
  String get audioCreatorSub => tr(
        'شارك تسجيلاتك الصوتية أو محاضراتك لتفيد الآخرين',
        'Share your calming audio recordings or talks to help others',
      );
  String get aboutYouLabel => tr('نبذة عنك', 'About You');
  String get aboutYouHint => tr(
        'اكتب نبذة بسيطة تعرّف بك الناس...',
        'Write a short bio introducing yourself...',
      );
  String get phoneLabel => tr('رقم الهاتف', 'Phone Number');
  String get phoneHint => tr('أدخل رقم الهاتف', 'Enter phone number');
  String get emailLabel => tr('البريد الإلكتروني', 'Email Address');
  String get emailHint => tr('أدخل البريد الإلكتروني', 'Enter email address');
  String get submitApplicationBtn => tr('تأكيد الطلب', 'Submit Application');
  String get volunteerSubmittedSnack => tr(
        'تم استلام طلب التطوع بنجاح وسيتم مراجعته قريبًا 💜',
        'Volunteer application submitted for review 💜',
      );

  // Volunteer Dialog & Add Therapy / Voice Session
  String get volunteerPromptTitle =>
      tr('حابب تكون صوت دعم؟', 'Want to be a voice of support?');
  String get volunteerPromptSub => tr(
        'انضم لمتطوعينا وساهم في دعم غيرك بجلسات علاجية أو تسجيلات صوتية ملهمة',
        'Join our volunteers and support others with therapy or audio sessions',
      );
  String get startVolunteeringBtn => tr('ابدأ التطوع', 'Start Volunteering');
  String get notNowBtn => tr('مش دلوقتي', 'Not Now');

  String get addTherapySessionTitle =>
      tr('أضف جلسة علاجية', 'Add Therapy Session');
  String get sessionTypeHint =>
      tr('أدخل اسم نوع الجلسة', 'Enter session type');
  String get therapistNameLabel => tr('اسم المعالج', 'Therapist Name');
  String get therapistNameHint =>
      tr('أدخل اسم المعالج', 'Enter therapist name');
  String get sessionDescLabel => tr('وصف الجلسة', 'Session Description');
  String get sessionDescHint => tr(
        'اكتب وصفًا مختصرًا عن الجلسة ومحاورها...',
        'Write a brief description of the session...',
      );
  String get dateAndTimeLabel => tr('التاريخ والوقت', 'Date & Time');
  String get sessionDurationLabel => tr('مدة الجلسة', 'Session Duration');
  String get addSessionBtn => tr('أضف الجلسة', 'Add Session');
  String get sessionAddedSnack => tr(
        'تمت إضافة الجلسة بنجاح وظهرت في قائمة الجلسات 💜',
        'Session added successfully 💜',
      );

  String get addVoiceSessionTitle =>
      tr('أضف جلسة صوتية جديدة', 'Add Audio Session');
  String get voiceTitleLabel => tr('عنوان الجلسة', 'Session Title');
  String get voiceTitleHint =>
      tr('أدخل عنوان الجلسة', 'Enter audio session title');
  String get shortDescLabel => tr('وصف مختصر', 'Short Description');
  String get shortDescHint => tr(
        'احكِ بإيجاز عن الجلسة وفكرتها...',
        'Briefly describe the audio session...',
      );
  String get sessionTypeOptionalHint =>
      tr('أدخل نوع الجلسة (اختياري)', 'Enter session category (optional)');
  String get addAudioBtn => tr('نشر الجلسة الصوتية', 'Publish Audio Session');
  String get audioAddedSnack => tr(
        'تم نشر الجلسة الصوتية بنجاح 💜',
        'Audio session published successfully 💜',
      );
  String get volunteerUnlockedBanner => tr(
        'أنت مسجل كمتطوع • يمكنك إضافة جلسات جديدة',
        'Registered Volunteer • You can add new sessions',
      );
  String get doctorModeBannerTitle =>
      tr('وضع الطبيب / الأخصائي مفعل', 'Doctor / Specialist Mode Active');
  String get doctorModeBannerSub => tr(
        'يمكنك إضافة جلسات علاجية جماعية أو تسجيلات صوتية إرشادية مباشرة',
        'You can directly publish group therapy or guided audio sessions',
      );
  String get chooseSessionToAdd =>
      tr('اختر نوع الجلسة للإضافة', 'Choose Session Type to Add');
  String get encouragingAudioNote => tr(
        'ملاحظة: التسجيلات الصوتية من المرضى مخصصة للدعم والتشجيع وليست استشارات طبية 🤍',
        'Note: Patient audio notes are for encouragement & peer support, not medical advice 🤍',
      );
  String get accountRoleSection =>
      tr('نوع الحساب (للتجربة)', 'Account Role (Preview)');
  String get doctorRoleLabel => tr('طبيب / أخصائي', 'Doctor / Specialist');
  String get patientRoleLabel => tr('مريض', 'Patient');
  String get switchRoleSubtitle => tr(
        'التبديل بين عرض المريض والطبيب لتجربة صلاحيات الجلسات',
        'Switch between Patient & Doctor views to test session permissions',
      );

  // Symptom Tracker
  String get symptomTrackerTitle => tr('متتبع الأعراض', 'Symptom Tracker');
  String get symptomTrackerEmptyTitle => tr(
        'سجل أعراضك فارغ حالياً',
        'No symptoms logged yet',
      );
  String get symptomTrackerEmptySubtitle => tr(
        'سجّل ما تشعر به فور حدوثه لتتابع حالتك يوماً بيوم، وتشارك تقريراً دقيقاً مع طبيبك.',
        'Log what you feel as it happens to track your progress day by day and share an accurate report with your doctor.',
      );
  String get logFirstSymptom => tr('سجّل أول عرض', 'Log First Symptom');
  String get logSymptomTitle => tr('تسجيل عرض جديد', 'Log New Symptom');
  String get editSymptomTitle => tr('تعديل السجل', 'Edit Symptom Log');
  String get symptomDetailsTitle => tr('تفاصيل السجل', 'Symptom Details');
  String get overviewTab => tr('نظرة عامة', 'Overview');
  String get calendarTab => tr('التقويم', 'Calendar');
  String get doctorReportTitle => tr('تقرير للطبيب', 'Doctor Report');
  String get doctorReportSubtitle => tr(
        'ملخص جاهز لمشاركته مع طبيبك في الزيارة القادمة',
        'Ready-to-share clinical summary for your next visit',
      );
  String get copyReportBtn => tr('نسخ التقرير للطبيب', 'Copy Report for Doctor');
  String get reportCopiedSnack => tr(
        'تم نسخ التقرير الطبي، يمكنك مشاركته مع طبيبك 📋',
        'Medical summary copied — ready to share with your doctor 📋',
      );
  String get saveSymptomBtn => tr('حفظ السجل', 'Save Entry');
  String get updateSymptomBtn => tr('حفظ التعديلات', 'Update Entry');
  String get symptomSavedSnack => tr(
        'تم تسجيل الأعراض بنجاح 💜',
        'Symptoms logged successfully 💜',
      );
  String get symptomUpdatedSnack => tr(
        'تم تحديث السجل بنجاح 💜',
        'Entry updated successfully 💜',
      );
  String get symptomDeletedSnack => tr(
        'تم حذف السجل',
        'Entry deleted',
      );
  String get deleteSymptomConfirmTitle => tr('حذف السجل؟', 'Delete Entry?');
  String get deleteSymptomConfirmMsg => tr(
        'هل أنت متأكد من حذف هذا السجل من تاريخ أعراضك؟',
        'Are you sure you want to remove this entry from your symptom history?',
      );
  String get cancelBtn => tr('إلغاء', 'Cancel');
  String get deleteBtn => tr('حذف', 'Delete');
  String get editBtn => tr('تعديل', 'Edit');

  // Symptom form sections
  String get howAreYouFeelingToday =>
      tr('كيف كانت شدة الأعراض؟', 'How severe are your symptoms?');
  String get severityLabel => tr('الشدة', 'Severity');
  String get severityLevelPrefix => tr('المستوى', 'Level');
  String get severityNone => tr('لا توجد أعراض', 'No Symptoms');
  String get severityMild => tr('أعراض خفيفة', 'Mild');
  String get severityModerate => tr('أعراض متوسطة', 'Moderate');
  String get severitySevere => tr('أعراض شديدة', 'Severe');
  String get severityFlare => tr('نوبة حادة', 'Severe Flare');

  String get commonSymptomsLabel => tr('الأعراض الشائعة', 'Common Symptoms');
  String get commonSymptomsHint => tr(
        'يمكنك اختيار أكثر من عرض في نفس التسجيل',
        'You can select multiple symptoms in one entry',
      );
  String get otherSymptomsLabel => tr('أعراض أخرى', 'Other Symptoms');
  String get customSymptomHint => tr(
        'أضف عرضاً آخر (اختياري)...',
        'Add another symptom (optional)...',
      );
  String get addCustomSymptomBtn => tr('إضافة', 'Add');
  String get possibleTriggersLabel =>
      tr('عوامل محتملة (اختياري)', 'Possible Triggers (Optional)');
  String get medicationAdherenceQuestion =>
      tr('هل التزمت بالأدوية اليوم؟', 'Did you take your medications today?');
  String get adherenceYes => tr('نعم، بالكامل', 'Yes, fully');
  String get adherencePartial => tr('جزئياً', 'Partially');
  String get adherenceNo => tr('لا', 'No');
  String get dateAndTimeSection => tr('التاريخ والوقت', 'Date & Time');
  String get symptomNotesLabel => tr('ملاحظات إضافية', 'Additional Notes');
  String get symptomNotesHint => tr(
        'مثال: الألم زاد في الصباح بعد التعرض للشمس، أو تحسن بعد الراحة...',
        'e.g. Pain increased in the morning after sun exposure, improved after rest...',
      );
  String get selectAtLeastOneSymptomError => tr(
        'اختر عرضاً واحداً على الأقل أو اختر "لا توجد أعراض"',
        'Select at least one symptom or set severity to "No Symptoms"',
      );

  // Symptom names (Lupus-focused)
  String get symJointPain => tr('ألم المفاصل', 'Joint Pain');
  String get symFatigue => tr('إرهاق شديد', 'Severe Fatigue');
  String get symSkinRash => tr('طفح جلدي', 'Skin Rash');
  String get symFever => tr('حمى', 'Fever');
  String get symHeadache => tr('صداع', 'Headache');
  String get symShortnessBreath => tr('ضيق تنفس', 'Shortness of Breath');
  String get symSwelling => tr('تورم', 'Swelling');
  String get symRaynauds =>
      tr('برودة أو تغير لون الأصابع', 'Cold / Discolored Fingers');
  String get symMouthUlcers => tr('تقرحات الفم', 'Mouth Ulcers');
  String get symHairLoss => tr('تساقط الشعر', 'Hair Loss');
  String get symSunSensitivity => tr('حساسية الشمس', 'Sun Sensitivity');
  String get symMoodAnxiety => tr('قلق أو إرهاق نفسي', 'Anxiety / Low Mood');
  String get symGeneralMalaise => tr('شعور عام بالإعياء', 'General Malaise');
  String get symChestPain => tr('ألم بالصدر', 'Chest Pain');

  // Trigger names
  String get triggerSun => tr('التعرض للشمس', 'Sun Exposure');
  String get triggerStress => tr('توتر وإجهاد', 'Stress');
  String get triggerPoorSleep => tr('قلة النوم', 'Poor Sleep');
  String get triggerExertion => tr('مجهود بدني', 'Physical Exertion');
  String get triggerWeather => tr('تغير الطقس', 'Weather Change');
  String get triggerMissedMed => tr('نسيان جرعة دواء', 'Missed Medication');

  // Trend & Dashboard stats
  String get healthTrendTitle => tr('مؤشر تطور الحالة', 'Condition Trend');
  String get trendImproving => tr('في تحسن', 'Improving');
  String get trendStable => tr('مستقرة', 'Stable');
  String get trendWorsening => tr('تحتاج انتباه', 'Needs Attention');
  String get trendNotEnoughData => tr('بداية التتبع', 'Just Started');
  String get trendImprovingDesc => tr(
        'متوسط شدة الأعراض أقل مقارنة بالفترة السابقة، استمر في المتابعة 💜',
        'Average symptom severity is lower than the previous period. Keep it up 💜',
      );
  String get trendStableDesc => tr(
        'شدة الأعراض مستقرة خلال الأيام الأخيرة بدون تصاعد مفاجئ.',
        'Symptom severity has been steady recently with no sudden spikes.',
      );
  String get trendWorseningDesc => tr(
        'هناك ارتفاع في شدة الأعراض مؤخراً. يُنصح بمشاركة التقرير مع طبيبك.',
        'Severity has increased recently. Consider sharing this report with your doctor.',
      );
  String get trendNotEnoughDataDesc => tr(
        'سجّل أعراضك لبضعة أيام ليظهر لك اتجاه التحسن أو التصاعد بدقة.',
        'Log symptoms for a few days to see your improvement or flare trend clearly.',
      );

  String get avgSeverityLabel => tr('متوسط الشدة', 'Avg Severity');
  String get flareDaysLabel => tr('أيام النوبات', 'Flare Days');
  String get totalLogsLabel => tr('إجمالي السجلات', 'Total Logs');
  String get medAdherenceRateLabel => tr('الالتزام بالدواء', 'Med Adherence');
  String get weeklyChartTitle => tr('منحنى شدة الأعراض', 'Severity Trend');
  String get weeklyRange => tr('أسبوعي', 'Weekly');
  String get monthlyRange => tr('شهري', 'Monthly');
  String get last7Days => tr('آخر 7 أيام', 'Last 7 Days');
  String get last30Days => tr('آخر 30 يوم', 'Last 30 Days');
  String get last90Days => tr('آخر 3 شهور', 'Last 3 Months');
  String get mostFrequentSymptoms =>
      tr('أكثر الأعراض تكراراً', 'Most Frequent Symptoms');
  String get commonTriggersTitle =>
      tr('أكثر العوامل المصاحبة', 'Common Triggers');
  String get recentLogsTitle => tr('السجلات الأخيرة', 'Recent Logs');
  String get logsForSelectedDay => tr('سجلات هذا اليوم', 'Logs for This Day');
  String get noLogsForSelectedDay => tr(
        'لا توجد أعراض مسجلة في هذا اليوم',
        'No symptoms logged on this day',
      );
  String get logForThisDayBtn => tr('سجّل عرض لهذا اليوم', 'Log for This Day');
  String get allRecordedLogs => tr('كل السجلات خلال الفترة', 'Chronological Log');
  String get noDataForPeriod => tr(
        'لا توجد سجلات خلال هذه الفترة',
        'No entries recorded during this period',
      );
  String timesCountLabel(int count) =>
      isArabic ? '$count مرات' : '$count times';
  String severityOutOfFive(String val) => '$val / 5';

  // ── Pharmacies Feature ──────────────────────────────────────────────────────
  String get servicePharmacies => tr('الصيدليات', 'Pharmacies');
  String get servicePharmaciesSub => tr(
        'أقرب الصيدليات وتوافر أدويتك وشات مع الصيدلي',
        'Nearby pharmacies, medicine stock & pharmacist chat',
      );
  String get pharmaciesTitle => tr('الصيدليات القريبة', 'Nearby Pharmacies');
  String get pharmaciesSearchHint => tr(
        'ابحثي باسم الصيدلية أو اسم الدواء (مثل بلاكونيل)...',
        'Search pharmacy or medicine (e.g. Plaquenil)...',
      );
  String get currentLocationLabel => tr('موقعك الحالي', 'Your Location');
  String get changeAreaLabel => tr('تغيير المنطقة', 'Change Area');
  String get chooseAreaTitle => tr('اختاري منطقتك', 'Choose Your Area');
  String get areaAll => tr('كل المناطق', 'All Areas');
  String get filterOpenNow => tr('مفتوح الآن', 'Open Now');
  String get filter24Hours => tr('24 ساعة', '24/7');
  String get filterDelivery => tr('توصيل للمنزل', 'Delivery');
  String get filterLupusMeds => tr('أدوية الذئبة متوفرة', 'Lupus Meds');
  String get sortNearest => tr('الأقرب', 'Nearest');
  String get sortTopRated => tr('الأعلى تقييمًا', 'Top Rated');
  String distanceKm(double km) =>
      isArabic ? '${km.toStringAsFixed(1)} كم' : '${km.toStringAsFixed(1)} km';
  String get openNowBadge => tr('مفتوح الآن', 'Open Now');
  String get closedBadge => tr('مغلق', 'Closed');
  String get open24HoursBadge => tr('24 ساعة', '24/7');
  String get deliveryAvailableBadge => tr('توصيل متاح', 'Delivery');
  String get lupusPartnerBadge => tr('شريك مرضى الذئبة', 'Lupus Partner');
  String medsAvailableCount(int count) => isArabic
      ? '$count دواء متوفر'
      : '$count meds in stock';
  String get browseMedsBtn => tr('تصفح الأدوية', 'Browse Meds');
  String get chatPharmacistBtn => tr('اسأل الصيدلي', 'Ask Pharmacist');
  String get noPharmaciesFound => tr(
        'لا توجد صيدليات مطابقة لبحثك حاليًا',
        'No pharmacies match your search right now',
      );
  String get resetFiltersBtn => tr('إعادة ضبط الفلاتر', 'Reset Filters');

  // Pharmacy Details & Medicines
  String get pharmacyDetailsTitle => tr('تفاصيل الصيدلية', 'Pharmacy Details');
  String get workingHoursLabel => tr('ساعات العمل', 'Working Hours');
  String get deliveryTimeLabel => tr('مدة التوصيل', 'Delivery Time');
  String get deliveryFeeLabel => tr('رسوم التوصيل', 'Delivery Fee');
  String get freeDeliveryLabel => tr('مجاني', 'Free');
  String priceEgp(double price) => isArabic
      ? '${price.toStringAsFixed(0)} ج.م'
      : '${price.toStringAsFixed(0)} EGP';
  String get copyPhoneBtn => tr('نسخ الرقم', 'Copy Phone');
  String get phoneCopiedSnack =>
      tr('تم نسخ رقم الصيدلية', 'Pharmacy phone copied');
  String get availableMedicinesTitle =>
      tr('الأدوية المتوفرة بالصيدلية', 'Available Medicines');
  String get searchInPharmacyHint =>
      tr('ابحثي عن دواء داخل الصيدلية...', 'Search medicine in this pharmacy...');
  String get medCatAll => tr('الكل', 'All');
  String get medCatLupus => tr('أدوية الذئبة', 'Lupus Meds');
  String get medCatImmuno => tr('مثبطات المناعة', 'Immunosuppressants');
  String get medCatSupplements => tr('فيتامينات ووقاية', 'Vitamins & Care');
  String get medCatPain => tr('مسكنات والتهابات', 'Pain & Relief');
  String get inStockBadge => tr('متوفر', 'In Stock');
  String get lowStockBadge => tr('كمية محدودة', 'Low Stock');
  String get outOfStockBadge => tr('غير متوفر', 'Out of Stock');
  String get prescriptionRequiredBadge => tr('يحتاج روشتة', 'Rx Required');
  String alternativeLabel(String alt) =>
      isArabic ? 'البديل المتوفر: $alt' : 'Available alternative: $alt';
  String get askAboutMedBtn => tr('اسأل عن الدواء', 'Ask About Med');
  String get reserveMedBtn => tr('حجز الدواء', 'Reserve');
  String get notifyMeBtn => tr('اسأل عن البديل', 'Ask Alternative');
  String get noMedsInPharmacy => tr(
        'لا توجد أدوية مطابقة لبحثك في هذه الصيدلية',
        'No medicines match your search in this pharmacy',
      );

  // Reservation Flow
  String get reserveMedicineTitle => tr('حجز / طلب الدواء', 'Reserve Medicine');
  String get receiveMethodLabel => tr('طريقة الاستلام', 'Fulfillment Method');
  String get pickupFromPharmacy => tr('استلام من الصيدلية', 'Pharmacy Pickup');
  String get homeDeliveryOption => tr('توصيل للمنزل', 'Home Delivery');
  String get quantityLabel => tr('الكمية (عبوة)', 'Quantity (Pack)');
  String get deliveryAddressLabel => tr('عنوان التوصيل', 'Delivery Address');
  String get deliveryAddressHint => tr(
        'أدخلي العنوان بالتفصيل...',
        'Enter your full delivery address...',
      );
  String get notesForPharmacistLabel =>
      tr('ملاحظات للصيدلي (اختياري)', 'Notes for Pharmacist (Optional)');
  String get notesForPharmacistHint => tr(
        'مثال: أحتاج البديل بنفس المادة الفعالة إن لم يتوفر...',
        'e.g. Same active ingredient alternative is fine...',
      );
  String get totalPriceLabel => tr('الإجمالي التقديري', 'Estimated Total');
  String get confirmReservationBtn => tr('تأكيد الحجز', 'Confirm Reservation');
  String get reservationConfirmedSnack => tr(
        'تم تأكيد حجز الدواء بنجاح! يمكنك متابعته من طلباتي 💜',
        'Reservation confirmed! Track it in My Reservations 💜',
      );
  String get myReservationsTitle => tr('حجوزاتي وطلباتي', 'My Reservations');
  String get noReservationsYet => tr(
        'لا توجد حجوزات أدوية حتى الآن',
        'No medicine reservations yet',
      );
  String get reservationStatusConfirmed => tr('تم التأكيد', 'Confirmed');
  String get reservationStatusReady => tr('جاهز للاستلام', 'Ready');
  String get cancelReservationBtn => tr('إلغاء الحجز', 'Cancel');
  String get reservationCancelledSnack =>
      tr('تم إلغاء الحجز', 'Reservation cancelled');

  // Pharmacy Chat
  String get pharmacistOnlineStatus =>
      tr('الصيدلي متاح الآن للرد', 'Pharmacist online now');
  String get pharmacistOfflineStatus =>
      tr('سيتم الرد فور فتح الصيدلية', 'Replies when pharmacy opens');
  String get typeMessageToPharmacistHint => tr(
        'اكتبي سؤالك للصيدلي عن الدواء...',
        'Ask the pharmacist about a medicine...',
      );
  String get sendFromMyMedsBtn => tr('من أدويتي', 'From My Meds');
  String get quickAskStock =>
      tr('هل الدواء متوفر حاليًا؟', 'Is this medicine in stock?');
  String get quickAskPrice =>
      tr('ما السعر وهل يوجد بديل؟', 'Price & alternatives?');
  String get quickAskDelivery =>
      tr('هل يوجد توصيل للمنزل؟', 'Do you offer delivery?');
  String get quickAskInteraction => tr(
        'هل يتعارض مع أدوية الذئبة؟',
        'Any lupus drug interactions?',
      );
  String get chooseFromMyMedsTitle =>
      tr('اختاري دواء من أدويتك للسؤال عنه', 'Pick from your medications');
  String get noMyMedsAddedYet => tr(
        'لم تضيفي أدوية في «أدويتي» بعد',
        'No medications added in My Medications yet',
      );
  String askAboutMedPrefill(String medName) => isArabic
      ? 'السلام عليكم، هل دواء "$medName" متوفر لديكم حاليًا؟ وما سعره؟'
      : 'Hello, is "$medName" currently in stock? And what is its price?';
  String get pharmacistTypingLabel =>
      tr('الصيدلي يكتب الآن...', 'Pharmacist is typing...');

  // ── Doctors & Reviews Feature ───────────────────────────────────────────────
  String get serviceDoctors => tr('الدكاترة', 'Doctors');
  String get serviceDoctorsSub => tr(
        'أطباء الذئبة حسب مدينتك مع تقييمات وآراء المرضى',
        'Lupus specialists by city with patient ratings & reviews',
      );
  String get doctorsTitle => tr('أطباء الذئبة', 'Lupus Doctors');
  String get doctorsSearchHint => tr(
        'ابحثي باسم الدكتور أو التخصص أو العيادة...',
        'Search doctor name, specialty, or clinic...',
      );
  String get yourCityLabel => tr('المدينة / المحافظة', 'City / Governorate');
  String get changeCityLabel => tr('تغيير المدينة', 'Change City');
  String get chooseCityTitle => tr('اختاري مدينتك', 'Choose Your City');
  String get allCitiesLabel => tr('كل المدن', 'All Cities');
  String get specAll => tr('الكل', 'All');
  String get specRheumatology => tr('روماتيزم ومناعة', 'Rheumatology');
  String get specInternal => tr('باطنة ومناعة', 'Internal Med');
  String get specNephrology => tr('كلى', 'Nephrology');
  String get specDermatology => tr('جلدية', 'Dermatology');
  String get filterOnlineOnly => tr('أونلاين متاح', 'Online Available');
  String get sortLowestFee => tr('الأقل سعرًا', 'Lowest Fee');
  String get sortMostExperienced => tr('الأكثر خبرة', 'Most Experienced');
  String yearsExpLabel(int years) =>
      isArabic ? '$years سنة خبرة' : '$years yrs exp';
  String reviewsCountLabel(int count) =>
      isArabic ? '$count تقييم' : '$count reviews';
  String get consultationFeeLabel => tr('سعر الكشف', 'Consultation Fee');
  String get waitingTimeLabel => tr('مدة الانتظار', 'Waiting Time');
  String get onlineAvailableBadge => tr('كشف أونلاين', 'Online');
  String get clinicVisitBadge => tr('كشف بالعيادة', 'Clinic');
  String get verifiedLupusDocBadge => tr('متخصص ذئبة', 'Lupus Specialist');
  String get viewProfileAndReviewsBtn =>
      tr('التفاصيل والتقييمات', 'Profile & Reviews');
  String get rateDoctorBtn => tr('قيّم الدكتور', 'Rate Doctor');
  String get noDoctorsFound => tr(
        'لا يوجد أطباء مطابقون لبحثك حاليًا',
        'No doctors match your search right now',
      );

  // Doctor Details & Reviews
  String get doctorProfileTitle => tr('ملف الطبيب', 'Doctor Profile');
  String get aboutDoctorTitle => tr('عن الطبيب', 'About Doctor');
  String get clinicInfoTitle => tr('بيانات العيادة والمواعيد', 'Clinic & Hours');
  String get patientReviewsTitle =>
      tr('تقييمات وآراء المرضى', 'Patient Ratings & Reviews');
  String get writeReviewBtn => tr('أضف تقييمك', 'Write a Review');
  String get noReviewsYet => tr(
        'لا توجد تقييمات بعد — كوني أول من يشارك تجربته!',
        'No reviews yet — be the first to share your experience!',
      );
  String get helpfulBtn => tr('مفيد', 'Helpful');
  String get rateYourExperienceTitle =>
      tr('قيّمي تجربتك مع الدكتور', 'Rate Your Experience');
  String get selectRatingPrompt =>
      tr('اختاري التقييم بالنجوم', 'Tap a star to rate');
  String ratingWord(int stars) {
    switch (stars) {
      case 5:
        return tr('ممتاز جدًا', 'Excellent');
      case 4:
        return tr('جيد جدًا', 'Very Good');
      case 3:
        return tr('جيد', 'Good');
      case 2:
        return tr('مقبول', 'Fair');
      default:
        return tr('يحتاج تحسين', 'Needs Improvement');
    }
  }

  String get quickTagsTitle =>
      tr('ما أكثر ما أعجبك؟ (اختياري)', 'What stood out? (Optional)');
  String get tagGoodListener => tr('مستمع جيد', 'Good Listener');
  String get tagAccurateDiagnosis => tr('تشخيص دقيق', 'Accurate Diagnosis');
  String get tagLupusExpert => tr('متابع للذئبة', 'Lupus Expert');
  String get tagFairWait => tr('انتظار مناسب', 'Short Wait');
  String get tagHelpfulStaff => tr('تنظيم ممتاز', 'Well Organized');

  String get reviewerNameLabel =>
      tr('اسمك (اختياري)', 'Your Name (Optional)');
  String get reviewerNameHint =>
      tr('مثال: مريم، أو اتركيه فارغًا كمريضة ذئبة', 'e.g. Maryam, or leave blank');
  String get anonymousLupusPatient => tr('مريضة ذئبة', 'Lupus Patient');
  String get reviewCommentLabel =>
      tr('تجربتك وملاحظاتك عن الدكتور', 'Your Feedback & Experience');
  String get reviewCommentHint => tr(
        'شاركي رأيك لمساعدة مريضات الذئبة الأخريات في اختيار الطبيب المناسب...',
        'Share your experience to help other lupus patients choose the right doctor...',
      );
  String get submitReviewBtn => tr('نشر التقييم', 'Submit Review');
  String get reviewAddedSnack => tr(
        'شكرًا لمشاركتك! تم نشر تقييمك بنجاح 💜',
        'Thank you! Your review has been published 💜',
      );
  String get pleaseWriteReviewError => tr(
        'من فضلك اكتبي تعليقًا مختصرًا عن تجربتك',
        'Please write a short note about your experience',
      );

  // Doctor Booking
  String get bookWithDoctorTitle => tr('حجز موعد مع الطبيب', 'Book Appointment');
  String get consultationTypeLabel => tr('نوع الكشف', 'Consultation Type');
  String get chooseDayLabel => tr('اختاري اليوم', 'Select Day');
  String get chooseSlotLabel => tr('اختاري الموعد المناسب', 'Select Time Slot');
  String get bookingNotesLabel =>
      tr('ملاحظات أو أعراض للطبيب (اختياري)', 'Notes or Symptoms (Optional)');
  String get bookingNotesHint => tr(
        'مثال: متابعة دورية أو استشارة بخصوص جرعة الدواء...',
        'e.g. Routine follow-up or medication review...',
      );
  String get doctorBookingConfirmedSnack => tr(
        'تم تأكيد موعدك مع الطبيب بنجاح! يمكنك متابعته من مواعيدي 💜',
        'Appointment booked! Track it in My Appointments 💜',
      );
  String get myAppointmentsTitle => tr('مواعيدي مع الأطباء', 'My Appointments');
  String get noAppointmentsYet => tr(
        'لا توجد مواعيد محجوزة حتى الآن',
        'No doctor appointments booked yet',
      );
  String get cancelAppointmentBtn => tr('إلغاء الموعد', 'Cancel');
  String get appointmentCancelledSnack =>
      tr('تم إلغاء الموعد', 'Appointment cancelled');

  // ── Awareness (وعي) Feature ─────────────────────────────────────────────────
  String get awarenessTitle => tr('وعي عن الذئبة', 'Lupus Awareness');
  String get awarenessHeroTitle =>
      tr('افهمي الذئبة بخطوات بسيطة 💜', 'Understand Lupus Simply 💜');
  String get awarenessHeroSub => tr(
        'معلومات طبية موثوقة ومبسّطة لمساعدتك ولإرسالها لأهلك وأصحابك',
        'Trusted, simplified medical info for you and to share with loved ones',
      );
  String get medicalDisclaimerText => tr(
        'تنويه طبي: هذا المحتوى للتوعية العامة فقط ولا يغني عن استشارة طبيبك المعالج.',
        'Medical Disclaimer: This content is for general awareness only and does not replace medical advice from your doctor.',
      );

  // Awareness Tabs
  String get tabAboutLupus => tr('عن الذئبة', 'About Lupus');
  String get tabDiagnosisLiving => tr('التشخيص والتعايش', 'Diagnosis & Living');
  String get tabArticles => tr('المقالات', 'Articles');
  String get tabMythsFacts => tr('خرافات وحقائق', 'Myths & Facts');
  String get tabShareMessages => tr('رسائل لأهلي', 'Share Messages');

  // Tab 1: About Lupus
  String get whatIsLupusTitle => tr('ما هي الذئبة الحمراء؟', 'What is Lupus?');
  String get whatIsLupusSummary => tr(
        'الذئبة الحمراء مرض مناعي ذاتي مزمن يحدث عندما يهاجم الجهاز المناعي أنسجة الجسم السليمة عن طريق الخطأ بدلًا من حمايتها. ليس مرضًا معديًا، ومع المتابعة الطبية والالتزام بالعلاج يمكن التعايش معه بحياة طبيعية ومستقرة.',
        'Lupus is a chronic autoimmune condition where the immune system mistakenly attacks healthy tissues instead of protecting them. It is not contagious, and with medical follow-up and consistent treatment, patients can live full, stable lives.',
      );
  String get sendToFriendBtn => tr('إرسال لصديق', 'Send to Friend');
  String get copyMessageBtn => tr('نسخ النص', 'Copy');
  String get copiedToShareSnack => tr(
        'تم نسخ الرسالة! يمكنك لصقها وإرسالها الآن 💜',
        'Message copied! You can paste and share it now 💜',
      );
  String get lupusTypesTitle => tr('أنواع الذئبة الحمراء', 'Types of Lupus');
  String get commonSymptomsTitle =>
      tr('الأعراض الشائعة (اضغطي للتفاصيل)', 'Common Symptoms (Tap for Details)');
  String get causesAndTriggersTitle =>
      tr('الأسباب والعوامل المحفزة للنوبات', 'Causes & Flare Triggers');

  // Symptom Details
  String get awarenessSymptomDetailsTitle =>
      tr('تفاصيل العرض', 'Symptom Details');
  String get symptomCausesTitle =>
      tr('الأسباب والعوامل المرتبطة', 'Causes & Related Factors');
  String get symptomPrecautionsTitle =>
      tr('الاحتياطات وطرق التعامل اليومي', 'Precautions & Daily Care');
  String get whenToSeeDoctorTitle =>
      tr('متى يجب التواصل مع الطبيب؟', 'When to Contact Your Doctor?');

  // Tab 2: Diagnosis & Living
  String get diagnosisMethodsTitle =>
      tr('طرق التشخيص ودليل التحاليل', 'Diagnosis & Lab Tests Guide');
  String get commonMedsGuideTitle =>
      tr('دليل الأدوية الشائعة للذئبة', 'Common Lupus Medications Guide');
  String get lifestyleTitle =>
      tr('نمط الحياة: المسموح والممنوع', "Lifestyle: Do's & Don'ts");
  String get allowedLifestyleTab => tr('مسموح ومفيد ✅', 'Recommended ✅');
  String get avoidLifestyleTab => tr('يُفضّل تجنبه ❌', 'Avoid ❌');
  String get sunAndFlaresTitle =>
      tr('الحماية من الشمس وفهم النوبات', 'Sun Protection & Managing Flares');
  String get pregnancyFamilyTitle =>
      tr('الحمل والتعايش الأسري', 'Pregnancy & Family Life');
  String get pregnancyFamilyBody => tr(
        'يمكن لمعظم مريضات الذئبة الحمل والإنجاب بأمان عند التخطيط المسبق مع طبيب الروماتيزم، بحيث يكون المرض في حالة خمول لمدة 6 أشهر على الأقل قبل الحمل مع تعديل الأدوية للبدائل الآمنة أثناء الحمل.',
        'Most women with lupus can have safe pregnancies when planned ahead with their rheumatologist—ideally after lupus has been quiet (in remission) for at least 6 months and medications are adjusted to pregnancy-safe options.',
      );

  // Tab 3: Articles
  String get searchArticlesHint =>
      tr('ابحثي في مقالات التوعية...', 'Search awareness articles...');
  String get savedOnlyLabel => tr('المحفوظة', 'Saved');
  String get allArticlesLabel => tr('الكل', 'All');
  String get noArticlesFound => tr(
        'لا توجد مقالات مطابقة لبحثك حاليًا',
        'No matching articles found',
      );
  String readTimeMin(int mins) => isArabic ? '$mins دقائق قراءة' : '$mins min read';
  String sourceLabel(String src) => isArabic ? 'المصدر: $src' : 'Source: $src';
  String get keyTakeawaysTitle => tr('أهم النقاط السريعة', 'Key Takeaways');
  String get articleSavedSnack => tr('تم حفظ المقال في المفضلة 💜', 'Article bookmarked 💜');
  String get articleRemovedSnack =>
      tr('تمت إزالة المقال من المفضلة', 'Removed from bookmarks');

  // Tab 4: Myths vs Facts
  String get mythsSectionIntro => tr(
        'اضغطي على أي بطاقة لمعرفة الحقيقة الطبية الموثقة وتصحيح المفاهيم الشائعة',
        'Tap any card to reveal the verified medical fact behind common myths',
      );
  String get mythBadge => tr('خرافة شائعة', 'Common Myth');
  String get factBadge => tr('الحقيقة الطبية', 'Medical Fact');
  String get revealFactBtn => tr('اكشفي الحقيقة', 'Reveal Fact');
  String get hideFactBtn => tr('إخفاء الحقيقة', 'Hide Fact');

  // Tab 5: Shareable Messages
  String get shareMessagesIntro => tr(
        'رسائل دافئة جاهزة تقدري تنسخيها أو تبعتيها لأهلك وأصحابك عشان يفهموا إحساسك ويدعموكي 💜',
        'Warm, ready-to-share notes you can copy or send to family & friends so they understand and support you 💜',
      );
  String get sendInAppFriendsBtn => tr('إرسال لأصدقائي بالتطبيق', 'Send to Friends');
  String get shareOptionsTitle => tr('مشاركة الرسالة', 'Share Message');
  String get shareViaWhatsApp => tr('إرسال عبر واتساب', 'Send via WhatsApp');
  String get shareViaApps => tr('مشاركة عبر التطبيقات', 'Share via Other Apps');
  String get shareWhatsAppError => tr(
        'تعذر فتح واتساب، تم نسخ الرسالة لتتمكني من لصقها',
        'Could not open WhatsApp — message copied instead',
      );
  String get addPositiveMessageBtn =>
      tr('أضيفي رسالة إيجابية', 'Add Positive Note');
  String get addPositiveMessageTitle =>
      tr('شاركي رسالة إيجابية جميلة 💜', 'Share a Positive Note 💜');
  String get positiveMessageTagLabel =>
      tr('عنوان / فئة الرسالة', 'Message Tag / Title');
  String get positiveMessageTagHint =>
      tr('مثال: رسالة أمل، لأهلي، لصاحبتي...', 'e.g. Hope, For Family, For a Friend...');
  String get positiveMessageBodyLabel =>
      tr('نص الرسالة الإيجابية', 'Your Positive Message');
  String get positiveMessageBodyHint => tr(
        'اكتبي كلمات دافئة تشجعك أو تحبي تشاركيها مع غيرك...',
        'Write warm words to uplift yourself or share with others...',
      );
  String get positiveMessageColorLabel => tr('اختاري لون البطاقة', 'Card Theme Color');
  String get publishPositiveMessageBtn => tr('نشر الرسالة', 'Publish Note');
  String get positiveMessageAddedSnack => tr(
        'تمت إضافة رسالتك الإيجابية بنجاح 💜',
        'Your positive note has been published 💜',
      );
  String get pleaseWriteMessageError => tr(
        'من فضلك اكتبي نص الرسالة أولًا',
        'Please write your message first',
      );
  String get livingOverviewCardsTitle =>
      tr('إرشادات التعايش اليومي', 'Daily Living Guidelines');

  // Awareness: Medications & OpenFDA Search
  String get tabDrugsGuide => tr('الأدوية والاحتياطات', 'Meds & Safety');
  String get drugsSearchHint => tr(
        'ابحثي باسم الدواء (مثل: بلاكونيل، Plaquenil، Aspirin)...',
        'Search any drug (e.g. Plaquenil, Prednisone, Aspirin)...',
      );
  String get searchOnlineFdaBtn =>
      tr('بحث مباشر في قاعدة FDA المجانية', 'Search Free OpenFDA Database');
  String get searchingFdaLabel =>
      tr('جاري البحث في قاعدة بيانات FDA...', 'Searching OpenFDA database...');
  String get fdaResultsTitle =>
      tr('نتائج البحث المباشر (U.S. FDA)', 'Live Search Results (U.S. FDA)');
  String get curatedLupusDrugsTitle =>
      tr('دليل أدوية الذئبة والاحتياطات', 'Lupus Medications & Precautions Guide');
  String get fdaNoResultsHint => tr(
        'لم يتم العثور على نتائج في OpenFDA — جرّبي كتابة الاسم العلمي بالإنجليزية (مثل: Ibuprofen أو Omeprazole).',
        'No OpenFDA results found — try the English generic name (e.g. Ibuprofen or Omeprazole).',
      );
  String get fdaNetworkErrorHint => tr(
        'تعذر الاتصال بـ OpenFDA حاليًا، تأكدي من الإنترنت أو تصفحي دليل أدوية الذئبة المحلي.',
        'Could not reach OpenFDA right now. Check your internet or browse the local lupus drug guide.',
      );
  String get drugDetailsTitle => tr('معلومات الدواء والاحتياطات', 'Drug Info & Safety');
  String get drugRoleTitle => tr('دور الدواء والاستخدام', 'Indications & Role');
  String get drugPrecautionsTitle =>
      tr('الاحتياطات والتحذيرات المهمة', 'Important Precautions & Warnings');
  String get drugSideEffectsTitle =>
      tr('الأعراض الجانبية المحتملة', 'Possible Side Effects');
  String get drugHowToTakeTitle => tr('طريقة الاستخدام ونصائح', 'How to Take & Tips');
  String get drugPregnancyTitle =>
      tr('الحمل والرضاعة', 'Pregnancy & Breastfeeding');
  String get drugSafetyCore => tr('دواء أساسي للذئبة', 'Core Lupus Med');
  String get drugSafetySupervised => tr('بإشراف طبي دقيق', 'Doctor Supervised');
  String get drugSafetyCaution => tr('يُستخدم بحذر', 'Use with Caution');
  String get drugSafetySupportive => tr('داعم ومكمل', 'Supportive Care');
  String get drugSourceFdaBadge => tr('U.S. FDA مباشر', 'Live U.S. FDA');

  // ── Religion (ديننا تقوى) Feature ───────────────────────────────────────────
  String get religionTitle => tr('ديننا تقوى', 'Faith & Peace');
  String get religionSearchHint =>
      tr('ابحثي في أبواب ونصوص الأذكار...', 'Search adhkar categories & texts...');
  String get adhkarSectionTitle => tr('أبواب الذكر والأدعية', 'Adhkar & Duas');
  String get quranCalmVerse => tr(
        '﴿ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ ﴾',
        '"Verily, in the remembrance of Allah do hearts find rest."',
      );
  String adhkarCountLabel(int count) =>
      isArabic ? 'ابدأ • $count ذكرًا' : 'Start • $count adhkar';
  String get morningAdhkarTime => tr('وقت الصباح', 'Morning Time');
  String get eveningAdhkarTime => tr('وقت المساء', 'Evening Time');
  String get morningAdhkarTitle => tr('أذكار الصباح', 'Morning Adhkar');
  String get eveningAdhkarTitle => tr('أذكار المساء', 'Evening Adhkar');

  // Quick Tools
  String get floatingTasbihTitle => tr('المسبحة العائمة', 'Floating Tasbih');
  String get popupAdhkarTitle => tr('أذكار على الشاشة', 'Popup Adhkar');
  String get hijriEventsTitle => tr('حدث في مثل هذا اليوم', 'On This Day (Hijri)');
  String get quranSoonTitle => tr('المصحف الشريف', 'Holy Quran');

  // Scholars & YouTube
  String get scholarsSectionTitle =>
      tr('دروس وبودكاست عن الصبر والابتلاء', 'Talks & Podcasts on Patience');
  String get addYoutubeLinkBtn => tr('إضافة رابط', 'Add Link');
  String get addYoutubeLinkTitle =>
      tr('أضيفي فيديو أو بودكاست يوتيوب', 'Add YouTube Video or Podcast');
  String get scholarNameLabel => tr('اسم الشيخ أو البودكاست', 'Scholar / Podcast');
  String get videoTitleLabel => tr('عنوان المقطع', 'Video Title');
  String get youtubeUrlLabel => tr('رابط يوتيوب', 'YouTube URL');
  String get watchOnYoutubeBtn => tr('مشاهدة على يوتيوب', 'Watch on YouTube');
  String get videoBadge => tr('فيديو', 'Video');
  String get podcastBadge => tr('بودكاست صوتي', 'Podcast');

  // Adhkar Reader + TTS
  String get listenDhikrBtn => tr('استماع', 'Listen');
  String get stopListenBtn => tr('إيقاف', 'Stop');
  String get dhikrDoneBadge => tr('تم بحمد الله ✓', 'Completed ✓');
  String get resetCategoryCounter => tr('إعادة العدّ', 'Reset');
  String repeatTimesLabel(int count) =>
      isArabic ? '$count مرات' : '$count times';

  // Floating Tasbih Screen
  String get chooseTasbihLabel => tr('اختاري التسبيحة', 'Choose Dhikr');
  String get tasbihSyncedNote => tr(
        'التسبيحات محفوظة ومتزامنة تلقائيًا مع المسبحة العائمة',
        'Counts are saved & synced with the floating tasbih',
      );
  String get enableFloatingTasbih =>
      tr('تفعيل المسبحة العائمة على الشاشة', 'Enable Floating Tasbih Overlay');
  String get tasbihColorLabel => tr('اللون', 'Color');
  String get tasbihSizeLabel => tr('الحجم', 'Size');
  String get tasbihOpacityLabel => tr('الشفافية', 'Opacity');
  String totalTasbihLabel(int count) =>
      isArabic ? 'إجمالي تسبيحاتك: $count' : 'Total Tasbih: $count';

  // Popup Adhkar Settings Sheet
  String get popupAdhkarSubtitle => tr(
        'ظهور ذكر تلقائي كنافذة متحركة لطيفة أثناء تصفح التطبيق',
        'Show a gentle floating dhikr banner periodically in the app',
      );
  String get enablePopupAdhkar => tr('تفعيل الأذكار المنبثقة', 'Enable Popup Adhkar');
  String get serviceRunningLabel => tr('الخدمة قيد التشغيل', 'Active');
  String get servicePausedLabel => tr('الخدمة متوقفة', 'Paused');
  String get popupAppearanceTitle => tr('مظهر النافذة المنبثقة', 'Banner Appearance');
  String get livePreviewLabel => tr('معاينة حية لشكل النافذة', 'Live Preview');
  String get popupColorLabel => tr('لون النافذة', 'Banner Color');
  String get popupIntervalLabel => tr('معدل تكرار الظهور', 'Display Frequency');
  String get every30Sec => tr('كل 30 ثانية (للتجربة)', 'Every 30 seconds');
  String get every2Min => tr('كل دقيقتين (موصى به)', 'Every 2 minutes (Recommended)');
  String get every5Min => tr('كل 5 دقائق', 'Every 5 minutes');
  String get every15Min => tr('كل 15 دقيقة', 'Every 15 minutes');
  String get testPopupNowBtn => tr('عرض ذكر الآن', 'Show Now');

  // Hijri Events
  String get hijriBannerSub => tr(
        'أبرز المحطات والأحداث في التاريخ الإسلامي',
        'Notable milestones & events in Islamic history',
      );
  String get todayHijriEventsTitle => tr('أحداث اليوم الهجري', "Today's Hijri Events");
  String get thisMonthEventsTitle => tr('أحداث الشهور الهجرية', 'Events by Hijri Month');
  String get dailyReligiousBenefitTitle =>
      tr('فائدة دينية لليوم ✨', 'Daily Faith Reflection ✨');
  String get hijriNoteFooter => tr(
        'تاريخ مشهور في كتب السيرة والتاريخ الإسلامي',
        'Well-known milestone in Islamic history',
      );

  // ── AI Nutrition (النظام الغذائي الذكي) Feature ────────────────────────────
  String get nutritionTitle => tr('النظام الغذائي الذكي', 'Smart Nutrition');
  String get nutritionHeroTitle =>
      tr('غذاء صحي بدون حرمان 🥗✨', 'Healthy Eating Without Deprivation 🥗✨');
  String get nutritionHeroSub => tr(
        'نظام غذائي مخصص لحالتك بالذكاء الاصطناعي مع بدائل حلويات صحية لذيذة',
        'AI-personalized lupus meal plans & delicious healthy dessert swaps',
      );
  String get tabAiNutrition => tr('خطتي بالـ AI', 'AI Planner');
  String get tabAllowedAvoid => tr('المسموح والممنوع', "Do's & Don'ts");
  String get tabHealthyDesserts => tr('حلويات صحية', 'Healthy Sweets');

  // Conditions
  String get condSteroids => tr('باخد كورتيزون', 'On Steroids');
  String get condHypertension => tr('ضغط عالي', 'High Blood Pressure');
  String get condDiabetes => tr('سكر', 'Diabetes');
  String get condKidney => tr('ذئبة كلوية / كلى', 'Kidney Care');
  String get condAnemia => tr('أنيميا', 'Anemia');
  String get condLactoseFree => tr('بدون لاكتوز', 'Lactose-Free');

  String get selectConditionsTitle => tr(
        'هل عندك حالات مصاحبة للذئبة؟ (اختياري)',
        'Any co-existing conditions? (Optional)',
      );
  String get nutritionInputLabel => tr(
        'احكيلي بتحبي إيه أو بتشتهي إيه أو أي حساسية',
        'Tell me what you love, crave, or avoid',
      );
  String get nutritionInputHint => tr(
        'مثال: عندي ذئبة وباخد كورتيزون وبحب الشوكولاتة والرز ومش بحب السمك...',
        'e.g. I have lupus on steroids, love chocolate & rice, dislike fish...',
      );
  String get quickPromptSweets =>
      tr('بشتهي حلويات وشوكولاتة', 'Craving sweets & chocolate');
  String get quickPromptSteroids =>
      tr('باخد كورتيزون وخايفة من الوزن', 'On steroids, watching weight');
  String get quickPromptEnergy =>
      tr('عايزة أكل يزود طاقتي', 'Energy-boosting meals');
  String get generatePlanBtn =>
      tr('إنشاء نظامي الغذائي الذكي ✨', 'Generate My Smart Plan ✨');
  String get generatingPlanLabel =>
      tr('جاري تصميم نظامك الغذائي المخصص...', 'Crafting your tailored plan...');
  String get aiPoweredBadge => tr('مخصص بالـ AI ✨', 'AI Personalized ✨');
  String get smartGuideBadge => tr('خطة تغذية ذكية 🌿', 'Smart Nutrition Plan 🌿');
  String get allowedFoodsTitle => tr('أطعمة مسموحة ومفيدة لكِ ✅', 'Recommended for You ✅');
  String get avoidFoodsTitle => tr('أطعمة يُفضّل تجنبها أو تقليلها ❌', 'Limit or Avoid ❌');
  String get dailyMealsTitle => tr('جدول وجبات مقترح لليوم 🍽️', "Today's Suggested Meals 🍽️");
  String get sweetSwapsTitle => tr('بدائل حلويات صحية بدون حرمان 🍰', 'Guilt-Free Sweet Swaps 🍰');
  String get nutritionNoteTitle => tr('نصيحة طبية لحالتك 💡', 'Tailored Care Tip 💡');

  // Desserts
  String prepMinutesLabel(int mins) => isArabic ? '$mins دقيقة' : '$mins min';
  String get ingredientsTitle => tr('المكونات', 'Ingredients');
  String get stepsTitle => tr('طريقة التحضير', 'Preparation Steps');
  String get whyGoodForLupusTitle =>
      tr('ليه الوصفة دي مناسبة ليكي؟ 💜', 'Why This Recipe Fits You 💜');
  String get recipeDetailsTitle => tr('تفاصيل الوصفة', 'Recipe Details');

  // ── Medical Labs (معامل التحاليل والشراكات) Feature ─────────────────────────
  String get serviceLabs => tr('معامل التحاليل', 'Medical Labs');
  String get serviceLabsSub => tr(
        'معامل شريكة بخصومات لمرضى الذئبة ومعامل مدينتك وتقييماتها',
        'Partner labs with lupus discounts, nearby labs & ratings',
      );
  String get labsTitle => tr('معامل التحاليل', 'Medical Labs');
  String get labsSearchHint => tr(
        'ابحثي باسم المعمل أو التحليل (مثل ANA، CBC، وظائف كلى)...',
        'Search lab or test (e.g. ANA, CBC, Kidney)...',
      );
  String get partnerLabsBannerTitle => tr(
        'خصومات حصرية لمرضى الذئبة 💜',
        'Exclusive Lupus Partner Discounts 💜',
      );
  String get partnerLabsBannerSub => tr(
        'اعرضي كود الخصم بالمعمل الشريك أو احجزي أونلاين لتطبيق الخصم تلقائيًا',
        'Show the promo code at partner labs or book online to apply automatically',
      );
  String get filterPartnerDiscount => tr('شركاء بخصم 🎁', 'Partner Discount 🎁');
  String get filterHomeSample => tr('سحب منزلي', 'Home Sample');
  String get sortHighestDiscount => tr('أعلى خصم', 'Highest Discount');
  String partnerDiscountBadge(int pct) =>
      isArabic ? 'شريك التطبيق • خصم $pct%' : 'App Partner • $pct% OFF';
  String get homeSampleBadge => tr('سحب منزلي متاح', 'Home Collection');
  String get promoCodeLabel => tr('كود الخصم', 'Promo Code');
  String get copyCodeBtn => tr('نسخ الكود', 'Copy Code');
  String get promoCodeCopiedSnack => tr(
        'تم نسخ كود الخصم! استخدميه عند الحجز أو في المعمل 💜',
        'Promo code copied! Use it at booking or at the lab 💜',
      );
  String get viewLabAndPricesBtn =>
      tr('التحاليل والأسعار والتقييمات', 'Tests, Prices & Reviews');
  String get rateLabBtn => tr('قيّم المعمل', 'Rate Lab');
  String get noLabsFound => tr(
        'لا توجد معامل مطابقة لبحثك حاليًا',
        'No labs match your search right now',
      );

  // Lab Details, Tests & Booking
  String get labDetailsTitle => tr('تفاصيل المعمل', 'Lab Details');
  String get labTestsAndPricesTitle =>
      tr('تحاليل الذئبة والأسعار', 'Lupus Tests & Prices');
  String get bookTestBtn => tr('حجز التحليل', 'Book Test');
  String get labBookingTitle => tr('حجز تحليل بالمعمل', 'Book Lab Test');
  String get sampleMethodLabel => tr('طريقة سحب العينة', 'Sample Collection');
  String get branchVisitOption => tr('زيارة فرع المعمل', 'Lab Branch Visit');
  String get homeSampleOption => tr('سحب عينة من المنزل', 'Home Sample Visit');
  String get discountAppliedLabel => tr('الخصم المطبق', 'Partner Discount');
  String get labBookingConfirmedSnack => tr(
        'تم تأكيد حجز التحليل بالمعمل بنجاح! يمكنك متابعته من حجوزاتي 💜',
        'Lab test booked successfully! Track it in My Bookings 💜',
      );
  String get myLabBookingsTitle => tr('حجوزات المعامل', 'My Lab Bookings');
  String get noLabBookingsYet => tr(
        'لا توجد حجوزات معامل حتى الآن',
        'No lab bookings yet',
      );
  String get labBookingCancelledSnack =>
      tr('تم إلغاء حجز المعمل', 'Lab booking cancelled');
  String get rateLabExperienceTitle =>
      tr('قيّمي تجربتك مع المعمل', 'Rate Your Lab Experience');
  String get tagFastResults => tr('نتائج سريعة', 'Fast Results');
  String get tagGentleDraw => tr('سحب بدون ألم', 'Gentle Draw');
  String get tagHonoredDiscount => tr('التزام بالخصم', 'Discount Honored');
  String get tagCleanLab => tr('نظافة ممتازة', 'Very Clean');
  String get labReviewHint => tr(
        'شاركي رأيك في دقة النتائج وسرعة الاستلام وتجربة السحب...',
        'Share your feedback on result speed, cleanliness & sample draw...',
      );

  // ── Lupus Care Store (منتجات العناية والوقاية) Feature ────────────────────
  String get serviceCareStore => tr('منتجات العناية', 'Care Store');
  String get serviceCareStoreSub => tr(
        'واقيات شمس طبية ومكملات بخصومات شراكة لمرضى الذئبة',
        'Medical sunscreens & supplements with partner discounts',
      );
  String get careStoreTitle => tr('منتجات العناية والوقاية', 'Lupus Care Store');
  String get careStoreHeroTitle =>
      tr('عناية ووقاية بخصومات حصرية ☀️💜', 'Lupus-Safe Care & Discounts ☀️💜');
  String get careStoreHeroSub => tr(
        'واقيات شمس طبية ومكملات مختارة خصيصًا لمرضى الذئبة بشراكة مع أفضل البراندات',
        'Dermatologist-picked sunblocks & supplements with exclusive partner offers',
      );
  String get careStoreSearchHint => tr(
        'ابحثي عن واقي شمس، فيتامين د، مرطب...',
        'Search sunblock, Vitamin D, moisturizer...',
      );
  String get careCatAll => tr('الكل', 'All');
  String get careCatSunblock => tr('واقي شمس طبي', 'Sunblocks');
  String get careCatSupplements => tr('مكملات وفيتامينات', 'Supplements');
  String get careCatSkincare => tr('بشرة حساسة', 'Skincare');
  String get careCatGear => tr('وقاية وراحة', 'Protection');
  String get careBundlesTitle => tr('باقات العناية الشهرية 🎁', 'Monthly Care Bundles 🎁');
  String get careProductsTitle => tr('منتجات مختارة لكِ', 'Curated for You');
  String get lupusSafeBadge => tr('مناسب للذئبة ✓', 'Lupus-Safe ✓');
  String get whySafeForLupusTitle =>
      tr('ليه المنتج ده آمن ومناسب للذئبة؟ 💜', 'Why This Fits Lupus Care 💜');
  String get addToCartBtn => tr('أضيفي للسلة', 'Add to Cart');
  String get addedToCartSnack =>
      tr('تمت الإضافة للسلة بنجاح 🛒', 'Added to cart 🛒');
  String get cartTitle => tr('سلة المشتريات', 'Shopping Cart');
  String get emptyCartText => tr('سلة المشتريات فارغة حاليًا', 'Your cart is empty');
  String get placeOrderBtn => tr('تأكيد الطلب', 'Place Order');
  String get orderPlacedSnack => tr(
        'تم تأكيد طلبك وتطبيق خصم الشراكة بنجاح 💜',
        'Order confirmed with partner discount applied 💜',
      );
  String get productDetailsTitle => tr('تفاصيل المنتج', 'Product Details');
  String get partnerBrandLabel => tr('شراكة رسمية', 'Official Partner');
  String get savingsLabel => tr('توفيرك', 'You Save');

  // Onboarding
  String get onboardingSkip => tr('تخطي', 'Skip');
  String get onboardingNext => tr('التالي', 'Next');
  String get onboardingGetStarted => tr('ابدأ رحلتك الآن', 'Start Your Journey');

  String get onboardingBadge1 => tr('رحلتك بأمان', 'Your Safe Journey');
  String get onboardingTitle1 =>
      tr('مش لوحدك في رحلة الذئبة', 'You Are Not Alone in This');
  String get onboardingSubtitle1 => tr(
        'عارف يعني إيه تعيش مع الذئبة؟ إحنا هنا علشان نسهلها عليك خطوة بخطوة، من غير توتر ولا تعب.',
        "Living with lupus doesn't have to feel overwhelming. We're here to make every step lighter and calmer.",
      );

  String get onboardingBadge2 => tr('متابعة ذكية', 'Smart Tracking');
  String get onboardingTitle2 =>
      tr('افهم جسمك ومشاعرك أكتر', 'Understand Your Body & Mood');
  String get onboardingSubtitle2 => tr(
        'سجّل يومك، مشاعرك، والأعراض اللي حاسس بيها، وخلّي التطبيق يساعدك تتابع حالتك بوضوح.',
        'Log your day, feelings, and symptoms effortlessly so you can spot patterns and stay in control.',
      );

  String get onboardingBadge3 => tr('مواعيدك منظمة', 'Effortless Routine');
  String get onboardingTitle3 =>
      tr('أدويتك ومواعيدك دايماً في وقتها', 'Never Miss a Dose Again');
  String get onboardingSubtitle3 => tr(
        'هنفكرك بمواعيد أدويتك ونساعدك ترتب يومك الصحي بكل سهولة من غير ما تتعب دماغك.',
        'Gentle medication reminders and smart daily organization so you can focus on feeling your best.',
      );
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
