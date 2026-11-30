import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/home/data/models/home_service_model.dart';
import 'service_item.dart';

class ServicesSection extends StatelessWidget {
  const ServicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final services = HomeServiceModel.buildAll(context)
        .where((s) => s.showOnHome)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.servicesTitle,
              style: Styles.text16BlackW700(context),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(Routes.allServices),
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
        LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            int crossAxisCount = 4;
            if (maxWidth >= 760) {
              crossAxisCount = 7;
            } else if (maxWidth >= 520) {
              crossAxisCount = 5;
            } else if (maxWidth < 330) {
              crossAxisCount = 3;
            }

            return GridView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: services.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 94,
              ),
              itemBuilder: (context, index) {
                final service = services[index];
                return ServiceItem(
                  svgIcon: service.svgIcon,
                  materialIcon: service.materialIcon,
                  title: service.title,
                  accentColor: service.accentColor,
                  onTap: () => service.open(context),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
