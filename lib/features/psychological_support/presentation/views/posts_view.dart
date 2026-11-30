import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/community_post_card.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/new_post_config.dart';

class PostsView extends StatefulWidget {
  const PostsView({super.key});

  @override
  State<PostsView> createState() => _PostsViewState();
}

class _PostsViewState extends State<PostsView> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int _filterIndex = 0; // 0: All, 1: Most Liked, 2: Friends

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SupportPost> _applyFilter(
      List<SupportPost> posts, bool isArabic, List<SupportMember> friends) {
    final friendIds = friends.map((f) => f.id).toSet();
    var filtered = posts.where((p) {
      if (_filterIndex == 2 && !friendIds.contains(p.author.id)) {
        return false;
      }
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return p.content.toLowerCase().contains(q) ||
          p.author.name(isArabic).toLowerCase().contains(q);
    }).toList();

    if (_filterIndex == 1) {
      filtered.sort((a, b) => b.likes.length.compareTo(a.likes.length));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > 700 ? 28.0 : 16.0;

    final filters = [
      l10n.filterAll,
      l10n.filterMostLiked,
      l10n.filterFriendsOnly,
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(title: l10n.postsTitle),
      floatingActionButton: FloatingActionButton(
        heroTag: 'posts_fab',
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () => Navigator.pushNamed(
          context,
          Routes.createContent,
          arguments: NewPostConfig.post(context),
        ),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                    horizontalPadding, 8, horizontalPadding, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      decoration: InputDecoration(
                        hintText: l10n.searchPostsHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: AppColors.softSurface(context),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              BorderSide(color: AppColors.border(context)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              BorderSide(color: AppColors.border(context)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: filters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final selected = _filterIndex == index;
                          return ChoiceChip(
                            label: Text(filters[index]),
                            selected: selected,
                            selectedColor: primary,
                            backgroundColor: AppColors.lavenderCard(context),
                            labelStyle: Styles.text12W500(context).copyWith(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary(context),
                              fontWeight: FontWeight.w600,
                            ),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            onSelected: (_) =>
                                setState(() => _filterIndex = index),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<PsychologicalSupportCubit,
                    PsychologicalSupportState>(
                  builder: (context, state) {
                    final posts = _applyFilter(
                        state.posts, l10n.isArabic, state.friends);
                    if (posts.isEmpty) {
                      return Center(
                        child: Text(
                          l10n.noContentFound,
                          style: Styles.text13GrayW400(context),
                        ),
                      );
                    }
                    return ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                          horizontalPadding, 8, horizontalPadding, 88),
                      itemCount: posts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) =>
                          CommunityPostCard(post: posts[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
