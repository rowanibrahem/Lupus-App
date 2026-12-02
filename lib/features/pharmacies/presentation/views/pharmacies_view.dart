import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/views/widgets/pharmacies_body.dart';
import 'package:lupus_app/features/pharmacies/presentation/views/widgets/pharmacy_reservations_list_sheet.dart';

class PharmaciesView extends StatelessWidget {
  const PharmaciesView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = PharmacyViewModel.instance;
    final primary = AppColors.primary(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: context.l10n.pharmaciesTitle,
        actions: [
          ListenableBuilder(
            listenable: vm,
            builder: (context, _) {
              final count = vm.reservations.length;
              return IconButton(
                onPressed: () => showPharmacyReservationsSheet(context),
                tooltip: context.l10n.myReservationsTitle,
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.textPrimary(context),
                      size: 24,
                    ),
                    if (count > 0)
                      PositionedDirectional(
                        end: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: const PharmaciesBody(),
    );
  }
}
