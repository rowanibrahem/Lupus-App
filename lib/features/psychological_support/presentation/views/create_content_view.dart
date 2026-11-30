import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/new_post_config.dart';

class CreateContentView extends StatefulWidget {
  const CreateContentView({super.key, required this.config});

  final NewPostConfig config;

  @override
  State<CreateContentView> createState() => _CreateContentViewState();
}

class _CreateContentViewState extends State<CreateContentView> {
  final TextEditingController _contentController = TextEditingController();
  PostVisibility _visibility = PostVisibility.public;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final text = _contentController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.emptyContentError),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    context.read<PsychologicalSupportCubit>().addContent(
          type: widget.config.contentType,
          content: text,
          visibility: _visibility,
        );
    widget.config.onShared?.call();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.contentPublishedSuccess),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final currentUser =
        context.watch<PsychologicalSupportCubit>().state.currentUser;
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > 700 ? 28.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(title: widget.config.appBarTitle),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding, vertical: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Author + Visibility selector row
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.lavenderCard(context),
                      backgroundImage: AssetImage(currentUser.avatar),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentUser.name(l10n.isArabic),
                            style: Styles.text14BlackW700(context),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _visibility == PostVisibility.public
                                ? l10n.visibilityPublic
                                : l10n.visibilityFriends,
                            style: Styles.text11GrayW500(context),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<PostVisibility>(
                      initialValue: _visibility,
                      onSelected: (v) => setState(() => _visibility = v),
                      color: primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: PostVisibility.public,
                          child: Row(
                            children: [
                              const Icon(Icons.public_rounded,
                                  color: Colors.white, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                l10n.visibilityPublic,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: PostVisibility.friends,
                          child: Row(
                            children: [
                              const Icon(Icons.group_rounded,
                                  color: Colors.white, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                l10n.visibilityFriends,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _visibility == PostVisibility.public
                                  ? Icons.public_rounded
                                  : Icons.group_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _visibility == PostVisibility.public
                                  ? l10n.visibilityPublic
                                  : l10n.visibilityFriends,
                              style: Styles.text12WhiteW400(context).copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Content input card
                TextFormField(
                  controller: _contentController,
                  maxLines: 8,
                  minLines: 6,
                  maxLength: 500,
                  style: Styles.text14BlackW700(context).copyWith(
                    fontWeight: FontWeight.w500,
                    height: 1.65,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.config.hintText,
                    filled: true,
                    fillColor: AppColors.softSurface(context),
                    contentPadding: const EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.border(context)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.border(context)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: primary, width: 1.5),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Submit button
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        widget.config.buttonText,
                        style: Styles.text13WhiteW600(context).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
