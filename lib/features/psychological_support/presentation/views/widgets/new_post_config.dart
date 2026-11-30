import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';

class NewPostConfig {
  final SupportContentType contentType;
  final String appBarTitle;
  final String hintText;
  final String buttonText;
  final VoidCallback? onShared;

  const NewPostConfig({
    required this.contentType,
    required this.appBarTitle,
    required this.hintText,
    required this.buttonText,
    this.onShared,
  });

  factory NewPostConfig.post(BuildContext context, {VoidCallback? onShared}) {
    final l10n = context.l10n;
    return NewPostConfig(
      contentType: SupportContentType.post,
      appBarTitle: l10n.addPostTitle,
      hintText: l10n.addPostHint,
      buttonText: l10n.shareNowBtn,
      onShared: onShared,
    );
  }

  factory NewPostConfig.discussion(BuildContext context,
      {VoidCallback? onShared}) {
    final l10n = context.l10n;
    return NewPostConfig(
      contentType: SupportContentType.discussion,
      appBarTitle: l10n.addDiscussionTitle,
      hintText: l10n.addDiscussionHint,
      buttonText: l10n.startDiscussionBtn,
      onShared: onShared,
    );
  }

  factory NewPostConfig.story(BuildContext context, {VoidCallback? onShared}) {
    final l10n = context.l10n;
    return NewPostConfig(
      contentType: SupportContentType.story,
      appBarTitle: l10n.addStoryTitle,
      hintText: l10n.addStoryHint,
      buttonText: l10n.publishStoryBtn,
      onShared: onShared,
    );
  }

  factory NewPostConfig.donation({VoidCallback? onShared}) => NewPostConfig(
        contentType: SupportContentType.post,
        appBarTitle: 'أضف تبرعك',
        hintText: 'إضافة شيء للتبرع',
        buttonText: 'تبرع الآن',
        onShared: onShared,
      );
}
