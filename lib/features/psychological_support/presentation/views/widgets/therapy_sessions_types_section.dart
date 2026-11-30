import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/section_header.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

class TherapySessionsTypesSection extends StatelessWidget {
  const TherapySessionsTypesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<PsychologicalSupportCubit>().state;
    final bookedSessions = state.bookedSessions;
    final specialists = state.specialists;
    final groupSessions = state.groupSessions;
    final audioSessions = state.audioSessions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Doctor quick-publish banner when signed in as Doctor
        if (state.isDoctor) ...[
          const SizedBox(height: 10),
          const _DoctorSessionControlBanner(),
          const SizedBox(height: 8),
        ],

        // Booked Specialist Sessions (if any)
        if (bookedSessions.isNotEmpty) ...[
          const SizedBox(height: 8),
          SectionHeader(title: l10n.myBookedSessionsTitle),
          Column(
            children: bookedSessions
                .map(
                  (booking) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _BookedSessionCard(booking: booking),
                  ),
                )
                .toList(),
          ),
        ],

        // 1) Specialist Sessions
        const SizedBox(height: 8),
        SectionHeader(
          title: l10n.specialistSessionsTitle,
          onViewAll: () => _showAllSpecialistsSheet(context, specialists),
        ),
        if (specialists.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) {
              final preview = specialists.take(2).toList();
              final isNarrow = constraints.maxWidth < 340;
              if (isNarrow || preview.length == 1) {
                return Column(
                  children: preview
                      .map((s) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _DoctorCard(
                              doctor: s,
                              onTap: () => _showBookingSheet(context, s),
                            ),
                          ))
                      .toList(),
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _DoctorCard(
                        doctor: preview[0],
                        onTap: () => _showBookingSheet(context, preview[0]),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DoctorCard(
                        doctor: preview[1],
                        onTap: () => _showBookingSheet(context, preview[1]),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

        // 2) Group Sessions
        const SizedBox(height: 18),
        SectionHeader(
          title: l10n.groupSessionsTitle,
          onViewAll: () => _showAllGroupSessionsSheet(context, groupSessions),
        ),
        if (groupSessions.isNotEmpty)
          _GroupSessionCard(
            item: groupSessions.first,
            onJoinGroup: () => Navigator.of(context).pushNamed(Routes.groupChat),
            onJoinLive: groupSessions.first.isLive
                ? () => _joinGroupLive(context, groupSessions.first)
                : null,
          ),

        // 3) Recorded Audio Sessions (horizontal cards matching Screenshot 1)
        const SizedBox(height: 18),
        SectionHeader(
          title: l10n.recordedAudioTitle,
          onViewAll: () => _showAllAudioSessionsSheet(context, audioSessions),
        ),
        SizedBox(
          height: 98,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: audioSessions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final audio = audioSessions[index];
              return SizedBox(
                width: 245,
                child: _AudioSessionCard(
                  audio: audio,
                  onTap: () => _showAudioPlayerSheet(context, audio),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 18),
        if (!state.isDoctor) _VolunteerBannerCard(role: state.volunteerRole),
      ],
    );
  }

  void _joinGroupLive(BuildContext context, GroupTherapyItem item) {
    final session = ActiveTherapySession(
      id: item.id,
      titleAr: item.titleAr,
      titleEn: item.titleEn,
      hostAr: item.hostAr,
      hostEn: item.hostEn,
      scheduleAr: item.scheduleAr,
      scheduleEn: item.scheduleEn,
      isLive: true,
      isVideo: true,
      participantsCount: 14,
    );
    Navigator.of(context).pushNamed(Routes.liveSession, arguments: session);
  }

  void _showAllSpecialistsSheet(
      BuildContext context, List<SpecialistDoctor> specialists) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final l10n = context.l10n;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.specialistSessionsTitle,
                      style: Styles.text16BlackW700(context),
                    ),
                  ),
                ),
                Divider(height: 1, color: AppColors.border(context)),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: specialists.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final doc = specialists[index];
                      return _DoctorCard(
                        doctor: doc,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _showBookingSheet(context, doc);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAllGroupSessionsSheet(
      BuildContext context, List<GroupTherapyItem> items) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final l10n = context.l10n;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.groupSessionsTitle,
                      style: Styles.text16BlackW700(context),
                    ),
                  ),
                ),
                Divider(height: 1, color: AppColors.border(context)),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _GroupSessionCard(
                        item: item,
                        onJoinGroup: () {
                          Navigator.pop(sheetContext);
                          Navigator.of(context).pushNamed(Routes.groupChat);
                        },
                        onJoinLive: item.isLive
                            ? () {
                                Navigator.pop(sheetContext);
                                _joinGroupLive(context, item);
                              }
                            : null,
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAllAudioSessionsSheet(
      BuildContext context, List<RecordedAudioSession> items) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final l10n = context.l10n;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.35,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.recordedAudioTitle,
                      style: Styles.text16BlackW700(context),
                    ),
                  ),
                ),
                Divider(height: 1, color: AppColors.border(context)),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final audio = items[index];
                      return _AudioSessionCard(
                        audio: audio,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _showAudioPlayerSheet(context, audio);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showBookingSheet(BuildContext context, SpecialistDoctor doctor) {
    final l10n = context.l10n;
    final doctorName = doctor.name(l10n.isArabic);
    final specialty = doctor.specialty(l10n.isArabic);
    final days = [
      l10n.tr('الأحد', 'Sun'),
      l10n.tr('الثلاثاء', 'Tue'),
      l10n.tr('الخميس', 'Thu'),
    ];
    final times = [
      l10n.tr('5:00 م', '5:00 PM'),
      l10n.tr('7:00 م', '7:00 PM'),
      l10n.tr('9:00 م', '9:00 PM'),
    ];
    int selectedDay = 0;
    int selectedTime = 1;
    bool isVideo = true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final primary = AppColors.primary(context);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border(context),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.bookingConfirmTitle,
                      style: Styles.text16BlackW700(context),
                    ),
                    const SizedBox(height: 4),
                    Text('$doctorName • $specialty',
                        style: Styles.text12GrayW400(context)),
                    const SizedBox(height: 16),
                    Text(l10n.sessionTypeLabel,
                        style: Styles.text12BlackW700(context)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          avatar: Icon(
                            Icons.videocam_rounded,
                            size: 16,
                            color: isVideo ? Colors.white : primary,
                          ),
                          label: Text(l10n.videoCallLabel),
                          selected: isVideo,
                          selectedColor: primary,
                          labelStyle: TextStyle(
                            color: isVideo
                                ? Colors.white
                                : AppColors.textPrimary(context),
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setModalState(() => isVideo = true),
                        ),
                        ChoiceChip(
                          avatar: Icon(
                            Icons.call_rounded,
                            size: 16,
                            color: !isVideo ? Colors.white : primary,
                          ),
                          label: Text(l10n.audioCallLabel),
                          selected: !isVideo,
                          selectedColor: primary,
                          labelStyle: TextStyle(
                            color: !isVideo
                                ? Colors.white
                                : AppColors.textPrimary(context),
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setModalState(() => isVideo = false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(l10n.selectDayLabel,
                        style: Styles.text12BlackW700(context)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: List.generate(days.length, (i) {
                        final selected = selectedDay == i;
                        return ChoiceChip(
                          label: Text(days[i]),
                          selected: selected,
                          selectedColor: primary,
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppColors.textPrimary(context),
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setModalState(() => selectedDay = i),
                        );
                      }),
                    ),
                    const SizedBox(height: 14),
                    Text(l10n.selectTimeLabel,
                        style: Styles.text12BlackW700(context)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: List.generate(times.length, (i) {
                        final selected = selectedTime == i;
                        return ChoiceChip(
                          label: Text(times[i]),
                          selected: selected,
                          selectedColor: primary,
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppColors.textPrimary(context),
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setModalState(() => selectedTime = i),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          final slot =
                              '${days[selectedDay]} • ${times[selectedTime]}';
                          context.read<PsychologicalSupportCubit>().bookSession(
                                doctorName: doctorName,
                                specialty: specialty,
                                doctorAvatar: doctor.avatar,
                                slotLabel: slot,
                                isVideo: isVideo,
                              );
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.bookingConfirmedSnack(doctorName, slot),
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(l10n.confirmBookingBtn),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAudioPlayerSheet(
      BuildContext context, RecordedAudioSession audio) {
    bool isPlaying = true;
    double progress = 0.3;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final l10n = context.l10n;
            final primary = AppColors.primary(context);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border(context),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.headphones_rounded,
                        color: primary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      audio.title(l10n.isArabic),
                      textAlign: TextAlign.center,
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${audio.speaker(l10n.isArabic)} • ${audio.duration(l10n.isArabic)}',
                      style: Styles.text11GrayW500(context),
                    ),
                    const SizedBox(height: 16),
                    Slider(
                      value: progress,
                      activeColor: primary,
                      onChanged: (v) => setModalState(() => progress = v),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.replay_10_rounded, size: 28),
                          onPressed: () => setModalState(
                            () => progress = (progress - 0.1).clamp(0.0, 1.0),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Material(
                          color: primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () =>
                                setModalState(() => isPlaying = !isPlaying),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Icon(
                                isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        IconButton(
                          icon: const Icon(Icons.forward_10_rounded, size: 28),
                          onPressed: () => setModalState(
                            () => progress = (progress + 0.1).clamp(0.0, 1.0),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _DoctorSessionControlBanner extends StatelessWidget {
  const _DoctorSessionControlBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.medical_services_outlined, color: primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.doctorModeBannerTitle,
                  style: Styles.text12BlackW700(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.doctorModeBannerSub,
            style: Styles.text11GrayW500(context).copyWith(height: 1.45),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.addTherapySession),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.groups_rounded, size: 16),
                  label: Text(
                    l10n.addTherapySessionTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.addVoiceSession),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: primary),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(Icons.mic_rounded, size: 16, color: primary),
                  label: Text(
                    l10n.addVoiceSessionTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookedSessionCard extends StatelessWidget {
  final BookedSession booking;
  const _BookedSessionCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundImage: AssetImage(booking.doctorAvatar),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(booking.doctorName, style: Styles.text12BlackW700(context)),
                const SizedBox(height: 3),
                Text(
                  '${booking.slotLabel} • ${booking.isVideo ? l10n.videoCallLabel : l10n.audioCallLabel}',
                  style: Styles.text11PrimaryW600(context),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.joinNowBtn,
            onPressed: () {
              final session = ActiveTherapySession(
                id: booking.id,
                titleAr: 'جلسة مع ${booking.doctorName}',
                titleEn: 'Session with ${booking.doctorName}',
                hostAr: booking.doctorName,
                hostEn: booking.doctorName,
                scheduleAr: booking.slotLabel,
                scheduleEn: booking.slotLabel,
                isLive: true,
                isVideo: booking.isVideo,
                participantsCount: 2,
              );
              Navigator.pushNamed(context, Routes.liveSession,
                  arguments: session);
            },
            icon: Icon(
              booking.isVideo ? Icons.videocam_rounded : Icons.call_rounded,
              color: primary,
            ),
          ),
          IconButton(
            tooltip: l10n.cancelBookingBtn,
            onPressed: () {
              context
                  .read<PsychologicalSupportCubit>()
                  .cancelBookedSession(booking.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.bookingCancelledSnack),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(
              Icons.close_rounded,
              color: AppColors.errorColor,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _VolunteerBannerCard extends StatelessWidget {
  final VolunteerRole role;
  const _VolunteerBannerCard({required this.role});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final isRegistered = role != VolunteerRole.none;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.indigoDark
              : primary.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.volunteer_activism_rounded,
              color: primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRegistered
                      ? l10n.volunteerUnlockedBanner
                      : l10n.volunteerBannerTitle,
                  style: Styles.text12BlackW700(context),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.volunteerBannerSub,
                  style: Styles.text11GrayW500(context).copyWith(height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              if (role == VolunteerRole.therapist) {
                Navigator.pushNamed(context, Routes.addTherapySession);
              } else if (role == VolunteerRole.audioCreator) {
                Navigator.pushNamed(context, Routes.addVoiceSession);
              } else {
                Navigator.pushNamed(context, Routes.volunteer);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              isRegistered ? l10n.add : l10n.applyNowBtn,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.onTap,
  });

  final SpecialistDoctor doctor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? AppColors.indigoDark
              : primary.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: primary.withValues(alpha: 0.14),
            backgroundImage: AssetImage(doctor.avatar),
          ),
          const SizedBox(height: 10),
          Text(
            doctor.name(l10n.isArabic),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Styles.text12BlackW700(context),
          ),
          const SizedBox(height: 4),
          Text(
            doctor.specialty(l10n.isArabic),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Styles.text11GrayW500(context),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star_rounded,
                  color: AppColors.warningColor, size: 15),
              const SizedBox(width: 3),
              Text(
                doctor.rating.toStringAsFixed(1),
                style: Styles.text11GrayW500(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                l10n.bookAppointmentBtn,
                style: Styles.text12WhiteW400(context).copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupSessionCard extends StatelessWidget {
  const _GroupSessionCard({
    required this.item,
    required this.onJoinGroup,
    this.onJoinLive,
  });

  final GroupTherapyItem item;
  final VoidCallback onJoinGroup;
  final VoidCallback? onJoinLive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.indigoDark
              : primary.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title(l10n.isArabic),
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.desc(l10n.isArabic),
                      style: Styles.text12GrayW400(context)
                          .copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.schedule(l10n.isArabic),
                      style: Styles.text11PrimaryW600(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/images/group_session.png',
                  width: 86,
                  height: 86,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: onJoinGroup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      l10n.joinGroupBtn,
                      style: Styles.text12WhiteW400(context).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              if (item.isLive && onJoinLive != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: OutlinedButton.icon(
                      onPressed: onJoinLive,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(Icons.videocam_rounded,
                          size: 16, color: primary),
                      label: Text(
                        l10n.joinNowBtn,
                        style: Styles.text12W500(context).copyWith(
                          color: primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AudioSessionCard extends StatelessWidget {
  const _AudioSessionCard({
    required this.audio,
    required this.onTap,
  });

  final RecordedAudioSession audio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? AppColors.indigoDark
                : primary.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    audio.title(l10n.isArabic),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Styles.text12BlackW700(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    audio.duration(l10n.isArabic),
                    style: Styles.text11GrayW500(context),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.graphic_eq_rounded,
              color: primary.withValues(alpha: 0.7),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
