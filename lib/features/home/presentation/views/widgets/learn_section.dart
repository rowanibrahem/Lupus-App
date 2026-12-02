import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'learn_card.dart';

class LearnSection extends StatelessWidget {
  const LearnSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardWidth = math.min(290.0, math.max(220.0, screenWidth * 0.72));

    final articles = [
      (author: l10n.learnDoctor1, text: l10n.learnArticle1),
      (author: l10n.learnDoctor2, text: l10n.learnArticle2),
      (author: l10n.learnDoctor3, text: l10n.learnArticle3),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.learnTitle,
              style: Styles.text16BlackW700(context),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamed(
                Routes.awareness,
                arguments: 3,
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.viewAll,
                style: Styles.text11PrimaryW600(context).copyWith(
                  color: AppColors.primary(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: articles.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final article = articles[index];
              return LearnCard(
                width: cardWidth,
                author: article.author,
                text: article.text,
                onTap: () => Navigator.of(context).pushNamed(
                  Routes.awareness,
                  arguments: 3,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
